import 'dart:async';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/my_models/auth_response_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';

/// The signed-in user's id and token, readable without a BuildContext
/// (chat bubbles, realtime, the http layer). [AuthProvider] keeps it in sync.
class SessionUtils {
  SessionUtils._();

  static String? _userId;
  static String? _accessToken;
  static final _tokenChanges = StreamController<String?>.broadcast();

  static String get currentUserId =>
      FlavorsConfig.isMock ? MockBackend.meId : (_userId ?? '');

  static String? get accessToken => _accessToken;

  /// Emits whenever the access token changes (login, refresh, logout).
  static Stream<String?> get tokenChanges => _tokenChanges.stream;

  static void update(AuthModel? auth) {
    _userId = auth?.id;
    if (_accessToken != auth?.accessToken) {
      _accessToken = auth?.accessToken;
      _tokenChanges.add(_accessToken);
    }
  }
}
