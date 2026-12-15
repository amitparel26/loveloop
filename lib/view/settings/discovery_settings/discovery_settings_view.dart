import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/custom_chip.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/settings_provider.dart';
import 'package:provider/provider.dart';

class DiscoverySettingsView extends StatefulWidget {
  const DiscoverySettingsView({super.key});

  @override
  State<DiscoverySettingsView> createState() => _DiscoverySettingsViewState();
}

class _DiscoverySettingsViewState extends State<DiscoverySettingsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<SettingsProvider>().loadDiscoverySettings());
  }

  Widget _card({required Widget child}) => Container(
        margin: EdgeInsets.only(bottom: spacingLG.h),
        padding: EdgeInsets.all(spacingLG.r),
        decoration: BoxDecoration(
          color: AppColours.colorWhite,
          borderRadius: BorderRadius.circular(borderRadiusLg),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(builder: (context, provider, _) {
      final s = provider.settings;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) provider.saveAndClose(context: context);
        },
        child: ModalProgressHUD(
          inAsyncCall: provider.isLoading,
          child: Scaffold(
            backgroundColor: AppColours.bgBodyColor,
            appBar: AppBar(
              backgroundColor: AppColours.colorWhite,
              surfaceTintColor: AppColours.colorWhite,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => provider.saveAndClose(context: context),
              ),
              title: Text(StringConstants.discoverySettings.tr(),
                  style: textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
              actions: [
                TextButton(
                  onPressed: () => provider.saveAndClose(context: context),
                  child: Text(StringConstants.done.tr(),
                      style: textStylePrimary(tupleTextStyle: tuplePSemiBold)),
                ),
              ],
            ),
            body: ResponsiveCenter(
              child: ListView(
                padding: EdgeInsets.all(spacingLG.w),
                children: [
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(StringConstants.maximumDistance.tr(),
                                  style: textStyleLabel(
                                      tupleTextStyle: tuplePMedium)),
                            ),
                            Text('${s.maxDistanceKm.round()} km',
                                style: textStyleLight(
                                    tupleTextStyle: tuplePRegular)),
                          ],
                        ),
                        Slider(
                          value: s.maxDistanceKm.clamp(2.0, 160.0).toDouble(),
                          min: 2,
                          max: 160,
                          activeColor: AppColours.primary,
                          onChanged: provider.setDistance,
                        ),
                      ],
                    ),
                  ),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(StringConstants.ageRange.tr(),
                                  style: textStyleLabel(
                                      tupleTextStyle: tuplePMedium)),
                            ),
                            Text('${s.minAge} - ${s.maxAge}',
                                style: textStyleLight(
                                    tupleTextStyle: tuplePRegular)),
                          ],
                        ),
                        RangeSlider(
                          values: RangeValues(
                              s.minAge.toDouble(), s.maxAge.toDouble()),
                          min: minAge.toDouble(),
                          max: maxAge.toDouble(),
                          activeColor: AppColours.primary,
                          onChanged: (v) {
                            if (v.end - v.start >= 2) provider.setAgeRange(v);
                          },
                        ),
                      ],
                    ),
                  ),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(StringConstants.showMeTitle.tr(),
                            style: textStyleLabel(tupleTextStyle: tuplePMedium)),
                        SizedBox(height: spacingMD.h),
                        Wrap(
                          spacing: spacingSM.w,
                          children: ShowMe.values
                              .map((v) => CustomChip(
                                    label: v.labelKey.tr(),
                                    isSelected: s.showMe == v,
                                    onTap: () => provider.setShowMe(v),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  _card(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: s.verifiedOnly,
                      activeTrackColor: AppColours.primary,
                      onChanged: provider.setVerifiedOnly,
                      secondary: Icon(Icons.verified,
                          color: AppColours.superLikeColor, size: 26.r),
                      title: Text(StringConstants.verifiedOnly.tr(),
                          style: textStyleLabel(tupleTextStyle: tuplePMedium)),
                      subtitle: Text(StringConstants.verifiedOnlyHint.tr(),
                          style: textStyleLight(tupleTextStyle: tupleSmall)),
                    ),
                  ),
                  _card(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: s.showMeOnLoveLoop,
                      activeTrackColor: AppColours.primary,
                      onChanged: provider.setVisible,
                      title: Text(StringConstants.showMeOnLoveLoop.tr(),
                          style: textStyleLabel(tupleTextStyle: tuplePMedium)),
                      subtitle: Text(StringConstants.showMeOnLoveLoopHint.tr(),
                          style: textStyleLight(tupleTextStyle: tupleSmall)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
