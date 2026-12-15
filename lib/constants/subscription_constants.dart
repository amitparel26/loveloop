/// ---------------------------------------------------------------------------
///  Love Loop subscription model — every rule lives here so it is easy to tune.
///
///  1. FREE            – same as Tinder free: limited daily likes, 1 super like
///                       a day, no rewind, "Likes You" is blurred.
///  2. PREMIUM MONTHLY – same as Tinder Gold: unlimited likes, rewind,
///                       5 super likes a day, 1 boost a month, see who likes
///                       you and match with them for free.
///  3. PAY PER MATCH   – no monthly fee. If A likes B, B sees A blurred in
///                       "Likes You" and pays ₹[payPerMatchPrice] to unlock
///                       A's full profile. Unlocking instantly creates the
///                       match (A already liked B). Matches made by normal
///                       mutual swiping stay free.
/// ---------------------------------------------------------------------------
library;

enum SubscriptionPlanType { free, premiumMonthly, payPerMatch }

class SubscriptionRules {
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';

  /// price of Premium per month
  static const int premiumMonthlyPrice = 499;

  /// price to unlock one person who liked you (plan 3)
  static const int payPerMatchPrice = 50;

  /// daily like limit for non-premium users
  static const int freeDailyLikes = 25;

  /// pay-per-match users get a few more swipes than free
  static const int payPerMatchDailyLikes = 50;

  static const int freeDailySuperLikes = 1;
  static const int premiumDailySuperLikes = 5;
  static const int premiumMonthlyBoosts = 1;

  /// premium validity in days
  static const int premiumValidityDays = 30;

  /// boost duration
  static const Duration boostDuration = Duration(minutes: 30);
}

extension SubscriptionPlanTypeExtension on SubscriptionPlanType {
  String get apiValue {
    switch (this) {
      case SubscriptionPlanType.free:
        return 'free';
      case SubscriptionPlanType.premiumMonthly:
        return 'premium_monthly';
      case SubscriptionPlanType.payPerMatch:
        return 'pay_per_match';
    }
  }

  static SubscriptionPlanType fromApi(String? value) {
    return SubscriptionPlanType.values.firstWhere((p) => p.apiValue == value,
        orElse: () => SubscriptionPlanType.free);
  }

  String get titleKey {
    switch (this) {
      case SubscriptionPlanType.free:
        return 'plan_free';
      case SubscriptionPlanType.premiumMonthly:
        return 'plan_premium';
      case SubscriptionPlanType.payPerMatch:
        return 'plan_pay_per_match';
    }
  }

  /// `null` = unlimited
  int? get dailyLikeLimit {
    switch (this) {
      case SubscriptionPlanType.free:
        return SubscriptionRules.freeDailyLikes;
      case SubscriptionPlanType.premiumMonthly:
        return null;
      case SubscriptionPlanType.payPerMatch:
        return SubscriptionRules.payPerMatchDailyLikes;
    }
  }

  int get dailySuperLikes => this == SubscriptionPlanType.premiumMonthly
      ? SubscriptionRules.premiumDailySuperLikes
      : SubscriptionRules.freeDailySuperLikes;

  int get monthlyBoosts => this == SubscriptionPlanType.premiumMonthly
      ? SubscriptionRules.premiumMonthlyBoosts
      : 0;

  bool get canRewind => this == SubscriptionPlanType.premiumMonthly;

  /// can see who liked you without paying
  bool get canSeeLikesForFree => this == SubscriptionPlanType.premiumMonthly;

  /// can unlock a single like for ₹50
  bool get canUnlockLikeIndividually =>
      this == SubscriptionPlanType.payPerMatch;

  bool get hasAds => this == SubscriptionPlanType.free;

  bool get isPaid => this != SubscriptionPlanType.free;
}
