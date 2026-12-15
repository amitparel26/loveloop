import 'dart:async';
import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/payment_result_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// One place for every payment in the app:
///  * Premium monthly  (₹499 / month)
///  * Pay-per-match    (₹50 per unlocked like)
///
/// Flow for the real gateway:
///  1. `createOrder` on your server  -> order id
///  2. open the gateway SDK (Razorpay / Google Play Billing / StoreKit)
///  3. `verifyPayment` on your server -> transaction id
///
/// NOTE: Apple and Google require their own in-app billing for digital
/// features sold inside a dating app. Plug `in_app_purchase` into step 2 for
/// store builds; keep Razorpay/UPI only where the store rules allow it.
class PaymentService {
  static final PaymentService _paymentService = PaymentService();

  static PaymentService get paymentServiceInstance => _paymentService;

  int priceFor(PaymentPurpose purpose) {
    switch (purpose) {
      case PaymentPurpose.premiumMonthly:
        return SubscriptionRules.premiumMonthlyPrice;
      case PaymentPurpose.unlockLike:
        return SubscriptionRules.payPerMatchPrice;
    }
  }

  Future<PaymentResultModel> pay(
      {required PaymentPurpose purpose, String? referenceId}) async {
    final amount = priceFor(purpose);

    if (FlavorsConfig.isMock) {
      return MockBackend.instance.pay(amount: amount, purpose: purpose);
    }

    try {
      // 1. create order
      final orderResponse = await CustomHttpUtils.customHttpUtilsInstance.post(
        apiUrl: createOrderApiUrl,
        requestModel: {
          'purpose': purpose.name,
          'amount': amount,
          'currency': SubscriptionRules.currencyCode,
          'reference_id': referenceId,
        },
      );
      final order = CustomHttpUtils.returnResponse(orderResponse)['data'];

      // 2. Razorpay Checkout
      final gateway = await _openGateway(order);
      if (gateway.status != PaymentStatus.success) {
        return PaymentResultModel(
            status: gateway.status, message: gateway.message);
      }

      // 3. verify on server (checks the signature and the amount with
      //    Razorpay, then applies the payment)
      final verifyResponse = await CustomHttpUtils.customHttpUtilsInstance
          .post(apiUrl: verifyPaymentApiUrl, requestModel: {
        'order_id': order['id'],
        'payment_id': gateway.paymentId,
        'signature': gateway.signature,
      });
      final verified = CustomHttpUtils.returnResponse(verifyResponse)['data'];
      return PaymentResultModel(
          status: PaymentStatus.success,
          transactionId: verified['transaction_id']);
    } catch (e) {
      log(e.toString());
      return PaymentResultModel(
          status: PaymentStatus.failed, message: e.toString());
    }
  }

  /// Opens Razorpay Checkout for the server-made [order] and waits for the
  /// result.
  Future<_GatewayResult> _openGateway(Map<String, dynamic> order) async {
    final completer = Completer<_GatewayResult>();
    final razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      if (!completer.isCompleted) {
        completer.complete(_GatewayResult(PaymentStatus.success,
            paymentId: r.paymentId, signature: r.signature));
      }
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      if (completer.isCompleted) return;
      completer.complete(_GatewayResult(
          r.code == Razorpay.PAYMENT_CANCELLED
              ? PaymentStatus.cancelled
              : PaymentStatus.failed,
          message: r.message));
    });
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
      // the wallet app finishes the payment; the webhook applies it
      if (!completer.isCompleted) {
        completer.complete(_GatewayResult(PaymentStatus.cancelled,
            message: r.walletName));
      }
    });

    final auth = await getAuthModelFromSharedPref();
    final prefill = order['prefill'] is Map
        ? Map<String, dynamic>.from(order['prefill'])
        : <String, dynamic>{};
    razorpay.open({
      'key': order['key_id'],
      'order_id': order['id'],
      'amount': order['amount'],
      'currency': order['currency'],
      'name': order['name'] ?? 'Love Loop',
      'description': order['description'] ?? '',
      'prefill': {
        'contact': prefill['contact'] ?? auth.phone ?? '',
        'email': prefill['email'] ?? auth.email ?? '',
      },
      'theme': {'color': '#7B2FF7'},
    });

    try {
      return await completer.future;
    } finally {
      razorpay.clear();
    }
  }
}

class _GatewayResult {
  final PaymentStatus status;
  final String? paymentId;
  final String? signature;
  final String? message;

  _GatewayResult(this.status, {this.paymentId, this.signature, this.message});
}
