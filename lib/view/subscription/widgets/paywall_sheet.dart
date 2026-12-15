import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/utils/responsive_utils.dart';

/// Small upsell sheet shown when a limit is hit
void showPaywallBottomSheet({
  required BuildContext context,
  required String title,
  String? message,
  required VoidCallback onSeePlans,
}) {
  showModalBottomSheet(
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
            Container(
              padding: EdgeInsets.all(spacingLG.r),
              decoration: BoxDecoration(
                gradient: AppColours.goldGradient,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.workspace_premium,
                  color: Colors.white, size: 36.r),
            ),
            SizedBox(height: spacingLG.h),
            Text(title,
                textAlign: TextAlign.center,
                style: textStyleHeading(tupleTextStyle: tupleHeading5)),
            if (message != null) ...[
              SizedBox(height: spacingSM.h),
              Text(message,
                  textAlign: TextAlign.center,
                  style: textStyleParagraph(tupleTextStyle: tuplePRegular)),
            ],
            SizedBox(height: spacing2XL.h),
            PrimaryButton(
              title: StringConstants.choosePlan.tr(),
              gradient: AppColours.goldGradient,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                onSeePlans();
              },
            ),
            SizedBox(height: spacingSM.h),
            TextButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(StringConstants.cancel.tr(),
                  style: textStyleLight(tupleTextStyle: tuplePMedium)),
            ),
          ],
        ),
      ),
    ),
  );
}
