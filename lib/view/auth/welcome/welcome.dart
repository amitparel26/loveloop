import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/brand_logo.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/responsive_utils.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColours.brandGradient),
        child: SafeArea(
          child: ResponsiveCenter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing2XL.w),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const BrandLogo(size: 42, white: true),
                  SizedBox(height: spacing2XL.h),
                  Text(StringConstants.welcomeTitle.tr(),
                      textAlign: TextAlign.center,
                      style: textStyleWhite(tupleTextStyle: tupleHeading3)),
                  SizedBox(height: spacingMD.h),
                  Text(StringConstants.welcomeSubtitle.tr(),
                      textAlign: TextAlign.center,
                      style: textStyleWhite(
                          tupleTextStyle: tuplePRegular, height: 1.4)),
                  const Spacer(flex: 4),
                  Text(StringConstants.termsText.tr(),
                      textAlign: TextAlign.center,
                      style: textStyleWhite(tupleTextStyle: tupleSmall)),
                  SizedBox(height: spacingLG.h),
                  // one flow for new and returning users: phone → SMS code
                  _WhiteButton(
                    title: StringConstants.continueWithPhone.tr(),
                    filled: true,
                    onTap: () => NavigatorUtils.navigatorUtilsInstance
                        .navigatorPushedName(context, MyRoutes.loginScreen),
                  ),
                  SizedBox(height: spacing3XL.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WhiteButton extends StatelessWidget {
  const _WhiteButton(
      {required this.title, required this.filled, required this.onTap});

  final String title;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: commonButtonHeight.h,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: filled ? Colors.white : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadiusMax),
            side: const BorderSide(color: Colors.white, width: 1.5),
          ),
        ),
        child: Text(
          title,
          style: filled
              ? textStylePrimary(tupleTextStyle: tupleButtonText)
              : textStyleWhite(tupleTextStyle: tupleButtonText),
        ),
      ),
    );
  }
}
