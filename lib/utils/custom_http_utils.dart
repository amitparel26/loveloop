import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/my_models/auth_response_model.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/network_utils.dart';
import 'package:love_loop/utils/session_utils.dart';
import 'package:love_loop/utils/shared_prefs_utils.dart';
import 'package:love_loop/utils/utils.dart';

/// Same API wrapper as globall_app: one singleton for every http verb, with
/// the auth header added automatically.
///
/// When the API answers 401 the access token has expired: the saved refresh
/// token is swapped for a new session once and the request is retried. If
/// that fails too, the user is sent back to the welcome screen.
class CustomHttpUtils {
  static final CustomHttpUtils _customHttpUtils = CustomHttpUtils();

  static CustomHttpUtils get customHttpUtilsInstance => _customHttpUtils;

  // 60 s: a free Render server can take ~50 s to wake from sleep
  static const Duration _timeout = Duration(seconds: 60);
  static const Duration _uploadTimeout = Duration(seconds: 90);

  /// one refresh at a time, shared by every request that got a 401
  Future<bool>? _refreshing;

  Future<dynamic> post(
      {required String apiUrl,
      dynamic requestModel,
      bool withoutBearer = false}) async {
    final String? encodedBody =
        (requestModel == null || (requestModel is Map && requestModel.isEmpty))
            ? null
            : jsonEncode(
                requestModel is Map ? requestModel : requestModel.toJson());
    log("url-- $apiUrl  Method:-- Post");
    debugPrint("request-- $encodedBody");
    return _send(
        (headers) =>
            http.post(Uri.parse(apiUrl), headers: headers, body: encodedBody),
        withoutBearer: withoutBearer);
  }

  Future<dynamic> put(
      {required String apiUrl, Map<String, dynamic>? requestJson}) async {
    log("url-- $apiUrl  Method:-- Put");
    return _send((headers) => http.put(Uri.parse(apiUrl),
        headers: headers,
        body: requestJson != null ? jsonEncode(requestJson) : null));
  }

  Future<dynamic> patch(
      {required String apiUrl, Map<String, dynamic>? requestJson}) async {
    log("url-- $apiUrl  Method:-- Patch");
    return _send((headers) => http.patch(Uri.parse(apiUrl),
        headers: headers,
        body: requestJson != null ? jsonEncode(requestJson) : null));
  }

  Future<dynamic> get(
      {required String apiUrl,
      bool withoutBearer = false,
      Map<String, dynamic>? queryParameters}) async {
    Uri url = Uri.parse(apiUrl);
    if (queryParameters?.isNotEmpty == true) {
      url = url.replace(queryParameters: {
        ...url.queryParameters,
        ...queryParameters!.map((k, v) => MapEntry(k, v.toString())),
      });
    }
    log("url-- $url  Method:-- Get");
    return _send((headers) => http.get(url, headers: headers),
        withoutBearer: withoutBearer);
  }

  Future<dynamic> delete({required String apiUrl}) async {
    log("url-- $apiUrl  Method:-- Delete");
    return _send((headers) => http.delete(Uri.parse(apiUrl), headers: headers));
  }

  /// multipart/form-data upload of one file
  Future<dynamic> uploadFile({
    required String apiUrl,
    required String field,
    required List<int> bytes,
    required String filename,
    required String mimeType,
  }) async {
    log("url-- $apiUrl  Method:-- Multipart");
    return _send((headers) async {
      final request = http.MultipartRequest('POST', Uri.parse(apiUrl))
        ..headers.addAll(headers..remove('Content-Type'))
        ..files.add(http.MultipartFile.fromBytes(field, bytes,
            filename: filename, contentType: MediaType.parse(mimeType)));
      return http.Response.fromStream(await request.send());
    }, timeout: _uploadTimeout);
  }

  // ------------------------------------------------------------ internals --

  Future<dynamic> _send(
      Future<http.Response> Function(Map<String, String> headers) request,
      {bool withoutBearer = false,
      Duration timeout = _timeout}) async {
    if (!await _hasNetwork()) return false;
    try {
      var response = await request(await _headers(withoutBearer: withoutBearer))
          .timeout(timeout);
      if (response.statusCode == 401 && !withoutBearer) {
        if (await _refreshSession()) {
          response = await request(await _headers()).timeout(timeout);
        } else {
          await _onSessionExpired();
        }
      }
      return response;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }

  Future<bool> _refreshSession() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final auth = await getAuthModelFromSharedPref();
    if ((auth.refreshToken ?? '').isEmpty) return false;
    try {
      final response = await http
          .post(Uri.parse(refreshTokenApiUrl),
              headers: await _headers(withoutBearer: true),
              body: jsonEncode({'refresh_token': auth.refreshToken}))
          .timeout(_timeout);
      if (response.statusCode != 200) return false;
      final data = jsonDecode(response.body)['data'] as Map<String, dynamic>;
      final refreshed = AuthModel.fromJson(data)
          .copyWith(isOnboarded: auth.isOnboarded ?? data['is_onboarded']);
      await saveAuthModelToSharedPref(refreshed);
      SessionUtils.update(refreshed);
      return true;
    } catch (e) {
      log('refresh failed: $e');
      return false;
    }
  }

  Future<void> _onSessionExpired() async {
    final auth = await getAuthModelFromSharedPref();
    if (!auth.isLoggedIn) return;
    await SharedPrefUtils.sharedPrefUtilsInstance
        .removeValue(SharedPrefEnum.authModel.value);
    SessionUtils.update(null);
    final context = NavigatorUtils.navigatorKey.currentContext;
    if (context != null && context.mounted) {
      NavigatorUtils.navigatorUtilsInstance
          .navigatorClearStack(context, MyRoutes.welcomeScreen);
    }
  }

  Future<bool> _hasNetwork() async {
    if (await NetworkUtils.networkUtilsInstance.isNetworkConnected()) {
      return true;
    }
    showCustomToast(toastMsg: "No internet connection!", isError: true);
    return false;
  }

  Future<Map<String, String>> _headers({bool withoutBearer = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'X-App-Key': dotenv.isInitialized ? (dotenv.env['APP_KEY'] ?? '') : '',
      'X-App-Platform': kIsWeb
          ? 'web'
          : Platform.isIOS
              ? 'ios'
              : 'android',
    };
    if (!withoutBearer) {
      final authModel = await getAuthModelFromSharedPref();
      if (authModel.accessToken?.isNotEmpty == true) {
        headers['Authorization'] = 'Bearer ${authModel.accessToken}';
      }
    }
    return headers;
  }

  static dynamic returnResponse(dynamic response) {
    if (response is! http.Response) {
      throw FetchDataException("No response");
    }
    switch (response.statusCode) {
      case 200:
      case 201:
        return jsonDecode(response.body);
      case 400:
      case 409:
      case 422:
      case 429: // e.g. too many SMS codes requested
        throw BadRequestException(_message(response));
      case 401:
      case 403:
        throw UnAuthorisedException(_message(response));
      case 402:
        throw PaymentRequiredException(_message(response));
      case 404:
        throw NotFoundException(_message(response));
      default:
        throw FetchDataException("Server error : ${response.statusCode}");
    }
  }

  /// The API sends `{ success: false, message }`; fall back to the raw body.
  static String _message(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['message'] is String) return body['message'];
    } catch (_) {}
    return response.body;
  }
}

///[ApiException] class for defining exceptions need to be thrown as per status code.
class ApiException implements Exception {
  final String? message;
  final String? prefix;

  ApiException([this.message, this.prefix]);

  @override
  String toString() => "$prefix$message";
}

class FetchDataException extends ApiException {
  FetchDataException([String? message])
      : super(message, "Error During Communication: ");
}

class BadRequestException extends ApiException {
  BadRequestException([String? message]) : super(message, "Invalid Request: ");
}

class UnAuthorisedException extends ApiException {
  UnAuthorisedException([String? message]) : super(message, "Unauthorised: ");
}

class NotFoundException extends ApiException {
  NotFoundException([String? message]) : super(message, "Not found: ");
}

/// thrown by the server when a plan limit is used up or a payment is missing
class PaymentRequiredException extends ApiException {
  PaymentRequiredException([String? message])
      : super(message, "Payment required: ");
}
