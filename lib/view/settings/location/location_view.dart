import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/buttons/primary_outline_button.dart';
import 'package:love_loop/common/widgets/common_app_bar.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/location_model.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/location_provider.dart';
import 'package:provider/provider.dart';

/// Switch Discover to another city, and keep a list of saved cities so the
/// user can jump between them.
class LocationView extends StatefulWidget {
  const LocationView({super.key});

  @override
  State<LocationView> createState() => _LocationViewState();
}

class _LocationViewState extends State<LocationView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<LocationProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(builder: (context, provider, _) {
      return ModalProgressHUD(
        inAsyncCall: provider.isLoading,
        child: Scaffold(
          backgroundColor: AppColours.bgBodyColor,
          appBar: CommonAppBar(title: StringConstants.location.tr()),
          body: ResponsiveCenter(
            child: ListView(
              padding: EdgeInsets.all(spacingLG.w),
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      left: spacingXS.w, right: spacingXS.w, bottom: spacingLG.h),
                  child: Text(StringConstants.locationHint.tr(),
                      style: textStyleLight(tupleTextStyle: tupleSmall)),
                ),
                _Card(
                  children: [
                    _LocationTile(
                      icon: Icons.my_location,
                      title: StringConstants.myCurrentLocation.tr(),
                      subtitle: StringConstants.myCurrentLocationHint.tr(),
                      isActive: provider.isUsingCurrentLocation,
                      onTap: () =>
                          provider.switchTo(context: context, location: null),
                    ),
                  ],
                ),
                _SectionTitle(StringConstants.savedLocations.tr()),
                if (provider.savedLocations.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: spacingXS.w, vertical: spacingSM.h),
                    child: Text(StringConstants.noSavedLocations.tr(),
                        style: textStyleLight(tupleTextStyle: tupleSmall)),
                  )
                else
                  _Card(
                    children: provider.savedLocations
                        .map((l) => _LocationTile(
                              icon: Icons.place_outlined,
                              title: l.name,
                              subtitle: l.country,
                              isActive: provider.isActive(l),
                              onTap: () =>
                                  provider.switchTo(context: context, location: l),
                              onRemove: () =>
                                  provider.remove(context: context, location: l),
                            ))
                        .toList(),
                  ),
                SizedBox(height: spacingXL.h),
                PrimaryOutlineButton(
                  title: StringConstants.addNewLocation.tr(),
                  onPressed: () => _showAddLocationSheet(context),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

Future<void> _showAddLocationSheet(BuildContext context) async {
  final provider = context.read<LocationProvider>();
  provider.setSearchQuery('');
  final picked = await showModalBottomSheet<LocationModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColours.colorWhite,
    shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(borderRadiusXL))),
    builder: (_) => ChangeNotifierProvider.value(
      value: provider,
      child: const _AddLocationSheet(),
    ),
  );
  if (picked != null && context.mounted) {
    await provider.addAndSwitch(context: context, location: picked);
  }
}

class _AddLocationSheet extends StatelessWidget {
  const _AddLocationSheet();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationProvider>();
    final results = provider.searchResults;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            SizedBox(height: spacingSM.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColours.borderLightColor,
                borderRadius: BorderRadius.circular(borderRadiusMax),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(spacingLG.w),
              child: TextField(
                autofocus: true,
                onChanged: provider.setSearchQuery,
                style: textStyleDark(tupleTextStyle: tupleInputText),
                decoration: InputDecoration(
                  hintText: StringConstants.searchCity.tr(),
                  hintStyle:
                      textStylePlaceHolder(tupleTextStyle: tupleInputText),
                  prefixIcon:
                      Icon(Icons.search, color: AppColours.textLightColor),
                  filled: true,
                  fillColor: AppColours.bgBodyColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(borderRadiusMax),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(StringConstants.noCityFound.tr(),
                          style: textStyleLight(tupleTextStyle: tuplePRegular)))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final l = results[i];
                        return ListTile(
                          leading: Icon(Icons.place_outlined,
                              color: AppColours.textLabelColor),
                          title: Text(l.name,
                              style: textStyleLabel(
                                  tupleTextStyle: tuplePMedium)),
                          subtitle: l.country == null
                              ? null
                              : Text(l.country!,
                                  style: textStyleLight(
                                      tupleTextStyle: tupleSmall)),
                          trailing: provider.isActive(l)
                              ? const Icon(Icons.check_circle,
                                  color: AppColours.primary)
                              : provider.isSaved(l)
                                  ? Icon(Icons.bookmark,
                                      color: AppColours.textLightColor)
                                  : null,
                          onTap: () => Navigator.of(context).pop(l),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: spacingXS.w, top: spacingXL.h, bottom: spacingSM.h),
      child: Text(title.toUpperCase(),
          style: textStyleLight(tupleTextStyle: tupleExtraSmallSemiBold)),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColours.colorWhite,
        borderRadius: BorderRadius.circular(borderRadiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isActive,
    required this.onTap,
    this.onRemove,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon,
          color: isActive ? AppColours.primary : AppColours.textLabelColor),
      title: Text(title,
          style: textStyleCustom(
              tupleTextStyle: tuplePMedium,
              color: isActive
                  ? AppColours.primary
                  : AppColours.textDarkColor)),
      subtitle: (subtitle ?? '').isEmpty
          ? null
          : Text(subtitle!, style: textStyleLight(tupleTextStyle: tupleSmall)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isActive)
            const Icon(Icons.check_circle, color: AppColours.primary),
          if (onRemove != null)
            IconButton(
              tooltip: StringConstants.remove.tr(),
              onPressed: onRemove,
              icon: Icon(Icons.close, color: AppColours.textLightColor),
            ),
        ],
      ),
    );
  }
}
