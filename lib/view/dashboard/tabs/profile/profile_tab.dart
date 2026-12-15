import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/discover_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sub = context.watch<SubscriptionProvider>();
    final profile = auth.myProfile;
    final nav = NavigatorUtils.navigatorUtilsInstance;

    return SafeArea(
      bottom: false,
      child: ResponsiveCenter(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: spacingXL.w),
          children: [
            Row(
              children: [
                Text(StringConstants.tabProfile.tr(),
                    style: textStyleHeading(tupleTextStyle: tupleHeading4)),
                const Spacer(),
                IconButton(
                  onPressed: () =>
                      nav.navigatorPushedName(context, MyRoutes.settingsScreen),
                  icon: Icon(Icons.settings_outlined,
                      color: AppColours.textLabelColor, size: 26.r),
                ),
              ],
            ),
            SizedBox(height: spacingLG.h),

            // avatar + completion ring
            Center(
              child: GestureDetector(
                onTap: profile == null
                    ? null
                    : () => nav.navigatorPushedName(
                        context, MyRoutes.profileDetailsScreen,
                        dataToBeSend: ProfileDetailsArgs(profile: profile)),
                child: SizedBox(
                  width: 140.r,
                  height: 140.r,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 140.r,
                        height: 140.r,
                        child: CircularProgressIndicator(
                          value: auth.profileCompletion / 100,
                          strokeWidth: 5,
                          color: AppColours.primary,
                          backgroundColor: AppColours.borderSubtleLightColor,
                        ),
                      ),
                      ClipOval(
                        child: CustomNetworkImage(
                            url: profile?.mainPhoto,
                            width: 124.r,
                            height: 124.r),
                      ),
                      Positioned(
                        bottom: 0,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: spacingSM.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            gradient: AppColours.brandGradient,
                            borderRadius:
                                BorderRadius.circular(borderRadiusMax),
                          ),
                          child: Text(
                            StringConstants.profileCompletion
                                .tr(args: ['${auth.profileCompletion}']),
                            style: textStyleWhite(
                                tupleTextStyle: tupleExtraSmallSemiBold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: spacingMD.h),
            Center(
              child: Text(
                '${profile?.firstName ?? ''}, ${profile?.age ?? ''}',
                style: textStyleHeading(tupleTextStyle: tupleHeading5),
              ),
            ),
            SizedBox(height: spacingLG.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RoundAction(
                  icon: Icons.settings,
                  label: StringConstants.settings.tr(),
                  onTap: () =>
                      nav.navigatorPushedName(context, MyRoutes.settingsScreen),
                ),
                SizedBox(width: spacing3XL.w),
                _RoundAction(
                  icon: Icons.edit,
                  label: StringConstants.editProfile.tr(),
                  highlighted: true,
                  onTap: () => nav.navigatorPushedName(
                      context, MyRoutes.editProfileScreen),
                ),
              ],
            ),
            SizedBox(height: spacing2XL.h),

            // current plan card
            _PlanCard(sub: sub),
            SizedBox(height: spacingLG.h),
            _StatRow(
              items: [
                _Stat(
                    icon: Icons.favorite,
                    color: AppColours.likeColor,
                    value: sub.likesLeft == null ? '∞' : '${sub.likesLeft}',
                    label: StringConstants.likeLabel.tr()),
                _Stat(
                    icon: Icons.star_rounded,
                    color: AppColours.superLikeColor,
                    value: '${sub.superLikesLeft}',
                    label: StringConstants.superLabel.tr()),
                _Stat(
                    icon: Icons.bolt,
                    color: AppColours.boostColor,
                    value: '${sub.boostsLeft}',
                    label: 'BOOST'),
              ],
            ),
            SizedBox(height: spacing3XL.h),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              gradient: highlighted ? AppColours.brandGradient : null,
              color: highlighted ? null : AppColours.bgBodyColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon,
                color: highlighted ? Colors.white : AppColours.textLightColor),
          ),
          SizedBox(height: spacingXS.h),
          Text(label, style: textStyleLight(tupleTextStyle: tupleSmallMedium)),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.sub});

  final SubscriptionProvider sub;

  @override
  Widget build(BuildContext context) {
    final plan = sub.plan;
    final gradient = switch (plan) {
      SubscriptionPlanType.premiumMonthly => AppColours.goldGradient,
      SubscriptionPlanType.payPerMatch => AppColours.payPerMatchGradient,
      SubscriptionPlanType.free => AppColours.brandGradient,
    };
    final expires = sub.subscription.expiresAt;

    return GestureDetector(
      onTap: () => sub.openPlans(context: context),
      child: Container(
        padding: EdgeInsets.all(spacingLG.r),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadiusLg),
        ),
        child: Row(
          children: [
            Icon(
              plan == SubscriptionPlanType.premiumMonthly
                  ? Icons.workspace_premium
                  : plan == SubscriptionPlanType.payPerMatch
                      ? Icons.lock_open_rounded
                      : Icons.all_inclusive_rounded,
              color: Colors.white,
              size: 36.r,
            ),
            SizedBox(width: spacingMD.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(StringConstants.myPlan.tr(),
                      style: textStyleWhite(tupleTextStyle: tupleSmall)),
                  Text(plan.titleKey.tr(),
                      style: textStyleWhite(tupleTextStyle: tupleHeading5)),
                  if (plan == SubscriptionPlanType.premiumMonthly &&
                      expires != null)
                    Text(
                      StringConstants.premiumValidTill
                          .tr(args: [DateFormat('d MMM yyyy').format(expires)]),
                      style: textStyleWhite(tupleTextStyle: tupleSmall),
                    ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: spacingMD.w, vertical: spacingX.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(borderRadiusMax),
              ),
              child: Text(
                plan == SubscriptionPlanType.premiumMonthly
                    ? StringConstants.managePlan.tr()
                    : StringConstants.upgrade.tr(),
                style: textStyleDark(tupleTextStyle: tupleSmallSemiBold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  _Stat(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.items});

  final List<_Stat> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items
          .map((s) => Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: spacingXS.w),
                  padding: EdgeInsets.symmetric(vertical: spacingMD.h),
                  decoration: BoxDecoration(
                    color: AppColours.bgBodyColor,
                    borderRadius: BorderRadius.circular(borderRadiusLg),
                  ),
                  child: Column(
                    children: [
                      Icon(s.icon, color: s.color),
                      SizedBox(height: spacingXS.h),
                      Text(s.value,
                          style: textStyleDark(tupleTextStyle: tupleLargeBold)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(s.label,
                            style: textStyleLight(
                                tupleTextStyle: tupleExtraSmallSemiBold)),
                      ),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }
}
