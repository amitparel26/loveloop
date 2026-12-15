import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/chat_message_model.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/service/match/match_service.dart';
import 'package:love_loop/utils/session_utils.dart';
import 'package:love_loop/utils/utils.dart';

class ChatProvider with ChangeNotifier {
  final _service = MatchApiService.matchServiceInstance;

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  MatchModel? match;
  List<ChatMessageModel> messages = [];
  bool isLoading = false;
  StreamSubscription<ChatMessageModel>? _sub;

  String get myId => SessionUtils.currentUserId;

  bool isMine(ChatMessageModel m) => m.senderId == myId;

  Future<void> open(MatchModel match) async {
    this.match = match;
    messages = [];
    isLoading = true;
    messageController.clear();
    notifyListeners();

    _sub?.cancel();
    _sub = _service.incomingMessages.listen((msg) {
      if (msg.matchId != this.match?.id) return;
      // my own messages are added from the send response
      if (isMine(msg) || messages.any((m) => m.id == msg.id)) return;
      messages.add(msg);
      notifyListeners();
      _scrollToBottom();
      _service.markRead(matchId: msg.matchId ?? '');
    });

    try {
      messages = await _service.getMessages(matchId: match.id ?? '');
      _service.markRead(matchId: match.id ?? '');
    } catch (_) {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
    }
    isLoading = false;
    notifyListeners();
    _scrollToBottom();
  }

  Future<void> send() async {
    final text = messageController.text.trim();
    if (text.isEmpty || match == null) return;
    messageController.clear();

    final pending = ChatMessageModel(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      matchId: match!.id,
      senderId: myId,
      text: text,
      sentAt: DateTime.now(),
      status: MessageStatus.sending,
    );
    messages.add(pending);
    notifyListeners();
    _scrollToBottom();

    final sent =
        await _service.sendMessage(matchId: match!.id ?? '', text: text);
    final index = messages.indexOf(pending);
    if (index != -1) {
      if (sent != null) {
        messages[index] = sent;
      } else {
        pending.status = MessageStatus.failed;
      }
    }
    notifyListeners();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void close() {
    _sub?.cancel();
    _sub = null;
    match = null;
  }
}
