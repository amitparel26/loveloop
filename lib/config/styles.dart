import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class AppColours {
  // brand
  static const primary = Color(0xFF7B2FF7);
  static const primaryLight = Color(0xFFEDE0FE);
  static const primarySubtle = Color(0xFFF5EEFF);
  static const secondary = Color(0xFFFF6B81);
  static const tertiary = Color(0xFF5A28CC);

  static final colorWhite = HexColor('#FFFFFF');
  static final colorBlack = HexColor('#000000');

  static final fieldBorder = HexColor('#E2E8F0');
  static final offWhiteColor = HexColor('#F9F8F5');

  // text colors
  static final textDangerColor = HexColor('#ED3B3B');
  static final textPlaceHolderColor = HexColor('#BBBEC5');
  static final textLabelColor = HexColor('#2D3036');
  static final textHeadingColor = HexColor('#21262E');
  static final textDarkColor = HexColor('#14161B');
  static final textParagraphColor = HexColor('#505965');
  static final textLightColor = HexColor('#6B7280');
  static final textSuccessColor = HexColor('#02C576');

  // border colors
  static final borderLightColor = HexColor('#D1D3D8');
  static final borderSubtleLightColor = HexColor('#F0F1F2');

  // background colors
  static final bgBodyColor = HexColor('#F5F6F7');
  static final bgDangerSubtleColor = HexColor('#FDEBEB');
  static final bgSuccessSubtleColor = HexColor('#E6F9F1');
  static final bgDarkColor = HexColor('#111418');

  // swipe actions
  static final nopeColor = HexColor('#FF4458');
  static final likeColor = HexColor('#2DD4A0');
  static final superLikeColor = HexColor('#1EA1F7');
  static final rewindColor = HexColor('#F5B748');
  static final boostColor = HexColor('#A65CF0');

  // plans
  static final freePlanColor = HexColor('#6B7280');
  static final premiumPlanColor = HexColor('#E6A817');
  static final payPerMatchPlanColor = HexColor('#7B4DFF');

  static LinearGradient get brandGradient => const LinearGradient(
        colors: [primary, secondary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get goldGradient => LinearGradient(
        colors: [HexColor('#F7C948'), HexColor('#E09B12')],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get payPerMatchGradient => LinearGradient(
        colors: [HexColor('#9D7BFF'), HexColor('#5B2EE6')],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get cardShadeGradient => LinearGradient(
        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
        begin: Alignment.center,
        end: Alignment.bottomCenter,
      );
}
