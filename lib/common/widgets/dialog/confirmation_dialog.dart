import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/common/widgets/buttons/primary_outline_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';

/// returns true when the user confirms
Future<bool> showConfirmationDialog({
  required BuildContext context,
  required String title,
  String? message,
  String? confirmText,
  String? cancelText,
  bool isDanger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: spacingXL.w),
      backgroundColor: AppColours.colorWhite,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusLg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: EdgeInsets.all(spacing2XL.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: textStyleHeading(tupleTextStyle: tupleHeading6)),
              if (message != null) ...[
                SizedBox(height: spacingMD.h),
                Text(message,
                    textAlign: TextAlign.center,
                    style: textStyleParagraph(tupleTextStyle: tuplePRegular)),
              ],
              SizedBox(height: spacing2XL.h),
              PrimaryButton(
                title: confirmText ?? StringConstants.yes.tr(),
                gradient: isDanger
                    ? LinearGradient(colors: [
                        AppColours.textDangerColor,
                        AppColours.textDangerColor
                      ])
                    : null,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              SizedBox(height: spacingMD.h),
              PrimaryOutlineButton(
                title: cancelText ?? StringConstants.cancel.tr(),
                color: AppColours.textLightColor,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}
