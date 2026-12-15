import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/common/widgets/dialog/confirmation_dialog.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/discovery_settings_model.dart';
import 'package:love_loop/service/profile/profile_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/dashboard_provider.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

class SettingsProvider with ChangeNotifier {
  final _service = ProfileApiService.profileServiceInstance;

  DiscoverySettingsModel settings = DiscoverySettingsModel();
  bool isLoading = false;
  bool _changed = false;

  Future<void> loadDiscoverySettings() async {
    settings = await _service.getDiscoverySettings();
    _changed = false;
    notifyListeners();
  }

  void setDistance(double km) {
    settings.maxDistanceKm = km;
    _changed = true;
    notifyListeners();
  }

  void setAgeRange(RangeValues values) {
    settings.minAge = values.start.round();
    settings.maxAge = values.end.round();
    _changed = true;
    notifyListeners();
  }

  void setShowMe(ShowMe value) {
    settings.showMe = value;
    _changed = true;
    notifyListeners();
  }

  void setVerifiedOnly(bool value) {
    settings.verifiedOnly = value;
    _changed = true;
    notifyListeners();
  }

  void setVisible(bool value) {
    settings.showMeOnLoveLoop = value;
    _changed = true;
    notifyListeners();
  }

  /// saves and returns `true` to the Discover tab so it reloads the feed
  Future<void> saveAndClose({required BuildContext context}) async {
    if (_changed) {
      isLoading = true;
      notifyListeners();
      await _service.saveDiscoverySettings(settings);
      isLoading = false;
      notifyListeners();
      showCustomToast(toastMsg: StringConstants.settingsSaved.tr());
    }
    if (context.mounted) {
      Navigator.of(context).pop(_changed);
    }
  }

  Future<void> logout({required BuildContext context}) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: StringConstants.logout.tr(),
      message: StringConstants.logoutConfirm.tr(),
      confirmText: StringConstants.logout.tr(),
    );
    if (!confirmed || !context.mounted) return;
    await _signOut(context);
  }

  Future<void> deleteAccount({required BuildContext context}) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: StringConstants.deleteAccount.tr(),
      message: StringConstants.deleteAccountConfirm.tr(),
      confirmText: StringConstants.deleteAccount.tr(),
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;
    isLoading = true;
    notifyListeners();
    final ok = await _service.deleteAccount();
    isLoading = false;
    notifyListeners();
    if (!ok) {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
      return;
    }
    if (context.mounted) await _signOut(context);
  }

  Future<void> _signOut(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final matchesProvider = context.read<MatchesProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final subscriptionProvider = context.read<SubscriptionProvider>();
    await authProvider.clearSession();
    matchesProvider.clear();
    dashboardProvider.changeTab(0);
    await subscriptionProvider.load();
    if (context.mounted) {
      NavigatorUtils.navigatorUtilsInstance
          .navigatorClearStack(context, MyRoutes.welcomeScreen);
    }
  }
}
