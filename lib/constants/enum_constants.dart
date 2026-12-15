enum SharedPrefEnum {
  authModel,
  userProfile,
  onboardingDone,
  discoverySettings,
  dailyUsage,
  activePlan,
  selectedLanguage,
  savedLocations,
}

extension SharedPrefEnumExtension on SharedPrefEnum {
  String get value {
    switch (this) {
      case SharedPrefEnum.authModel:
        return 'auth_model';
      case SharedPrefEnum.userProfile:
        return 'user_profile';
      case SharedPrefEnum.onboardingDone:
        return 'onboarding_done';
      case SharedPrefEnum.discoverySettings:
        return 'discovery_settings';
      case SharedPrefEnum.dailyUsage:
        return 'daily_usage';
      case SharedPrefEnum.activePlan:
        return 'active_plan';
      case SharedPrefEnum.selectedLanguage:
        return 'selected_language';
      case SharedPrefEnum.savedLocations:
        return 'saved_locations';
    }
  }
}

enum Gender { woman, man, nonBinary }

extension GenderExtension on Gender {
  String get apiValue => name;

  String get labelKey {
    switch (this) {
      case Gender.woman:
        return 'woman';
      case Gender.man:
        return 'man';
      case Gender.nonBinary:
        return 'non_binary';
    }
  }

  static Gender fromApi(String? value) => Gender.values
      .firstWhere((g) => g.name == value, orElse: () => Gender.woman);
}

enum ShowMe { women, men, everyone }

extension ShowMeExtension on ShowMe {
  String get labelKey {
    switch (this) {
      case ShowMe.women:
        return 'women';
      case ShowMe.men:
        return 'men';
      case ShowMe.everyone:
        return 'everyone';
    }
  }

  bool accepts(Gender gender) {
    switch (this) {
      case ShowMe.women:
        return gender == Gender.woman;
      case ShowMe.men:
        return gender == Gender.man;
      case ShowMe.everyone:
        return true;
    }
  }

  static ShowMe fromApi(String? value) => ShowMe.values
      .firstWhere((g) => g.name == value, orElse: () => ShowMe.everyone);
}

/// What the user did on a card
enum SwipeAction { nope, like, superLike }

enum SwipeResultStatus {
  /// action saved, nothing else happened
  saved,

  /// both users liked each other -> show "It's a match"
  matched,

  /// user ran out of daily likes / super likes
  limitReached,

  failed,
}

enum PaymentPurpose { premiumMonthly, unlockLike }

enum PaymentStatus { success, cancelled, failed }

enum MessageStatus { sending, sent, read, failed }
