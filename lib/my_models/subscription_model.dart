import 'package:love_loop/constants/subscription_constants.dart';

/// The current user's plan
class UserSubscriptionModel {
  SubscriptionPlanType plan;
  DateTime? startedAt;
  DateTime? expiresAt;
  bool autoRenew;

  UserSubscriptionModel({
    this.plan = SubscriptionPlanType.free,
    this.startedAt,
    this.expiresAt,
    this.autoRenew = false,
  });

  /// A premium plan past its expiry falls back to free.
  SubscriptionPlanType get effectivePlan {
    if (plan == SubscriptionPlanType.premiumMonthly &&
        expiresAt != null &&
        DateTime.now().isAfter(expiresAt!)) {
      return SubscriptionPlanType.free;
    }
    return plan;
  }

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) =>
      UserSubscriptionModel(
        plan: SubscriptionPlanTypeExtension.fromApi(json['plan']),
        startedAt: json['started_at'] != null
            ? DateTime.tryParse(json['started_at'])
            : null,
        expiresAt: json['expires_at'] != null
            ? DateTime.tryParse(json['expires_at'])
            : null,
        autoRenew: json['auto_renew'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'plan': plan.apiValue,
        'started_at': startedAt?.toIso8601String(),
        'expires_at': expiresAt?.toIso8601String(),
        'auto_renew': autoRenew,
      };
}

/// Swipe counters that reset every day (stored locally, enforced on server)
class DailyUsageModel {
  String dayKey;
  int likesUsed;
  int superLikesUsed;
  int boostsUsedThisMonth;
  String? monthKey;
  DateTime? boostActiveUntil;

  DailyUsageModel({
    required this.dayKey,
    this.likesUsed = 0,
    this.superLikesUsed = 0,
    this.boostsUsedThisMonth = 0,
    this.monthKey,
    this.boostActiveUntil,
  });

  bool get isBoostActive =>
      boostActiveUntil != null && DateTime.now().isBefore(boostActiveUntil!);

  factory DailyUsageModel.fromJson(Map<String, dynamic> json) =>
      DailyUsageModel(
        dayKey: json['day_key'] ?? '',
        likesUsed: json['likes_used'] ?? 0,
        superLikesUsed: json['super_likes_used'] ?? 0,
        boostsUsedThisMonth: json['boosts_used_this_month'] ?? 0,
        monthKey: json['month_key'],
        boostActiveUntil: json['boost_active_until'] != null
            ? DateTime.tryParse(json['boost_active_until'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'day_key': dayKey,
        'likes_used': likesUsed,
        'super_likes_used': superLikesUsed,
        'boosts_used_this_month': boostsUsedThisMonth,
        'month_key': monthKey,
        'boost_active_until': boostActiveUntil?.toIso8601String(),
      };
}
