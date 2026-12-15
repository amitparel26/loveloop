import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/service/discover/discover_service.dart';
import 'package:love_loop/service/match/match_service.dart';
import 'package:love_loop/service/profile/profile_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class DiscoverProvider with ChangeNotifier {
  final _service = DiscoverApiService.discoverServiceInstance;

  List<UserProfileModel> profiles = [];
  bool isLoading = false;
  bool hasError = false;

  /// last swipes, used by Rewind (Premium)
  final List<MapEntry<UserProfileModel, SwipeAction>> _history = [];

  UserProfileModel? get topProfile =>
      profiles.isNotEmpty ? profiles.first : null;

  Future<void> loadFeed() async {
    isLoading = true;
    hasError = false;
    notifyListeners();
    try {
      final settings =
          await ProfileApiService.profileServiceInstance.getDiscoverySettings();
      profiles = await _service.getFeed(settings: settings);
    } catch (_) {
      hasError = true;
    }
    isLoading = false;
    notifyListeners();
  }

  /// Called before the card flies away. Returning false keeps the card.
  bool onWillSwipe(
      {required BuildContext context, required SwipeAction action}) {
    return context
        .read<SubscriptionProvider>()
        .checkSwipeAllowed(context: context, action: action);
  }

  /// Called after the card animation finished
  Future<void> onSwiped(
      {required BuildContext context,
      required UserProfileModel profile,
      required SwipeAction action}) async {
    profiles.removeWhere((p) => p.id == profile.id);
    _history.add(MapEntry(profile, action));
    if (_history.length > 10) _history.removeAt(0);
    notifyListeners();

    final subscriptionProvider = context.read<SubscriptionProvider>();
    final matchesProvider = context.read<MatchesProvider>();
    await subscriptionProvider.recordSwipe(action);

    final result =
        await _service.swipe(userId: profile.id ?? '', action: action);

    switch (result.status) {
      case SwipeResultStatus.matched:
        await matchesProvider.loadMatches();
        final match = MatchApiService.matchServiceInstance
                .cachedMatch(result.matchId ?? '') ??
            matchesProvider.findMatch(result.matchId);
        if (match != null && context.mounted) {
          NavigatorUtils.navigatorUtilsInstance.navigatorPushedName(
              context, MyRoutes.itsAMatchScreen,
              dataToBeSend: match);
        }
        break;
      case SwipeResultStatus.limitReached:
        // server disagreed with local counter: put the card back
        profiles.insert(0, profile);
        await subscriptionProvider.undoSwipe(action);
        notifyListeners();
        if (context.mounted) {
          subscriptionProvider.checkSwipeAllowed(
              context: context, action: action);
        }
        break;
      case SwipeResultStatus.failed:
        profiles.insert(0, profile);
        await subscriptionProvider.undoSwipe(action);
        notifyListeners();
        showCustomToast(
            toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
        break;
      case SwipeResultStatus.saved:
        break;
    }
  }

  Future<void> rewind({required BuildContext context}) async {
    final subscriptionProvider = context.read<SubscriptionProvider>();
    if (!subscriptionProvider.canRewind) {
      subscriptionProvider.showPaywallSheet(
          context: context, title: StringConstants.rewindPremiumOnly.tr());
      return;
    }
    if (_history.isEmpty) {
      showCustomToast(toastMsg: StringConstants.nothingToRewind.tr());
      return;
    }
    final restored = await _service.rewind();
    if (restored == null) {
      _history.clear();
      showCustomToast(toastMsg: StringConstants.nothingToRewind.tr());
      return;
    }
    final last = _history.removeLast();
    await subscriptionProvider.undoSwipe(last.value);
    profiles.insert(0, last.key);
    notifyListeners();
  }

  /// Opens the full profile. If the user taps nope/like/super like there,
  /// the chosen action is returned so the card stack can animate it.
  Future<SwipeAction?> openProfile(
      {required BuildContext context,
      required UserProfileModel profile}) async {
    final result = await NavigatorUtils.navigatorUtilsInstance
        .navigatorPushedName(context, MyRoutes.profileDetailsScreen,
            dataToBeSend:
                ProfileDetailsArgs(profile: profile, fromDiscover: true));
    return result is SwipeAction ? result : null;
  }

  Future<void> openFilters({required BuildContext context}) async {
    final changed = await NavigatorUtils.navigatorUtilsInstance
        .navigatorPushedName(context, MyRoutes.discoverySettingsScreen);
    if (changed == true) loadFeed();
  }
}

/// Arguments for the profile details screen
class ProfileDetailsArgs {
  final UserProfileModel profile;

  /// show nope / super like / like buttons at the bottom
  final bool fromDiscover;

  /// opened from Likes You — shows Match / Pass buttons
  final String? likeId;

  ProfileDetailsArgs(
      {required this.profile, this.fromDiscover = false, this.likeId});
}
