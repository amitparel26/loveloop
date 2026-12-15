import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/like_model.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';

/// Pay-per-match confirmation: "Pay ₹50 to see who liked you and match".
/// Returns true if the user wants to continue to payment.
Future<bool?> showUnlockLikeSheet(
    {required BuildContext context, required LikeModel like}) {
  final price = formatPrice(SubscriptionRules.payPerMatchPrice);
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ResponsiveCenter(
      child: Container(
        decoration: BoxDecoration(
          color: AppColours.colorWhite,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(borderRadiusXL)),
        ),
        padding: EdgeInsets.fromLTRB(spacing2XL.w, spacing2XL.h, spacing2XL.w,
            spacing2XL.h + MediaQuery.paddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 110.r,
              height: 150.r,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(borderRadiusLg),
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: CustomNetworkImage(url: like.fromUser?.mainPhoto),
                    ),
                  ),
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(spacingSM.r),
                      decoration: BoxDecoration(
                        gradient: AppColours.payPerMatchGradient,
                        shape: BoxShape.circle,
                      ),
                      child:
                          Icon(Icons.favorite, color: Colors.white, size: 24.r),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: spacingLG.h),
            Text(StringConstants.unlockLikeTitle.tr(),
                textAlign: TextAlign.center,
                style: textStyleHeading(tupleTextStyle: tupleHeading5)),
            SizedBox(height: spacingSM.h),
            Text(StringConstants.unlockLikeBody.tr(args: [price]),
                textAlign: TextAlign.center,
                style: textStyleParagraph(
                    tupleTextStyle: tuplePRegular, height: 1.4)),
            SizedBox(height: spacing2XL.h),
            PrimaryButton(
              title: StringConstants.unlockFor.tr(args: [price]),
              gradient: AppColours.payPerMatchGradient,
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
            SizedBox(height: spacingSM.h),
            TextButton(
              onPressed: () => Navigator.of(sheetContext).pop(false),
              child: Text(StringConstants.cancel.tr(),
                  style: textStyleLight(tupleTextStyle: tuplePMedium)),
            ),
          ],
        ),
      ),
    ),
  );
}
