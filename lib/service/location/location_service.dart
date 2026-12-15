import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/my_models/discovery_settings_model.dart';
import 'package:love_loop/my_models/location_model.dart';
import 'package:love_loop/service/profile/profile_service.dart';
import 'package:love_loop/utils/shared_prefs_utils.dart';

/// Saved locations live on the device. The active location is part of
/// [DiscoverySettingsModel], so it is sent to the server with the other
/// discovery settings and with every feed request.
class LocationService {
  static final LocationService _locationService = LocationService();

  static LocationService get locationServiceInstance => _locationService;

  final _prefs = SharedPrefUtils.sharedPrefUtilsInstance;
  final _profileService = ProfileApiService.profileServiceInstance;

  static const int maxSavedLocations = 10;

  Future<List<LocationModel>> getSavedLocations() async {
    final data = await _prefs.getObject(SharedPrefEnum.savedLocations.value);
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(LocationModel.fromJson)
        .toList();
  }

  Future<bool> saveLocations(List<LocationModel> locations) => _prefs.saveObject(
      locations.map((l) => l.toJson()).toList(),
      SharedPrefEnum.savedLocations.value,
      addAsToJson: false);

  Future<LocationModel?> getActiveLocation() async =>
      (await _profileService.getDiscoverySettings()).location;

  /// `null` switches back to my current location
  Future<bool> setActiveLocation(LocationModel? location) async {
    final settings = await _profileService.getDiscoverySettings();
    settings.location = location;
    return _profileService.saveDiscoverySettings(settings);
  }
}
