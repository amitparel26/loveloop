import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/like_model.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/service/likes/likes_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/dashboard/tabs/likes/widgets/unlock_like_sheet.dart';
import 'package:love_loop/view_models/discover_provider.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

/// "Likes You" tab — this is where the 3 plans behave differently:
///  * Free           -> all likes blurred, tapping opens the plan chooser
///  * Premium        -> everything visible, Match is free
///  * Pay per Match  -> blurred, each like can be unlocked for ₹50, which
///                      reveals the profile and creates the match at once
class LikesProvider with ChangeNotifier {
  final _service = LikesApiService.likesServiceInstance;

  List<LikeModel> likes = [];
  bool isLoading = false;
  bool hasError = false;

  /// like id currently being unlocked (shows a loader on that tile)
  String? unlockingLikeId;

  Future<void> loadLikes({required SubscriptionPlanType plan}) async {
    isLoading = likes.isEmpty;
    hasError = false;
    notifyListeners();
    try {
      likes = await _service.getLikesYou(plan: plan);
    } catch (_) {
      hasError = true;
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> onLikeTap(
      {required BuildContext context, required LikeModel like}) async {
    final subscriptionProvider = context.read<SubscriptionProvider>();
    final plan = subscriptionProvider.plan;

    if (like.isUnlocked) {
      _openLikeProfile(context: context, like: like);
      return;
    }

    if (plan.canUnlockLikeIndividually) {
      final confirmed = await showUnlockLikeSheet(context: context, like: like);
      if (confirmed == true && context.mounted) {
        await unlockLike(context: context, like: like);
      }
      return;
    }

    // Free plan
    subscriptionProvider.showPaywallSheet(
      context: context,
      title: StringConstants.likesLockedFreeTitle.tr(),
      message: StringConstants.likesLockedFreeBody
          .tr(args: [formatPrice(SubscriptionRules.payPerMatchPrice)]),
    );
  }

  /// Pay ₹50 -> unlock -> match
  Future<void> unlockLike(
      {required BuildContext context, required LikeModel like}) async {
    final subscriptionProvider = context.read<SubscriptionProvider>();
    final matchesProvider = context.read<MatchesProvider>();

    final payment = await subscriptionProvider.pay(
        context: context,
        purpose: PaymentPurpose.unlockLike,
        referenceId: like.id);
    if (payment == null || !payment.isSuccess) return;

    unlockingLikeId = like.id;
    notifyListeners();

    final match = await _service.unlockLike(
        likeId: like.id ?? '', transactionId: payment.transactionId ?? '');

    unlockingLikeId = null;
    if (match == null) {
      notifyListeners();
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
      return;
    }
    likes.removeWhere((l) => l.id == like.id);
    notifyListeners();
    await matchesProvider.loadMatches();
    if (context.mounted) _openMatch(context, match);
  }

  /// Premium: free like-back
  Future<void> likeBack(
      {required BuildContext context, required LikeModel like}) async {
    final matchesProvider = context.read<MatchesProvider>();
    final match = await _service.likeBack(likeId: like.id ?? '');
    if (match == null) {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
      return;
    }
    likes.removeWhere((l) => l.id == like.id);
    notifyListeners();
    await matchesProvider.loadMatches();
    if (context.mounted) _openMatch(context, match);
  }

  Future<void> pass({required LikeModel like}) async {
    likes.removeWhere((l) => l.id == like.id);
    notifyListeners();
    await _service.passLike(likeId: like.id ?? '');
  }

  Future<void> _openLikeProfile(
      {required BuildContext context, required LikeModel like}) async {
    if (like.fromUser == null) return;
    final result = await NavigatorUtils.navigatorUtilsInstance
        .navigatorPushedName(context, MyRoutes.profileDetailsScreen,
            dataToBeSend:
                ProfileDetailsArgs(profile: like.fromUser!, likeId: like.id));
    if (!context.mounted) return;
    if (result == SwipeAction.like || result == SwipeAction.superLike) {
      await likeBack(context: context, like: like);
    } else if (result == SwipeAction.nope) {
      await pass(like: like);
    }
  }

  void _openMatch(BuildContext context, MatchModel match) {
    NavigatorUtils.navigatorUtilsInstance.navigatorPushedName(
        context, MyRoutes.itsAMatchScreen,
        dataToBeSend: match);
  }
}
