import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';

class PlanFeature {
  final String text;
  final bool included;

  PlanFeature(this.text, {this.included = true});
}

class PlanCardData {
  final SubscriptionPlanType type;
  final String price;
  final String priceSuffix;
  final Gradient gradient;
  final IconData icon;
  final String? badge;
  final String? subtitle;
  final List<PlanFeature> features;

  PlanCardData({
    required this.type,
    required this.price,
    required this.priceSuffix,
    required this.gradient,
    required this.icon,
    required this.features,
    this.badge,
    this.subtitle,
  });
}

class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.data,
    required this.isCurrent,
    required this.onChoose,
  });

  final PlanCardData data;
  final bool isCurrent;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final isPremium = data.type == SubscriptionPlanType.premiumMonthly;
    final String buttonText;
    if (isCurrent) {
      buttonText = StringConstants.currentPlan.tr();
    } else if (isPremium) {
      buttonText = StringConstants.subscribeFor.tr(args: [data.price]);
    } else {
      buttonText = StringConstants.switchToPlan.tr(args: [data.type.titleKey.tr()]);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColours.colorWhite,
        borderRadius: BorderRadius.circular(borderRadiusXL),
        border: Border.all(
          color: isCurrent ? AppColours.primary : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // header
          Container(
            padding: EdgeInsets.all(spacingLG.r),
            decoration: BoxDecoration(
              gradient: data.gradient,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(borderRadiusXL - 2)),
            ),
            child: Row(
              children: [
                Icon(data.icon, color: Colors.white, size: 32.r),
                SizedBox(width: spacingMD.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.type.titleKey.tr(),
                          style: textStyleWhite(tupleTextStyle: tupleHeading5)),
                      if (data.subtitle != null)
                        Text(data.subtitle!,
                            style: textStyleWhite(tupleTextStyle: tupleSmall)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (data.badge != null)
                      Container(
                        margin: EdgeInsets.only(bottom: spacingXS.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: spacingSM.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(borderRadiusMax),
                        ),
                        child: Text(data.badge!,
                            style: textStyleWhite(
                                tupleTextStyle: tupleExtraSmallSemiBold)),
                      ),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                              text: data.price,
                              style: textStyleWhite(
                                  tupleTextStyle: tupleHeading4)),
                          TextSpan(
                              text: data.priceSuffix,
                              style:
                                  textStyleWhite(tupleTextStyle: tupleSmall)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // features
          Padding(
            padding: EdgeInsets.fromLTRB(
                spacingLG.w, spacingLG.h, spacingLG.w, spacingSM.h),
            child: Column(
              children: data.features
                  .map((f) => Padding(
                        padding: EdgeInsets.only(bottom: spacingSM.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              f.included
                                  ? Icons.check_circle_rounded
                                  : Icons.remove_circle_outline,
                              size: 20.r,
                              color: f.included
                                  ? AppColours.likeColor
                                  : AppColours.textPlaceHolderColor,
                            ),
                            SizedBox(width: spacingSM.w),
                            Expanded(
                              child: Text(
                                f.text,
                                style: f.included
                                    ? textStyleDark(
                                        tupleTextStyle: tuplePRegular)
                                    : textStyleLight(
                                        tupleTextStyle: tuplePRegular),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
                spacingLG.w, 0, spacingLG.w, spacingLG.h),
            child: PrimaryButton(
              title: buttonText,
              gradient: data.gradient,
              isDisabled: isCurrent,
              onPressed: onChoose,
            ),
          ),
        ],
      ),
    );
  }
}
