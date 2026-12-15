import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/view_models/dashboard_provider.dart';
import 'package:provider/provider.dart';

/// Kinds of push the API sends (`data.type`)
class PushType {
  static const match = 'match';
  static const message = 'message';
  static const superLike = 'super_like';
}

/// Firebase Cloud Messaging. Optional: if Firebase isn't configured for the
/// app (no google-services.json / GoogleService-Info.plist) everything here
/// quietly does nothing and the rest of the app works as before.
class PushService {
  static final PushService _pushService = PushService();

  static PushService get pushServiceInstance => _pushService;

  /// Dashboard tab indexes (see view/dashboard/dashboard.dart)
  static const int _likesTab = 1;
  static const int _chatsTab = 2;

  bool _ready = false;
  String? _token;
  StreamSubscription<String>? _tokenRefreshSub;
  final _foreground = StreamController<RemoteMessage>.broadcast();

  /// Pushes received while the app is open (the API already updated the data)
  Stream<RemoteMessage> get foregroundMessages => _foreground.stream;

  /// The token registered with the API, sent on logout so it is removed
  String? get currentToken => _token;

  Future<void> initialize() async {
    if (_ready || FlavorsConfig.isMock) return;
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.setForegroundNotificationPresentationOptions(
          alert: true, badge: true, sound: true);
      FirebaseMessaging.onMessage.listen(_foreground.add);
      FirebaseMessaging.onMessageOpenedApp.listen(_openFromPush);
      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        // wait for the first screen before navigating
        Future.delayed(const Duration(seconds: 3), () => _openFromPush(initial));
      }
      _ready = true;
    } catch (e) {
      log('Push notifications off: $e');
    }
  }

  /// Asks for permission and registers this device with the API.
  /// Call after login (safe to call again).
  Future<void> registerDevice() async {
    if (!_ready) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      if (Platform.isIOS && await messaging.getAPNSToken() == null) {
        // APNs not ready yet (simulator or first launch); try once more later
        await Future.delayed(const Duration(seconds: 2));
        if (await messaging.getAPNSToken() == null) return;
      }
      // Registration tokens (the default). The newer FID `register()` API is
      // opt-in and would need the backend to send by installation id.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) await _sendToken(token);
      // ignore: deprecated_member_use
      _tokenRefreshSub ??= messaging.onTokenRefresh.listen(_sendToken);
    } catch (e) {
      log('registerDevice: $e');
    }
  }

  Future<void> _sendToken(String token) async {
    _token = token;
    final response = await CustomHttpUtils.customHttpUtilsInstance.post(
        apiUrl: devicesApiUrl,
        requestModel: {
          'token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
        });
    try {
      CustomHttpUtils.returnResponse(response);
    } catch (e) {
      log('register token: $e');
    }
  }

  /// Stop listening for token changes (the API drops the token on logout).
  Future<void> onLogout() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    _token = null;
  }

  void _openFromPush(RemoteMessage message) {
    final context = NavigatorUtils.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final type = message.data['type'];
    final tab = type == PushType.superLike ? _likesTab : _chatsTab;
    context.read<DashboardProvider>().changeTab(tab);
    NavigatorUtils.navigatorUtilsInstance
        .navigatorClearStack(context, MyRoutes.dashboardScreen);
  }
}
