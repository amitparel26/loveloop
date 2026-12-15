import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/my_models/discovery_settings_model.dart';
import 'package:love_loop/my_models/payment_result_model.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';

class DiscoverApiService {
  static final DiscoverApiService _discoverApiService = DiscoverApiService();

  static DiscoverApiService get discoverServiceInstance => _discoverApiService;

  Future<List<UserProfileModel>> getFeed(
      {required DiscoverySettingsModel settings}) async {
    if (FlavorsConfig.isMock) {
      return MockBackend.instance.discoverFeed(settings);
    }
    final response = await CustomHttpUtils.customHttpUtilsInstance
        .get(
            apiUrl: discoverFeedApiUrl,
            queryParameters: settings.toQueryParameters());
    final result = CustomHttpUtils.returnResponse(response);
    return (result['data'] as List)
        .map((e) => UserProfileModel.fromJson(e))
        .toList();
  }

  Future<SwipeResultModel> swipe(
      {required String userId, required SwipeAction action}) async {
    if (FlavorsConfig.isMock) {
      return MockBackend.instance.swipe(userId: userId, action: action);
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance.post(
          apiUrl: swipeApiUrl,
          requestModel: {'user_id': userId, 'action': action.name});
      final result = CustomHttpUtils.returnResponse(response);
      return SwipeResultModel.fromJson(result['data']);
    } on PaymentRequiredException catch (e) {
      // server says the daily limit is used up
      return SwipeResultModel(
          status: SwipeResultStatus.limitReached, message: e.message);
    } catch (e) {
      log(e.toString());
      return SwipeResultModel(status: SwipeResultStatus.failed);
    }
  }

  /// Premium only — brings back the last swiped profile
  Future<UserProfileModel?> rewind() async {
    if (FlavorsConfig.isMock) return MockBackend.instance.rewind();
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .post(apiUrl: rewindApiUrl);
      final result = CustomHttpUtils.returnResponse(response);
      return result['data'] != null
          ? UserProfileModel.fromJson(result['data'])
          : null;
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  Future<bool> activateBoost() async {
    if (FlavorsConfig.isMock) {
      await Future.delayed(const Duration(milliseconds: 400));
      return true;
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .post(apiUrl: boostApiUrl);
      CustomHttpUtils.returnResponse(response);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }
}
