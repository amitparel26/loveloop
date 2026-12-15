import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/payment_result_model.dart';
import 'package:love_loop/my_models/subscription_model.dart';
import 'package:love_loop/service/discover/discover_service.dart';
import 'package:love_loop/service/subscription/subscription_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/payment/payment_checkout_sheet.dart';
import 'package:love_loop/view/subscription/widgets/paywall_sheet.dart';

/// Single source of truth for the 3 plans and the daily limits.
/// Every screen asks this provider "can I do X?" before doing it.
class SubscriptionProvider with ChangeNotifier {
  final _service = SubscriptionApiService.subscriptionServiceInstance;

  UserSubscriptionModel subscription = UserSubscriptionModel();
  DailyUsageModel usage = DailyUsageModel(dayKey: todayKey());
  bool isLoading = false;

  SubscriptionPlanType get plan => subscription.effectivePlan;

  bool get isPremium => plan == SubscriptionPlanType.premiumMonthly;

  bool get isPayPerMatch => plan == SubscriptionPlanType.payPerMatch;

  // ----------------------------------------------------------- loading --

  Future<void> load() async {
    subscription = await _service.getSubscription();
    usage = await _service.getDailyUsage();
    notifyListeners();
  }

  // ------------------------------------------------------------ limits --

  /// null = unlimited
  int? get likesLeft {
    final limit = plan.dailyLikeLimit;
    if (limit == null) return null;
    return (limit - usage.likesUsed).clamp(0, limit).toInt();
  }

  int get superLikesLeft =>
      (plan.dailySuperLikes - usage.superLikesUsed).clamp(0, 99).toInt();

  int get boostsLeft =>
      (plan.monthlyBoosts - usage.boostsUsedThisMonth).clamp(0, 99).toInt();

  bool get canLike => likesLeft == null || likesLeft! > 0;

  bool get canSuperLike => superLikesLeft > 0;

  bool get canRewind => plan.canRewind;

  bool get isBoostActive => usage.isBoostActive;

  /// returns false (and shows the paywall) if the action is not allowed
  bool checkSwipeAllowed(
      {required BuildContext context, required SwipeAction action}) {
    if (action == SwipeAction.like && !canLike) {
      showPaywallSheet(
        context: context,
        title: StringConstants.outOfLikesTitle.tr(),
        message: StringConstants.outOfLikesBody.tr(),
      );
      return false;
    }
    if (action == SwipeAction.superLike && !canSuperLike) {
      showPaywallSheet(
        context: context,
        title: StringConstants.outOfSuperLikesTitle.tr(),
        message: StringConstants.outOfSuperLikesBody.tr(),
      );
      return false;
    }
    return true;
  }

  Future<void> recordSwipe(SwipeAction action) async {
    if (action == SwipeAction.like) usage.likesUsed++;
    if (action == SwipeAction.superLike) usage.superLikesUsed++;
    await _service.saveDailyUsage(usage);
    notifyListeners();
  }

  /// gives a like back when a swipe is undone
  Future<void> undoSwipe(SwipeAction action) async {
    if (action == SwipeAction.like && usage.likesUsed > 0) usage.likesUsed--;
    if (action == SwipeAction.superLike && usage.superLikesUsed > 0) {
      usage.superLikesUsed--;
    }
    await _service.saveDailyUsage(usage);
    notifyListeners();
  }

  Future<void> activateBoost({required BuildContext context}) async {
    if (isBoostActive) {
      showCustomToast(toastMsg: StringConstants.boostActivated.tr());
      return;
    }
    if (!isPremium) {
      showPaywallSheet(
          context: context, title: StringConstants.boostPremiumOnly.tr());
      return;
    }
    if (boostsLeft <= 0) {
      showCustomToast(toastMsg: StringConstants.boostUsed.tr(), isError: true);
      return;
    }
    final ok = await DiscoverApiService.discoverServiceInstance.activateBoost();
    if (!ok) return;
    usage.boostsUsedThisMonth++;
    usage.boostActiveUntil =
        DateTime.now().add(SubscriptionRules.boostDuration);
    await _service.saveDailyUsage(usage);
    notifyListeners();
    showCustomToast(toastMsg: StringConstants.boostActivated.tr());
  }

  // ------------------------------------------------------ plan changes --

  /// Premium is paid upfront; Free and Pay-per-match are free to switch to.
  Future<bool> choosePlan(
      {required BuildContext context,
      required SubscriptionPlanType newPlan}) async {
    if (newPlan == plan) return true;

    String? transactionId;
    if (newPlan == SubscriptionPlanType.premiumMonthly) {
      final result = await pay(
          context: context, purpose: PaymentPurpose.premiumMonthly);
      if (result == null || !result.isSuccess) return false;
      transactionId = result.transactionId;
    }

    isLoading = true;
    notifyListeners();
    final updated = await _service.changePlan(
        plan: newPlan, transactionId: transactionId);
    isLoading = false;

    if (updated == null) {
      notifyListeners();
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
      return false;
    }
    subscription = updated;
    notifyListeners();
    showCustomToast(
        toastMsg: StringConstants.planActivated
            .tr(args: [newPlan.titleKey.tr()]));
    return true;
  }

  /// Opens the checkout sheet. Returns null if the user closed it.
  Future<PaymentResultModel?> pay(
      {required BuildContext context,
      required PaymentPurpose purpose,
      String? referenceId}) {
    return showPaymentCheckoutSheet(
        context: context, purpose: purpose, referenceId: referenceId);
  }

  void openPlans({required BuildContext context}) {
    NavigatorUtils.navigatorUtilsInstance
        .navigatorPushedName(context, MyRoutes.subscriptionScreen);
  }

  /// Bottom sheet shown when a limit is hit or a Premium feature is tapped
  void showPaywallSheet(
      {required BuildContext context, required String title, String? message}) {
    showPaywallBottomSheet(
      context: context,
      title: title,
      message: message,
      onSeePlans: () => openPlans(context: context),
    );
  }
}
