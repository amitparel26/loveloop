import 'dart:async';
import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/my_models/chat_message_model.dart';
import 'package:love_loop/utils/session_utils.dart';
import 'package:supabase/supabase.dart';

/// Live chat over Supabase Realtime.
///
/// Subscribes to new rows in `messages` with the user's own access token.
/// Row level security on the server only lets through messages from the
/// user's own active matches, so one subscription covers every chat.
/// Messages are still *sent* through the API (`POST /matches/:id/messages`).
class RealtimeChatService {
  static final RealtimeChatService _realtimeChatService =
      RealtimeChatService();

  static RealtimeChatService get realtimeChatServiceInstance =>
      _realtimeChatService;

  SupabaseClient? _client;
  RealtimeChannel? _channel;
  StreamSubscription<String?>? _tokenSub;
  final _messages = StreamController<ChatMessageModel>.broadcast();

  Stream<ChatMessageModel> get messages => _messages.stream;

  SupabaseClient get _supabase => _client ??= SupabaseClient(
        FlavorsConfig.instance.supabaseUrl,
        FlavorsConfig.instance.supabaseAnonKey,
        // the API owns auth; Supabase only needs the token for Realtime
        accessToken: () async => SessionUtils.accessToken,
      );

  /// Start after login. Safe to call again.
  Future<void> start() async {
    if (!FlavorsConfig.hasRealtime || SessionUtils.accessToken == null) return;
    if (_channel != null) return;
    try {
      await _supabase.realtime.setAuth(SessionUtils.accessToken);
      _tokenSub ??= SessionUtils.tokenChanges.listen((token) {
        if (token == null) {
          stop();
        } else {
          _supabase.realtime.setAuth(token);
        }
      });
      _channel = _supabase
          .channel('my-messages')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'messages',
            callback: (payload) {
              final row = payload.newRecord;
              _messages.add(ChatMessageModel.fromJson({
                ...row,
                'sent_at': row['created_at'],
                'status': row['read_at'] != null ? 'read' : 'sent',
              }));
            },
          )
          .subscribe((status, error) {
        if (error != null) log('realtime $status: $error');
      });
    } catch (e) {
      log('realtime start failed: $e');
    }
  }

  Future<void> stop() async {
    final channel = _channel;
    _channel = null;
    if (channel != null) await _supabase.removeChannel(channel);
    await _tokenSub?.cancel();
    _tokenSub = null;
  }
}
