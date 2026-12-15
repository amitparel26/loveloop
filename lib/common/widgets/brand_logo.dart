import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:love_loop/config/styles.dart';

/// "love loop" word mark with the loop-heart icon — no image assets needed.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 36, this.white = false});

  final double size;
  final bool white;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      'love loop',
      style: GoogleFonts.poppins(
        fontSize: size.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: Colors.white,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.all_inclusive_rounded,
            size: size.r * 1.1,
            color: white ? Colors.white : AppColours.primary),
        SizedBox(width: 6.w),
        white
            ? text
            : ShaderMask(
                shaderCallback: (rect) =>
                    AppColours.brandGradient.createShader(rect),
                child: text,
              ),
      ],
    );
  }
}
