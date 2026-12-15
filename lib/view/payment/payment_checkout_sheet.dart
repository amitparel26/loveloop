import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/payment_result_model.dart';
import 'package:love_loop/service/payment/payment_service.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';

/// Order summary + pay button. Returns the payment result, or null if the
/// sheet was dismissed.
Future<PaymentResultModel?> showPaymentCheckoutSheet({
  required BuildContext context,
  required PaymentPurpose purpose,
  String? referenceId,
}) {
  return showModalBottomSheet<PaymentResultModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        PaymentCheckoutSheet(purpose: purpose, referenceId: referenceId),
  );
}

class PaymentCheckoutSheet extends StatefulWidget {
  const PaymentCheckoutSheet(
      {super.key, required this.purpose, this.referenceId});

  final PaymentPurpose purpose;
  final String? referenceId;

  @override
  State<PaymentCheckoutSheet> createState() => _PaymentCheckoutSheetState();
}

class _PaymentCheckoutSheetState extends State<PaymentCheckoutSheet> {
  bool _isPaying = false;

  Future<void> _pay() async {
    setState(() => _isPaying = true);
    final result = await PaymentService.paymentServiceInstance
        .pay(purpose: widget.purpose, referenceId: widget.referenceId);
    if (!mounted) return;
    setState(() => _isPaying = false);

    switch (result.status) {
      case PaymentStatus.success:
        showCustomToast(toastMsg: StringConstants.paymentSuccess.tr());
        Navigator.of(context).pop(result);
        break;
      case PaymentStatus.cancelled:
        showCustomToast(toastMsg: StringConstants.paymentCancelled.tr());
        break;
      case PaymentStatus.failed:
        showCustomToast(
            toastMsg: StringConstants.paymentFailed.tr(), isError: true);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount =
        PaymentService.paymentServiceInstance.priceFor(widget.purpose);
    final isPremium = widget.purpose == PaymentPurpose.premiumMonthly;
    final itemName = isPremium
        ? StringConstants.premiumMonthlyItem.tr()
        : StringConstants.unlockLikeItem.tr();

    return ResponsiveCenter(
      child: Container(
        decoration: BoxDecoration(
          color: AppColours.colorWhite,
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(borderRadiusXL)),
        ),
        padding: EdgeInsets.fromLTRB(spacing2XL.w, spacingMD.h, spacing2XL.w,
            spacing2XL.h + MediaQuery.paddingOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                    color: AppColours.borderLightColor,
                    borderRadius: BorderRadius.circular(borderRadiusMax)),
              ),
            ),
            SizedBox(height: spacingXL.h),
            Text(StringConstants.checkout.tr(),
                style: textStyleHeading(tupleTextStyle: tupleHeading5)),
            SizedBox(height: spacingXL.h),
            Container(
              padding: EdgeInsets.all(spacingLG.r),
              decoration: BoxDecoration(
                color: AppColours.bgBodyColor,
                borderRadius: BorderRadius.circular(borderRadiusLg),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(spacingSM.r),
                    decoration: BoxDecoration(
                      gradient: isPremium
                          ? AppColours.goldGradient
                          : AppColours.payPerMatchGradient,
                      borderRadius: BorderRadius.circular(borderRadiusMd),
                    ),
                    child: Icon(
                        isPremium
                            ? Icons.workspace_premium
                            : Icons.lock_open_rounded,
                        color: Colors.white),
                  ),
                  SizedBox(width: spacingMD.w),
                  Expanded(
                    child: Text(itemName,
                        style: textStyleDark(tupleTextStyle: tuplePMedium)),
                  ),
                  Text(formatPrice(amount),
                      style: textStyleDark(tupleTextStyle: tuplePSemiBold)),
                ],
              ),
            ),
            SizedBox(height: spacingLG.h),
            Row(
              children: [
                Expanded(
                  child: Text(StringConstants.total.tr(),
                      style: textStyleLabel(tupleTextStyle: tupleLargeMedium)),
                ),
                Text(formatPrice(amount),
                    style: textStyleHeading(tupleTextStyle: tupleHeading5)),
              ],
            ),
            SizedBox(height: spacing2XL.h),
            PrimaryButton(
              title: StringConstants.payNow.tr(args: [formatPrice(amount)]),
              isLoading: _isPaying,
              gradient: isPremium ? AppColours.goldGradient : null,
              onPressed: _pay,
            ),
            SizedBox(height: spacingMD.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline,
                    size: 14.r, color: AppColours.textLightColor),
                SizedBox(width: spacingXS.w),
                Flexible(
                  child: Text(StringConstants.securePayment.tr(),
                      textAlign: TextAlign.center,
                      style: textStyleLight(tupleTextStyle: tupleSmall)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
