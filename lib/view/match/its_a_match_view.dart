import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:provider/provider.dart';

class ItsAMatchView extends StatefulWidget {
  const ItsAMatchView({super.key});

  @override
  State<ItsAMatchView> createState() => _ItsAMatchViewState();
}

class _ItsAMatchViewState extends State<ItsAMatchView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700))
    ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final match = ModalRoute.of(context)!.settings.arguments as MatchModel;
    final me = context.read<AuthProvider>().myProfile;
    final scale =
        CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    final double photo = ResponsiveUtils.isSmallPhone(context) ? 120 : 150;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColours.primary.withValues(alpha: 0.95),
              AppColours.tertiary,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing2XL.w),
              child: Column(
                children: [
                  const Spacer(),
                  ScaleTransition(
                    scale: scale,
                    child: Text(
                      StringConstants.itsAMatch.tr(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pacifico(
                          fontSize: 44.sp, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: spacingSM.h),
                  Text(
                    StringConstants.youAndLikedEachOther
                        .tr(args: [match.user?.firstName ?? '']),
                    textAlign: TextAlign.center,
                    style: textStyleWhite(tupleTextStyle: tuplePRegular),
                  ),
                  if (match.viaPayment) ...[
                    SizedBox(height: spacingSM.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: spacingMD.w, vertical: spacingXS.h),
                      decoration: BoxDecoration(
                        gradient: AppColours.payPerMatchGradient,
                        borderRadius: BorderRadius.circular(borderRadiusMax),
                      ),
                      child: Text(StringConstants.unlockedMatchNote.tr(),
                          style: textStyleWhite(tupleTextStyle: tupleSmallMedium)),
                    ),
                  ],
                  SizedBox(height: spacing3XL.h),
                  ScaleTransition(
                    scale: scale,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _photo(me?.mainPhoto, photo, -0.12),
                        SizedBox(width: spacingMD.w),
                        _photo(match.user?.mainPhoto, photo, 0.12),
                      ],
                    ),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    title: StringConstants.sendMessage.tr(),
                    gradient: LinearGradient(
                        colors: [Colors.white, Colors.white.withValues(alpha: 0.9)]),
                    widget: Text(StringConstants.sendMessage.tr(),
                        style: textStylePrimary(tupleTextStyle: tupleButtonText)),
                    onPressed: () => NavigatorUtils.navigatorUtilsInstance
                        .navigatorPushReplacementNamed(
                            context, MyRoutes.chatScreen,
                            dataToBeSend: match),
                  ),
                  SizedBox(height: spacingMD.h),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(StringConstants.keepSwiping.tr(),
                        style: textStyleWhite(tupleTextStyle: tupleButtonText)),
                  ),
                  SizedBox(height: spacingLG.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(String? url, double size, double angle) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: size.r,
        height: (size * 1.35).r,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadiusLg),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8)),
          ],
        ),
        child: CustomNetworkImage(
            url: url, borderRadius: BorderRadius.circular(borderRadiusMd)),
      ),
    );
  }
}
