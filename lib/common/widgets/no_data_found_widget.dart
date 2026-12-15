import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';

/// Empty state used by every list/grid in the app
class NoDataFoundWidget extends StatelessWidget {
  const NoDataFoundWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.favorite_border,
    this.buttonText,
    this.onButtonTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? buttonText;
  final VoidCallback? onButtonTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing2XL.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(spacing2XL.r),
              decoration: const BoxDecoration(
                color: AppColours.primarySubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48.r, color: AppColours.primary),
            ),
            SizedBox(height: spacingXL.h),
            Text(title,
                textAlign: TextAlign.center,
                style: textStyleHeading(tupleTextStyle: tupleHeading6)),
            if (subtitle != null) ...[
              SizedBox(height: spacingSM.h),
              Text(subtitle!,
                  textAlign: TextAlign.center,
                  style: textStyleLight(tupleTextStyle: tuplePRegular)),
            ],
            if (buttonText != null) ...[
              SizedBox(height: spacing2XL.h),
              PrimaryButton(
                  title: buttonText, onPressed: onButtonTap, width: 220.w),
            ],
          ],
        ),
      ),
    );
  }
}
