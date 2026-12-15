import 'package:flutter/material.dart';
import 'package:love_loop/view/auth/init/init.dart';
import 'package:love_loop/view/auth/otp/otp_verify.dart';
import 'package:love_loop/view/auth/phone/phone_login.dart';
import 'package:love_loop/view/auth/welcome/welcome.dart';
import 'package:love_loop/view/chat/chat_view.dart';
import 'package:love_loop/view/dashboard/dashboard.dart';
import 'package:love_loop/view/match/its_a_match_view.dart';
import 'package:love_loop/view/onboarding/profile_setup/profile_setup.dart';
import 'package:love_loop/view/profile/edit_profile/edit_profile.dart';
import 'package:love_loop/view/profile_details/profile_details.dart';
import 'package:love_loop/view/settings/discovery_settings/discovery_settings_view.dart';
import 'package:love_loop/view/settings/location/location_view.dart';
import 'package:love_loop/view/settings/settings_view.dart';
import 'package:love_loop/view/subscription/subscription_view.dart';

class MyRoutes {
  static const String initScreen = '/';
  static const String welcomeScreen = '/welcomeScreen';
  static const String loginScreen = '/loginScreen';
  static const String otpScreen = '/otpScreen';
  static const String profileSetupScreen = '/profileSetupScreen';
  static const String dashboardScreen = '/dashboardScreen';
  static const String profileDetailsScreen = '/profileDetailsScreen';
  static const String itsAMatchScreen = '/itsAMatchScreen';
  static const String chatScreen = '/chatScreen';
  static const String editProfileScreen = '/editProfileScreen';
  static const String settingsScreen = '/settingsScreen';
  static const String discoverySettingsScreen = '/discoverySettingsScreen';
  static const String subscriptionScreen = '/subscriptionScreen';
  static const String locationScreen = '/locationScreen';

  static Map<String, WidgetBuilder> routes() {
    Map<String, WidgetBuilder> map = {
      initScreen: (context) => const InitView(),
      welcomeScreen: (context) => const WelcomeView(),
      loginScreen: (context) => const PhoneLoginView(),
      otpScreen: (context) => const OtpVerifyView(),
      profileSetupScreen: (context) => const ProfileSetupView(),
      dashboardScreen: (context) => const DashboardView(),
      profileDetailsScreen: (context) => const ProfileDetailsView(),
      itsAMatchScreen: (context) => const ItsAMatchView(),
      chatScreen: (context) => const ChatView(),
      editProfileScreen: (context) => const EditProfileView(),
      settingsScreen: (context) => const SettingsView(),
      discoverySettingsScreen: (context) => const DiscoverySettingsView(),
      subscriptionScreen: (context) => const SubscriptionView(),
      locationScreen: (context) => const LocationView(),
    };
    return map;
  }
}
