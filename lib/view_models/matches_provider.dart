import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/common/widgets/dialog/confirmation_dialog.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/service/match/match_service.dart';
import 'package:love_loop/service/notifications/push_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';

class MatchesProvider with ChangeNotifier {
  MatchesProvider() {
    _incomingSub =
        _service.incomingMessages.listen((_) => loadMatches(silent: true));
    _pushSub = PushService.pushServiceInstance.foregroundMessages.listen((m) {
      if (m.data['type'] == PushType.match) loadMatches(silent: true);
    });
  }

  StreamSubscription? _pushSub;

  final _service = MatchApiService.matchServiceInstance;
  StreamSubscription? _incomingSub;

  List<MatchModel> matches = [];
  bool isLoading = false;
  bool hasError = false;

  /// matches with no messages yet (top carousel)
  List<MatchModel> get newMatches =>
      matches.where((m) => !m.hasConversation).toList();

  /// matches that already have a conversation
  List<MatchModel> get conversations =>
      matches.where((m) => m.hasConversation).toList();

  int get totalUnread => matches.fold(0, (sum, m) => sum + m.unreadCount);

  MatchModel? findMatch(String? id) {
    for (final m in matches) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<void> loadMatches({bool silent = false}) async {
    if (!silent) {
      isLoading = matches.isEmpty;
      hasError = false;
      notifyListeners();
    }
    try {
      matches = await _service.getMatches();
    } catch (_) {
      if (!silent) hasError = true;
    }
    isLoading = false;
    notifyListeners();
  }

  void openChat({required BuildContext context, required MatchModel match}) {
    NavigatorUtils.navigatorUtilsInstance.navigatorPushedName(
        context, MyRoutes.chatScreen,
        dataToBeSend: match);
  }

  Future<bool> unmatch(
      {required BuildContext context, required MatchModel match}) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: StringConstants.unmatch.tr(),
      message: StringConstants.unmatchConfirm
          .tr(args: [match.user?.firstName ?? '']),
      confirmText: StringConstants.unmatch.tr(),
      isDanger: true,
    );
    if (!confirmed) return false;
    final ok = await _service.unmatch(matchId: match.id ?? '');
    if (ok) {
      matches.removeWhere((m) => m.id == match.id);
      notifyListeners();
    } else {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
    }
    return ok;
  }

  Future<void> report({required String userId, required String reason}) async {
    final ok =
        await _service.reportUser(userId: userId, reason: reason);
    showCustomToast(
        toastMsg: ok
            ? StringConstants.reportSent.tr()
            : StringConstants.somethingWentWrong.tr(),
        isError: !ok);
  }

  void clear() {
    matches = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    _pushSub?.cancel();
    super.dispose();
  }
}
