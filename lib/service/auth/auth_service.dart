import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/my_models/auth_response_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/service/notifications/push_service.dart';
import 'package:love_loop/utils/custom_http_utils.dart';

/// Phone number + SMS code sign-in. Signing in and signing up are the same:
/// the first verified code for a number creates the account.
class AuthApiService {
  static final AuthApiService _authApiService = AuthApiService();

  static AuthApiService get authServiceInstance => _authApiService;

  /// Code that works in the offline demo
  static const String mockOtp = '123456';

  /// Texts a 6-digit code to [phone] (E.164, e.g. +919876543210).
  /// Throws [ApiException] with the server's message on failure.
  Future<void> sendOtp({required String phone}) async {
    if (FlavorsConfig.isMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      return;
    }
    final response = await CustomHttpUtils.customHttpUtilsInstance.post(
        apiUrl: sendOtpApiUrl,
        withoutBearer: true,
        requestModel: {'phone': phone});
    CustomHttpUtils.returnResponse(response);
  }

  /// Checks the code and returns the signed-in user, or throws
  /// [BadRequestException] when the code is wrong or expired.
  Future<AuthModel> verifyOtp(
      {required String phone, required String code}) async {
    if (FlavorsConfig.isMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (code != mockOtp) {
        throw BadRequestException('The code is wrong or has expired');
      }
      return AuthModel(
          id: MockBackend.meId, phone: phone, accessToken: 'mock_access_token');
    }
    final response = await CustomHttpUtils.customHttpUtilsInstance.post(
        apiUrl: verifyOtpApiUrl,
        withoutBearer: true,
        requestModel: {'phone': phone, 'code': code});
    final result = CustomHttpUtils.returnResponse(response);
    return AuthModel.fromJson(result['data']);
  }

  Future<void> logout() async {
    if (FlavorsConfig.isMock) return;
    try {
      final deviceToken = PushService.pushServiceInstance.currentToken;
      await PushService.pushServiceInstance.onLogout();
      await CustomHttpUtils.customHttpUtilsInstance.post(
          apiUrl: logoutApiUrl,
          requestModel: {if (deviceToken != null) 'device_token': deviceToken});
    } catch (e) {
      log(e.toString());
    }
  }
}
