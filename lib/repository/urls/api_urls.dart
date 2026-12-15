import 'package:love_loop/config/flavors/flavors_config.dart';

String get baseApiUrl => FlavorsConfig.instance.baseUrl;

/// auth
String get sendOtpApiUrl => "$baseApiUrl/auth/otp/send";
String get verifyOtpApiUrl => "$baseApiUrl/auth/otp/verify";
String get logoutApiUrl => "$baseApiUrl/auth/logout";
String get refreshTokenApiUrl => "$baseApiUrl/auth/refresh";

/// profile
String get myProfileApiUrl => "$baseApiUrl/me/profile";
String get uploadPhotoApiUrl => "$baseApiUrl/me/photos";
String get verifyPhotoApiUrl => "$baseApiUrl/me/photos/verify";
String get deleteAccountApiUrl => "$baseApiUrl/me";
String get discoverySettingsApiUrl => "$baseApiUrl/me/discovery-settings";
String get myLocationApiUrl => "$baseApiUrl/me/location";
String get devicesApiUrl => "$baseApiUrl/me/devices"; // DELETE /{token}

/// discover / swipe
String get discoverFeedApiUrl => "$baseApiUrl/discover";
String get swipeApiUrl => "$baseApiUrl/swipe";
String get rewindApiUrl => "$baseApiUrl/swipe/rewind";
String get boostApiUrl => "$baseApiUrl/boost";
String get profileDetailsApiUrl => "$baseApiUrl/profiles"; // /{id}

/// likes you + pay per match
String get likesYouApiUrl => "$baseApiUrl/likes/received";
String get unlockLikeApiUrl => "$baseApiUrl/likes/unlock"; // /{likeId}

/// matches + chat
String get matchesApiUrl => "$baseApiUrl/matches";
String get unmatchApiUrl => "$baseApiUrl/matches"; // DELETE /{id}
String get messagesApiUrl => "$baseApiUrl/matches"; // /{id}/messages, /{id}/messages/read
String get reportUserApiUrl => "$baseApiUrl/reports";

/// subscription + payment
String get subscriptionApiUrl => "$baseApiUrl/subscription";
String get usageApiUrl => "$baseApiUrl/subscription/usage";
String get createOrderApiUrl => "$baseApiUrl/payments/order";
String get verifyPaymentApiUrl => "$baseApiUrl/payments/verify";
