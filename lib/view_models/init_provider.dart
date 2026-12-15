import 'package:flutter/material.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/location_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class InitProvider with ChangeNotifier {
  /// decides where a cold start goes: welcome, onboarding or dashboard
  Future<void> actionOnInit({required BuildContext context}) async {
    final authProvider = context.read<AuthProvider>();
    final subscriptionProvider = context.read<SubscriptionProvider>();
    final locationProvider = context.read<LocationProvider>();

    await Future.wait([
      authProvider.loadFromStorage(),
      subscriptionProvider.load(),
      locationProvider.resetToCurrentLocation(),
      // keep the splash on screen for a moment
      Future.delayed(const Duration(milliseconds: 1500)),
    ]);

    if (!context.mounted) return;

    String route;
    if (!authProvider.isLoggedIn) {
      route = MyRoutes.welcomeScreen;
    } else if (authProvider.myProfile == null ||
        authProvider.authModel?.isOnboarded == false) {
      route = MyRoutes.profileSetupScreen;
    } else {
      route = MyRoutes.dashboardScreen;
    }

    NavigatorUtils.navigatorUtilsInstance.navigatorClearStack(context, route);
  }
}
