import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:love_loop/config/styles.dart';
import 'package:tuple/tuple.dart';

import '../constants/app_constants.dart';

enum TextStyleEnum { regular, medium, semiBold, bold }

extension TextStyleExtension on TextStyleEnum {
  FontWeight get value {
    switch (this) {
      case TextStyleEnum.regular:
        return FontWeight.w400;
      case TextStyleEnum.medium:
        return FontWeight.w500;
      case TextStyleEnum.semiBold:
        return FontWeight.w600;
      case TextStyleEnum.bold:
        return FontWeight.w800;
    }
  }
}

TextStyle _poppins(Color color, Tuple2<double, TextStyleEnum> t,
    {double? height}) {
  return GoogleFonts.poppins(
    color: color,
    fontSize: t.item1,
    fontWeight: t.item2.value,
    height: height,
  );
}

TextStyle textStylePrimary(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.primary, tupleTextStyle);

TextStyle textStyleWhite(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle,
        double? height}) =>
    _poppins(AppColours.colorWhite, tupleTextStyle, height: height);

TextStyle textStyleDark(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.textDarkColor, tupleTextStyle);

TextStyle textStyleLabel(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.textLabelColor, tupleTextStyle);

TextStyle textStyleHeading(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle,
        Color? color,
        double? height}) =>
    _poppins(color ?? AppColours.textHeadingColor, tupleTextStyle,
        height: height ?? 1.2);

TextStyle textStyleParagraph(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle,
        double? height}) =>
    _poppins(AppColours.textParagraphColor, tupleTextStyle, height: height);

TextStyle textStyleLight(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.textLightColor, tupleTextStyle);

TextStyle textStylePlaceHolder(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.textPlaceHolderColor, tupleTextStyle);

TextStyle textStyleDanger(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.textDangerColor, tupleTextStyle);

TextStyle textStyleSuccess(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle}) =>
    _poppins(AppColours.textSuccessColor, tupleTextStyle);

TextStyle textStyleCustom(
        {required Tuple2<double, TextStyleEnum> tupleTextStyle,
        required Color color}) =>
    _poppins(color, tupleTextStyle);

/// Heading — getters so the `.sp` value is read after ScreenUtil is ready
Tuple2<double, TextStyleEnum> get tupleHeading1 =>
    Tuple2(textSizeHeadlineH1, TextStyleEnum.bold);
Tuple2<double, TextStyleEnum> get tupleHeading2 =>
    Tuple2(textSizeHeadlineH2, TextStyleEnum.semiBold);
Tuple2<double, TextStyleEnum> get tupleHeading3 =>
    Tuple2(textSizeHeadlineH3, TextStyleEnum.semiBold);
Tuple2<double, TextStyleEnum> get tupleHeading4 =>
    Tuple2(textSizeHeadlineH4, TextStyleEnum.semiBold);
Tuple2<double, TextStyleEnum> get tupleHeading5 =>
    Tuple2(textSizeHeadlineH5, TextStyleEnum.semiBold);
Tuple2<double, TextStyleEnum> get tupleHeading6 =>
    Tuple2(textSizeHeadlineH6, TextStyleEnum.semiBold);

/// Body
Tuple2<double, TextStyleEnum> get tupleInputText =>
    Tuple2(textSizeLabel, TextStyleEnum.regular);
Tuple2<double, TextStyleEnum> get tupleSmall =>
    Tuple2(textSizeSmall, TextStyleEnum.regular);
Tuple2<double, TextStyleEnum> get tupleSmallMedium =>
    Tuple2(textSizeSmall, TextStyleEnum.medium);
Tuple2<double, TextStyleEnum> get tupleSmallSemiBold =>
    Tuple2(textSizeSmall, TextStyleEnum.semiBold);
Tuple2<double, TextStyleEnum> get tupleLabel =>
    Tuple2(textSizeLabel, TextStyleEnum.medium);
Tuple2<double, TextStyleEnum> get tupleButtonText =>
    Tuple2(textSizeLabel, TextStyleEnum.semiBold);

/// Paragraph
Tuple2<double, TextStyleEnum> get tuplePRegular =>
    Tuple2(textSizeParagraph, TextStyleEnum.regular);
Tuple2<double, TextStyleEnum> get tuplePMedium =>
    Tuple2(textSizeParagraph, TextStyleEnum.medium);
Tuple2<double, TextStyleEnum> get tuplePSemiBold =>
    Tuple2(textSizeParagraph, TextStyleEnum.semiBold);

/// Large
Tuple2<double, TextStyleEnum> get tupleLargeMedium =>
    Tuple2(textSizeHeadlineH6, TextStyleEnum.medium);
Tuple2<double, TextStyleEnum> get tupleLargeSemiBold =>
    Tuple2(textSizeHeadlineH6, TextStyleEnum.semiBold);
Tuple2<double, TextStyleEnum> get tupleLargeBold =>
    Tuple2(textSizeHeadlineH6, TextStyleEnum.bold);

/// Extra small
Tuple2<double, TextStyleEnum> get tupleExtraSmallRegular =>
    Tuple2(textSizeExtraSmall, TextStyleEnum.regular);
Tuple2<double, TextStyleEnum> get tupleExtraSmallSemiBold =>
    Tuple2(textSizeExtraSmall, TextStyleEnum.semiBold);
