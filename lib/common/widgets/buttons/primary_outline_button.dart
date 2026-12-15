import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';

class PrimaryOutlineButton extends StatelessWidget {
  const PrimaryOutlineButton({
    super.key,
    required this.title,
    this.onPressed,
    this.width,
    this.color,
  });

  final String title;
  final VoidCallback? onPressed;
  final double? width;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColours.primary;
    return SizedBox(
      width: width ?? double.infinity,
      height: commonButtonHeight.h,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: c, width: 1.5),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadiusMax)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(title,
              style: textStyleCustom(tupleTextStyle: tupleButtonText, color: c)),
        ),
      ),
    );
  }
}
