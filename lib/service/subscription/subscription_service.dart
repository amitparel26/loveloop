import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/subscription_model.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';
import 'package:love_loop/utils/shared_prefs_utils.dart';
import 'package:love_loop/utils/utils.dart';

class SubscriptionApiService {
  static final SubscriptionApiService _subscriptionApiService =
      SubscriptionApiService();

  static SubscriptionApiService get subscriptionServiceInstance =>
      _subscriptionApiService;

  final _prefs = SharedPrefUtils.sharedPrefUtilsInstance;

  Future<UserSubscriptionModel> getSubscription() async {
    if (!FlavorsConfig.isMock) {
      try {
        final response = await CustomHttpUtils.customHttpUtilsInstance
            .get(apiUrl: subscriptionApiUrl);
        final result = CustomHttpUtils.returnResponse(response);
        final sub = UserSubscriptionModel.fromJson(result['data']);
        await _prefs.saveObject(sub, SharedPrefEnum.activePlan.value);
        return sub;
      } catch (e) {
        log(e.toString());
      }
    }
    final data = await _prefs.getObject(SharedPrefEnum.activePlan.value);
    return data is Map<String, dynamic>
        ? UserSubscriptionModel.fromJson(data)
        : UserSubscriptionModel();
  }

  /// [transactionId] is required for premium (paid upfront).
  /// Pay-per-match and free have no upfront fee.
  Future<UserSubscriptionModel?> changePlan(
      {required SubscriptionPlanType plan, String? transactionId}) async {
    final now = DateTime.now();
    final sub = UserSubscriptionModel(
      plan: plan,
      startedAt: now,
      expiresAt: plan == SubscriptionPlanType.premiumMonthly
          ? now.add(const Duration(days: SubscriptionRules.premiumValidityDays))
          : null,
      autoRenew: plan == SubscriptionPlanType.premiumMonthly,
    );

    if (!FlavorsConfig.isMock) {
      try {
        final response = await CustomHttpUtils.customHttpUtilsInstance.post(
            apiUrl: subscriptionApiUrl,
            requestModel: {
              'plan': plan.apiValue,
              'transaction_id': transactionId,
            });
        final result = CustomHttpUtils.returnResponse(response);
        final serverSub = UserSubscriptionModel.fromJson(result['data']);
        await _prefs.saveObject(serverSub, SharedPrefEnum.activePlan.value);
        return serverSub;
      } catch (e) {
        log(e.toString());
        return null;
      }
    }

    await _prefs.saveObject(sub, SharedPrefEnum.activePlan.value);
    return sub;
  }

  // ------------------------------------------------ daily swipe counters --

  Future<DailyUsageModel> getDailyUsage() async {
    if (!FlavorsConfig.isMock) {
      // the server counts every swipe; take its numbers when online
      try {
        final response = await CustomHttpUtils.customHttpUtilsInstance
            .get(apiUrl: usageApiUrl);
        final usage = DailyUsageModel.fromJson(
            CustomHttpUtils.returnResponse(response)['data']);
        // local keys use the app's own format (see the offline path below)
        final today = todayKey();
        usage.dayKey = today;
        usage.monthKey = today.substring(0, today.lastIndexOf('-'));
        await saveDailyUsage(usage);
        return usage;
      } catch (e) {
        log(e.toString());
      }
    }
    final data = await _prefs.getObject(SharedPrefEnum.dailyUsage.value);
    final today = todayKey();
    final month = today.substring(0, today.lastIndexOf('-'));
    DailyUsageModel usage = data is Map<String, dynamic>
        ? DailyUsageModel.fromJson(data)
        : DailyUsageModel(dayKey: today, monthKey: month);

    if (usage.dayKey != today) {
      usage = DailyUsageModel(
        dayKey: today,
        monthKey: usage.monthKey,
        boostsUsedThisMonth: usage.boostsUsedThisMonth,
        boostActiveUntil: usage.boostActiveUntil,
      );
    }
    if (usage.monthKey != month) {
      usage.monthKey = month;
      usage.boostsUsedThisMonth = 0;
    }
    return usage;
  }

  Future<void> saveDailyUsage(DailyUsageModel usage) async {
    await _prefs.saveObject(usage, SharedPrefEnum.dailyUsage.value);
  }
}
