import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/my_models/chat_message_model.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/service/match/realtime_chat_service.dart';
import 'package:love_loop/utils/custom_http_utils.dart';

class MatchApiService {
  static final MatchApiService _matchApiService = MatchApiService();

  static MatchApiService get matchServiceInstance => _matchApiService;

  /// New chat messages in any of my matches: mock auto replies, or
  /// Supabase Realtime with the real API.
  Stream<ChatMessageModel> get incomingMessages => FlavorsConfig.isMock
      ? MockBackend.instance.incomingMessages
      : RealtimeChatService.realtimeChatServiceInstance.messages;

  /// Marks the other person's messages in this chat as read.
  Future<void> markRead({required String matchId}) async {
    if (FlavorsConfig.isMock) return;
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .post(apiUrl: '$messagesApiUrl/$matchId/messages/read');
      CustomHttpUtils.returnResponse(response);
    } catch (e) {
      log(e.toString());
    }
  }

  Future<List<MatchModel>> getMatches() async {
    if (FlavorsConfig.isMock) return MockBackend.instance.matches();
    final response = await CustomHttpUtils.customHttpUtilsInstance
        .get(apiUrl: matchesApiUrl);
    final result = CustomHttpUtils.returnResponse(response);
    return (result['data'] as List).map((e) => MatchModel.fromJson(e)).toList();
  }

  MatchModel? cachedMatch(String matchId) =>
      FlavorsConfig.isMock ? MockBackend.instance.matchById(matchId) : null;

  Future<bool> unmatch({required String matchId}) async {
    if (FlavorsConfig.isMock) {
      await MockBackend.instance.unmatch(matchId);
      return true;
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .delete(apiUrl: '$unmatchApiUrl/$matchId');
      CustomHttpUtils.returnResponse(response);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }

  Future<bool> reportUser(
      {required String userId, required String reason}) async {
    if (FlavorsConfig.isMock) {
      await Future.delayed(const Duration(milliseconds: 400));
      return true;
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance.post(
          apiUrl: reportUserApiUrl,
          requestModel: {'user_id': userId, 'reason': reason});
      CustomHttpUtils.returnResponse(response);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }

  Future<List<ChatMessageModel>> getMessages({required String matchId}) async {
    if (FlavorsConfig.isMock) return MockBackend.instance.messages(matchId);
    final response = await CustomHttpUtils.customHttpUtilsInstance
        .get(apiUrl: '$messagesApiUrl/$matchId/messages');
    final result = CustomHttpUtils.returnResponse(response);
    return (result['data'] as List)
        .map((e) => ChatMessageModel.fromJson(e))
        .toList();
  }

  Future<ChatMessageModel?> sendMessage(
      {required String matchId, required String text}) async {
    if (FlavorsConfig.isMock) {
      return MockBackend.instance.sendMessage(matchId: matchId, text: text);
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance.post(
          apiUrl: '$messagesApiUrl/$matchId/messages',
          requestModel: {'text': text});
      final result = CustomHttpUtils.returnResponse(response);
      return ChatMessageModel.fromJson(result['data']);
    } catch (e) {
      log(e.toString());
      return null;
    }
  }
}
