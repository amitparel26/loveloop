import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/my_models/discovery_settings_model.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';
import 'package:love_loop/utils/shared_prefs_utils.dart';

class ProfileApiService {
  static final ProfileApiService _profileApiService = ProfileApiService();

  static ProfileApiService get profileServiceInstance => _profileApiService;

  final _prefs = SharedPrefUtils.sharedPrefUtilsInstance;

  Future<UserProfileModel?> getMyProfile() async {
    if (FlavorsConfig.isMock) {
      final data = await _prefs.getObject(SharedPrefEnum.userProfile.value);
      return data is Map<String, dynamic>
          ? UserProfileModel.fromJson(data)
          : null;
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .get(apiUrl: myProfileApiUrl);
      final result = CustomHttpUtils.returnResponse(response);
      final profile = UserProfileModel.fromJson(result['data']);
      await _prefs.saveObject(profile, SharedPrefEnum.userProfile.value);
      return profile;
    } catch (e) {
      log(e.toString());
      // offline: show the last copy
      final data = await _prefs.getObject(SharedPrefEnum.userProfile.value);
      return data is Map<String, dynamic>
          ? UserProfileModel.fromJson(data)
          : null;
    }
  }

  /// Saves the profile and returns the server's copy (photos come back as
  /// signed URLs), or null on failure.
  ///
  /// Photos that are not on the server yet (picked from the gallery, or the
  /// "sample photo" demo URLs) are uploaded first.
  Future<UserProfileModel?> saveMyProfile(UserProfileModel profile) async {
    if (FlavorsConfig.isMock) {
      profile.id ??= MockBackend.meId;
      await _prefs.saveObject(profile, SharedPrefEnum.userProfile.value);
      return profile;
    }
    try {
      final photos = <String>[];
      for (final photo in profile.photos) {
        photos.add(_isServerPhoto(photo) ? photo : await uploadPhoto(photo));
      }
      final json = profile.toJson()..['photos'] = photos;
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .put(apiUrl: myProfileApiUrl, requestJson: json);
      final result = CustomHttpUtils.returnResponse(response);
      final saved = UserProfileModel.fromJson(result['data']);
      await _prefs.saveObject(saved, SharedPrefEnum.userProfile.value);
      return saved;
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  /// Uploads the photos in [photos] that are not on the server yet and puts
  /// their server URLs in their place.
  Future<void> uploadPending(List<String> photos) async {
    if (FlavorsConfig.isMock) return;
    for (var i = 0; i < photos.length; i++) {
      if (!_isServerPhoto(photos[i])) photos[i] = await uploadPhoto(photos[i]);
    }
  }

  /// Sends a live selfie to be matched with the photos already on the
  /// server; returns the URL of the new verified photo. Throws
  /// [ApiException] with the server's reason when it does not match.
  Future<String> verifyPhoto(String selfiePath) async {
    if (FlavorsConfig.isMock) {
      await Future.delayed(const Duration(milliseconds: 800));
      return selfiePath;
    }
    final response = await CustomHttpUtils.customHttpUtilsInstance.uploadFile(
      apiUrl: verifyPhotoApiUrl,
      field: 'photo',
      bytes: await File(selfiePath).readAsBytes(),
      filename: 'selfie.jpg',
      mimeType: 'image/jpeg',
    );
    final result = CustomHttpUtils.returnResponse(response);
    return result['data']['url'] as String;
  }

  bool _isServerPhoto(String photo) => photo.contains('/storage/v1/object/');

  /// Uploads a local file path or a web URL and returns the signed URL.
  Future<String> uploadPhoto(String pathOrUrl) async {
    final List<int> bytes;
    if (pathOrUrl.startsWith('http')) {
      final download = await http.get(Uri.parse(pathOrUrl));
      if (download.statusCode != 200) {
        throw FetchDataException('Could not download $pathOrUrl');
      }
      bytes = download.bodyBytes;
    } else {
      bytes = await File(pathOrUrl).readAsBytes();
    }
    final mime = _mimeFor(pathOrUrl);
    final response = await CustomHttpUtils.customHttpUtilsInstance.uploadFile(
      apiUrl: uploadPhotoApiUrl,
      field: 'photo',
      bytes: bytes,
      filename: 'photo.${mime.split('/').last}',
      mimeType: mime,
    );
    final result = CustomHttpUtils.returnResponse(response);
    return result['data']['url'] as String;
  }

  String _mimeFor(String path) {
    final p = path.toLowerCase().split('?').first;
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.webp')) return 'image/webp';
    if (p.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  Future<DiscoverySettingsModel> getDiscoverySettings() async {
    final data =
        await _prefs.getObject(SharedPrefEnum.discoverySettings.value);
    if (data is Map<String, dynamic>) {
      return DiscoverySettingsModel.fromJson(data);
    }
    return DiscoverySettingsModel();
  }

  /// After login: take distance / age / show me from the server. The local
  /// active location is kept, because every app open starts on "my current
  /// location".
  Future<void> syncDiscoverySettings() async {
    if (FlavorsConfig.isMock) return;
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .get(apiUrl: discoverySettingsApiUrl);
      final server = DiscoverySettingsModel.fromJson(
          CustomHttpUtils.returnResponse(response)['data']);
      server.location = (await getDiscoverySettings()).location;
      await _prefs.saveObject(server, SharedPrefEnum.discoverySettings.value);
    } catch (e) {
      log(e.toString());
    }
  }

  Future<bool> saveDiscoverySettings(DiscoverySettingsModel settings) async {
    await _prefs.saveObject(settings, SharedPrefEnum.discoverySettings.value);
    if (FlavorsConfig.isMock) return true;
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance.put(
          apiUrl: discoverySettingsApiUrl, requestJson: settings.toJson());
      CustomHttpUtils.returnResponse(response);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }

  Future<bool> deleteAccount() async {
    if (FlavorsConfig.isMock) return true;
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .delete(apiUrl: deleteAccountApiUrl);
      CustomHttpUtils.returnResponse(response);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }
}
