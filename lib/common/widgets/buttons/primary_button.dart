import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';

/// Brand gradient button (same API as globall_app PrimaryButton)
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    this.title,
    this.onPressed,
    this.width,
    this.widget,
    this.isDisabled = false,
    this.isLoading = false,
    this.gradient,
  });

  final String? title;
  final VoidCallback? onPressed;
  final double? width;
  final Widget? widget;
  final bool isDisabled;
  final bool isLoading;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final bool disabled = isDisabled || isLoading;

    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Container(
        width: width ?? double.infinity,
        height: commonButtonHeight.h,
        decoration: BoxDecoration(
          gradient: gradient ?? AppColours.brandGradient,
          borderRadius: BorderRadius.circular(borderRadiusMax),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(borderRadiusMax),
            onTap: disabled ? null : onPressed,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      height: 22.r,
                      width: 22.r,
                      child: const CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : widget ??
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: spacingLG.w),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            title ?? '',
                            style:
                                textStyleWhite(tupleTextStyle: tupleButtonText),
                          ),
                        ),
                      ),
            ),
          ),
        ),
      ),
    );
  }
}
