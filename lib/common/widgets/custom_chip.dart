import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';

class CustomChip extends StatelessWidget {
  const CustomChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.icon,
    this.dark = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// translucent style used on top of profile photos
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color bg = dark
        ? Colors.white.withValues(alpha: 0.2)
        : isSelected
            ? AppColours.primaryLight
            : AppColours.colorWhite;
    final Color border = dark
        ? Colors.transparent
        : isSelected
            ? AppColours.primary
            : AppColours.borderLightColor;
    final Color fg = dark
        ? Colors.white
        : isSelected
            ? AppColours.primary
            : AppColours.textLabelColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            EdgeInsets.symmetric(horizontal: spacingMD.w, vertical: spacingX.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(borderRadiusMax),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14.r, color: fg),
              SizedBox(width: spacingXS.w),
            ],
            Text(label,
                style: textStyleCustom(
                    tupleTextStyle: tupleSmallMedium, color: fg)),
          ],
        ),
      ),
    );
  }
}
