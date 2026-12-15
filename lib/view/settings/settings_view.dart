import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/common_app_bar.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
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
import 'package:love_loop/view_models/location_provider.dart';
import 'package:love_loop/view_models/settings_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = NavigatorUtils.navigatorUtilsInstance;
    final sub = context.watch<SubscriptionProvider>();
    final phone = context.watch<AuthProvider>().authModel?.phone ?? '';

    return Consumer<SettingsProvider>(builder: (context, provider, _) {
      return ModalProgressHUD(
        inAsyncCall: provider.isLoading,
        child: Scaffold(
          backgroundColor: AppColours.bgBodyColor,
          appBar: CommonAppBar(title: StringConstants.settings.tr()),
          body: ResponsiveCenter(
            child: ListView(
              padding: EdgeInsets.all(spacingLG.w),
              children: [
                _Group(
                  title: StringConstants.subscription.tr(),
                  children: [
                    _Tile(
                      icon: Icons.workspace_premium,
                      iconColor: AppColours.premiumPlanColor,
                      title: StringConstants.myPlan.tr(),
                      trailingText: sub.plan.titleKey.tr(),
                      onTap: () => sub.openPlans(context: context),
                    ),
                  ],
                ),
                _Group(
                  title: StringConstants.discoverySettings.tr(),
                  children: [
                    _Tile(
                      icon: Icons.tune,
                      title: StringConstants.discoverySettings.tr(),
                      onTap: () async {
                        final discover = context.read<DiscoverProvider>();
                        final changed = await nav.navigatorPushedName(
                            context, MyRoutes.discoverySettingsScreen);
                        if (changed == true) discover.loadFeed();
                      },
                    ),
                    _Tile(
                      icon: Icons.place_outlined,
                      title: StringConstants.location.tr(),
                      trailingText: context
                              .watch<LocationProvider>()
                              .activeLocation
                              ?.name ??
                          StringConstants.myCurrentLocation.tr(),
                      onTap: () => context
                          .read<LocationProvider>()
                          .openLocations(context: context),
                    ),
                  ],
                ),
                _Group(
                  title: StringConstants.account.tr(),
                  children: [
                    _Tile(
                      icon: Icons.phone_iphone,
                      title: StringConstants.phoneNumber.tr(),
                      trailingText: phone,
                    ),
                    _Tile(
                      icon: Icons.logout,
                      title: StringConstants.logout.tr(),
                      onTap: () => provider.logout(context: context),
                    ),
                    _Tile(
                      icon: Icons.delete_outline,
                      iconColor: AppColours.textDangerColor,
                      title: StringConstants.deleteAccount.tr(),
                      titleColor: AppColours.textDangerColor,
                      onTap: () => provider.deleteAccount(context: context),
                    ),
                  ],
                ),
                SizedBox(height: spacingLG.h),
                Center(
                  child: Text(
                    '${FlavorsConfig.appName} · ${StringConstants.appVersion.tr(args: ['1.0.0'])}',
                    style: textStyleLight(tupleTextStyle: tupleSmall),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: spacingLG.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: spacingXS.w, bottom: spacingSM.h),
            child: Text(title.toUpperCase(),
                style: textStyleLight(tupleTextStyle: tupleExtraSmallSemiBold)),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColours.colorWhite,
              borderRadius: BorderRadius.circular(borderRadiusLg),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.trailingText,
    this.onTap,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? AppColours.textLabelColor),
      title: Text(title,
          style: textStyleCustom(
              tupleTextStyle: tuplePMedium,
              color: titleColor ?? AppColours.textDarkColor)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 160.w),
              child: Text(trailingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyleLight(tupleTextStyle: tupleSmall)),
            ),
          if (onTap != null)
            Icon(Icons.chevron_right, color: AppColours.textLightColor),
        ],
      ),
    );
  }
}
