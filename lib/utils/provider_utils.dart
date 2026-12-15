import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/chat_provider.dart';
import 'package:love_loop/view_models/dashboard_provider.dart';
import 'package:love_loop/view_models/discover_provider.dart';
import 'package:love_loop/view_models/edit_profile_provider.dart';
import 'package:love_loop/view_models/init_provider.dart';
import 'package:love_loop/view_models/likes_provider.dart';
import 'package:love_loop/view_models/location_provider.dart';
import 'package:love_loop/view_models/matches_provider.dart';
import 'package:love_loop/view_models/phone_auth_provider.dart';
import 'package:love_loop/view_models/profile_setup_provider.dart';
import 'package:love_loop/view_models/settings_provider.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Same pattern as globall_app: every ChangeNotifier is registered once here.
class ProviderUtils {
  static final ProviderUtils _providerUtils = ProviderUtils();

  static ProviderUtils get providerUtilsInstance => _providerUtils;

  List<SingleChildWidget> getProviders() {
    return [
      ChangeNotifierProvider(create: (context) => AuthProvider()),
      ChangeNotifierProvider(create: (context) => InitProvider()),
      ChangeNotifierProvider(create: (context) => PhoneAuthProvider()),
      ChangeNotifierProvider(create: (context) => ProfileSetupProvider()),
      ChangeNotifierProvider(create: (context) => SubscriptionProvider()),
      ChangeNotifierProvider(create: (context) => DashboardProvider()),
      ChangeNotifierProvider(create: (context) => DiscoverProvider()),
      ChangeNotifierProvider(create: (context) => LikesProvider()),
      ChangeNotifierProvider(create: (context) => MatchesProvider()),
      ChangeNotifierProvider(create: (context) => ChatProvider()),
      ChangeNotifierProvider(create: (context) => EditProfileProvider()),
      ChangeNotifierProvider(create: (context) => SettingsProvider()),
      ChangeNotifierProvider(create: (context) => LocationProvider()),
    ];
  }
}
