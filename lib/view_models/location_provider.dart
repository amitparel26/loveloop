import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/common/widgets/dialog/confirmation_dialog.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/location_model.dart';
import 'package:love_loop/service/location/location_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/discover_provider.dart';
import 'package:provider/provider.dart';

class LocationProvider with ChangeNotifier {
  final _service = LocationService.locationServiceInstance;

  List<LocationModel> savedLocations = [];

  /// `null` = my current location
  LocationModel? activeLocation;

  bool isLoading = false;

  String searchQuery = '';

  List<LocationModel> get searchResults =>
      PopularLocations.search(searchQuery);

  bool get isUsingCurrentLocation => activeLocation == null;

  bool isActive(LocationModel? location) => activeLocation == location;

  bool isSaved(LocationModel location) => savedLocations.contains(location);

  Future<void> load() async {
    savedLocations = await _service.getSavedLocations();
    activeLocation = await _service.getActiveLocation();
    notifyListeners();
  }

  /// Every app open / login starts on "my current location".
  /// Saved locations are kept so the user can switch back in Settings.
  Future<void> resetToCurrentLocation() async {
    savedLocations = await _service.getSavedLocations();
    if (await _service.getActiveLocation() != null) {
      await _service.setActiveLocation(null);
    }
    activeLocation = null;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  /// Switches Discover to [location] (`null` = current location) and reloads
  /// the feed so the user sees people there.
  Future<void> switchTo(
      {required BuildContext context, required LocationModel? location}) async {
    if (isActive(location)) return;
    final discover = context.read<DiscoverProvider>();
    isLoading = true;
    notifyListeners();
    final ok = await _service.setActiveLocation(location);
    isLoading = false;
    if (ok) activeLocation = location;
    notifyListeners();
    if (!ok) {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
      return;
    }
    showCustomToast(
        toastMsg: StringConstants.locationSwitched.tr(args: [
      location?.name ?? StringConstants.myCurrentLocation.tr(),
    ]));
    discover.loadFeed();
  }

  /// Saves [location] (most recent first) and switches to it
  Future<void> addAndSwitch(
      {required BuildContext context, required LocationModel location}) async {
    if (!isSaved(location)) {
      savedLocations = [location, ...savedLocations]
          .take(LocationService.maxSavedLocations)
          .toList();
      await _service.saveLocations(savedLocations);
      notifyListeners();
    }
    if (context.mounted) await switchTo(context: context, location: location);
  }

  Future<void> remove(
      {required BuildContext context, required LocationModel location}) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: StringConstants.removeLocation.tr(),
      message: StringConstants.removeLocationConfirm.tr(args: [location.name]),
      confirmText: StringConstants.remove.tr(),
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;
    savedLocations = savedLocations.where((l) => l != location).toList();
    await _service.saveLocations(savedLocations);
    notifyListeners();
    // removing the active place sends Discover back to my current location
    if (isActive(location) && context.mounted) {
      await switchTo(context: context, location: null);
    }
  }

  Future<void> openLocations({required BuildContext context}) async {
    await NavigatorUtils.navigatorUtilsInstance
        .navigatorPushedName(context, MyRoutes.locationScreen);
    await load();
  }
}
