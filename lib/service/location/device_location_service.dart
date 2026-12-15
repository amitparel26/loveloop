import 'dart:developer';

import 'package:geolocator/geolocator.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';

/// Sends the phone's GPS position to the API ("my current location" in
/// Discover). Asks for permission once; if the user says no, Discover falls
/// back to the passport location or shows people without a distance filter.
class DeviceLocationService {
  static final DeviceLocationService _deviceLocationService =
      DeviceLocationService();

  static DeviceLocationService get deviceLocationServiceInstance =>
      _deviceLocationService;

  DateTime? _lastSent;

  Future<void> reportCurrentLocation({bool force = false}) async {
    if (FlavorsConfig.isMock) return;
    if (!force &&
        _lastSent != null &&
        DateTime.now().difference(_lastSent!) < const Duration(minutes: 10)) {
      return;
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 15)),
      );
      final response = await CustomHttpUtils.customHttpUtilsInstance.put(
          apiUrl: myLocationApiUrl,
          requestJson: {
            'latitude': position.latitude,
            'longitude': position.longitude,
          });
      CustomHttpUtils.returnResponse(response);
      _lastSent = DateTime.now();
    } catch (e) {
      log('reportCurrentLocation: $e');
    }
  }
}
