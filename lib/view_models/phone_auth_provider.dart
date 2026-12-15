import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/service/auth/auth_service.dart';
import 'package:love_loop/utils/custom_http_utils.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/location_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

/// Phone number → SMS code → signed in. New numbers get an account on the
/// first verified code, so there is no separate sign-up.
class PhoneAuthProvider with ChangeNotifier {
  static const int otpLength = 6;
  static const int resendAfterSeconds = 30;

  final TextEditingController countryCodeController =
      TextEditingController(text: '+91');
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  int resendIn = 0;
  Timer? _resendTimer;

  /// Number the code was sent to, in E.164 (+919876543210)
  String sentTo = '';

  String get _countryCode {
    final digits = countryCodeController.text.replaceAll(RegExp(r'\D'), '');
    return '+$digits';
  }

  String get _nationalNumber =>
      phoneController.text.replaceAll(RegExp(r'\D'), '');

  String get fullNumber => '$_countryCode$_nationalNumber';

  /// E.164: country code + number, 8 to 15 digits in total
  bool get isPhoneValid =>
      RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(fullNumber) &&
      _nationalNumber.length >= 6;

  bool get isOtpComplete => otpController.text.length == otpLength;

  void refresh() => notifyListeners();

  // ---------------------------------------------------------- send code --

  Future<void> sendCode({required BuildContext context}) async {
    if (!isPhoneValid) {
      showCustomToast(
          toastMsg: StringConstants.invalidPhone.tr(), isError: true);
      return;
    }
    closeKeyboard(context: context);
    final ok = await _send(fullNumber);
    if (!ok || !context.mounted) return;
    otpController.clear();
    NavigatorUtils.navigatorUtilsInstance
        .navigatorPushedName(context, MyRoutes.otpScreen);
  }

  Future<void> resendCode() async {
    if (resendIn > 0 || sentTo.isEmpty) return;
    if (await _send(sentTo)) {
      showCustomToast(toastMsg: StringConstants.otpResent.tr());
    }
  }

  Future<bool> _send(String phone) async {
    isLoading = true;
    notifyListeners();
    try {
      await AuthApiService.authServiceInstance.sendOtp(phone: phone);
      sentTo = phone;
      _startResendTimer();
      return true;
    } on ApiException catch (e) {
      showCustomToast(
          toastMsg: _messageOf(e) ?? StringConstants.otpSendFailed.tr(),
          isError: true);
      return false;
    } catch (_) {
      showCustomToast(
          toastMsg: StringConstants.otpSendFailed.tr(), isError: true);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    resendIn = resendAfterSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      resendIn--;
      if (resendIn <= 0) timer.cancel();
      notifyListeners();
    });
  }

  // -------------------------------------------------------------- verify --

  void onOtpChanged({required BuildContext context}) {
    notifyListeners();
    // submit as soon as all digits are in (also for SMS autofill)
    if (isOtpComplete && !isLoading) verifyCode(context: context);
  }

  Future<void> verifyCode({required BuildContext context}) async {
    if (!isOtpComplete || isLoading) return;
    closeKeyboard(context: context);
    TextInput.finishAutofillContext();
    isLoading = true;
    notifyListeners();
    try {
      final authModel = await AuthApiService.authServiceInstance
          .verifyOtp(phone: sentTo, code: otpController.text);
      if (!context.mounted) return;
      final authProvider = context.read<AuthProvider>();
      final subscriptionProvider = context.read<SubscriptionProvider>();
      final locationProvider = context.read<LocationProvider>();
      await authProvider.updateAuthModel(authModel: authModel);
      await authProvider.loadFromStorage();
      await subscriptionProvider.load();
      await locationProvider.resetToCurrentLocation();
      if (!context.mounted) return;

      _reset();
      NavigatorUtils.navigatorUtilsInstance.navigatorClearStack(
        context,
        authProvider.myProfile == null ||
                authProvider.authModel?.isOnboarded != true
            ? MyRoutes.profileSetupScreen
            : MyRoutes.dashboardScreen,
      );
    } on ApiException catch (e) {
      otpController.clear();
      showCustomToast(
          toastMsg: _messageOf(e) ?? StringConstants.invalidOtp.tr(),
          isError: true);
    } catch (_) {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void changeNumber({required BuildContext context}) {
    otpController.clear();
    NavigatorUtils.navigatorUtilsInstance.navigatorPopScreen(context);
  }

  /// Server messages are user-facing ("The code is wrong or has expired");
  /// connection errors are not.
  String? _messageOf(ApiException e) {
    if (e is FetchDataException) return null;
    final message = e.message ?? '';
    return message.isEmpty || message.startsWith('{') ? null : message;
  }

  void _reset() {
    _resendTimer?.cancel();
    resendIn = 0;
    phoneController.clear();
    otpController.clear();
    sentTo = '';
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}
