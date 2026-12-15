import 'package:flutter/material.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/my_models/auth_response_model.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/service/auth/auth_service.dart';
import 'package:love_loop/service/location/device_location_service.dart';
import 'package:love_loop/service/match/realtime_chat_service.dart';
import 'package:love_loop/service/notifications/push_service.dart';
import 'package:love_loop/service/profile/profile_service.dart';
import 'package:love_loop/utils/session_utils.dart';
import 'package:love_loop/utils/shared_prefs_utils.dart';
import 'package:love_loop/utils/utils.dart';

/// Holds the logged-in user + their own dating profile
class AuthProvider with ChangeNotifier {
  AuthModel? authModel;
  UserProfileModel? myProfile;

  bool get isLoggedIn => authModel?.isLoggedIn == true;

  Future<void> loadFromStorage() async {
    authModel = await getAuthModelFromSharedPref();
    SessionUtils.update(authModel);
    if (authModel?.isLoggedIn == true) {
      myProfile = await ProfileApiService.profileServiceInstance.getMyProfile();
      // the token may have been refreshed while loading the profile
      authModel = await getAuthModelFromSharedPref();
      _startSessionServices();
    }
    notifyListeners();
  }

  Future<void> updateAuthModel({required AuthModel authModel}) async {
    this.authModel = authModel;
    await saveAuthModelToSharedPref(authModel);
    SessionUtils.update(authModel);
    if (authModel.isLoggedIn) _startSessionServices();
    notifyListeners();
  }

  /// Live chat, push registration, GPS and server-side settings.
  /// Fire-and-forget; each one is safe to call again.
  void _startSessionServices() {
    if (FlavorsConfig.isMock) return;
    RealtimeChatService.realtimeChatServiceInstance.start();
    PushService.pushServiceInstance.registerDevice();
    DeviceLocationService.deviceLocationServiceInstance.reportCurrentLocation();
    ProfileApiService.profileServiceInstance.syncDiscoverySettings();
  }

  Future<bool> updateMyProfile(UserProfileModel profile) async {
    final saved =
        await ProfileApiService.profileServiceInstance.saveMyProfile(profile);
    if (saved != null) {
      myProfile = saved;
      notifyListeners();
    }
    return saved != null;
  }

  /// % of profile filled in — shown on the profile tab
  int get profileCompletion {
    final p = myProfile;
    if (p == null) return 0;
    int score = 0;
    if ((p.name ?? '').isNotEmpty) score += 15;
    if (p.dateOfBirth != null) score += 10;
    if (p.gender != null) score += 5;
    score += p.photos.length.clamp(0, 4).toInt() * 10;
    if ((p.bio ?? '').isNotEmpty) score += 10;
    if (p.interests.isNotEmpty) score += 10;
    if ((p.jobTitle ?? '').isNotEmpty) score += 5;
    if ((p.school ?? '').isNotEmpty) score += 5;
    return score.clamp(0, 100).toInt();
  }

  Future<void> clearSession() async {
    await AuthApiService.authServiceInstance.logout();
    await RealtimeChatService.realtimeChatServiceInstance.stop();
    await SharedPrefUtils.sharedPrefUtilsInstance.clearPref();
    SessionUtils.update(null);
    authModel = AuthModel();
    myProfile = null;
    notifyListeners();
  }
}
