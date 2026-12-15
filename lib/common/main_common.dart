import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/service/notifications/push_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/provider_utils.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> mainCommon({
  required Flavor appFlavor,
  required String baseUrl,
  required String name,
  required String envFile,
  String supabaseUrl = '',
  String supabaseAnonKey = '',
  bool useMockApi = false,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Save flavor config globally
  FlavorsConfig(
    appFlavor: appFlavor,
    baseUrl: baseUrl,
    name: name,
    envFile: envFile,
    supabaseUrl: supabaseUrl,
    supabaseAnonKey: supabaseAnonKey,
    useMockApi: useMockApi,
  );

  await _initializeApp();

  final prefs = await SharedPreferences.getInstance();
  final savedLanguageCode = prefs.getString('selected_language') ?? 'en';

  await EasyLocalization.ensureInitialized();

  runApp(
    MultiProvider(
      providers: ProviderUtils.providerUtilsInstance.getProviders(),
      child: EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: Locale(savedLanguageCode),
        child: const MyHomePage(),
      ),
    ),
  );
}

Future<void> _initializeApp() async {
  await initializeDateFormatting('en_US', null);

  if (Platform.isAndroid) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));
  }
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  try {
    await dotenv.load(fileName: FlavorsConfig.envFileName);
  } catch (e) {
    debugPrint('⚠️ could not load ${FlavorsConfig.envFileName}: $e');
  }

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Firebase is optional: without its config files push stays off
  if (!FlavorsConfig.isMock) await PushService.pushServiceInstance.initialize();
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext parentContext) {
    Map<String, WidgetBuilder> routes = {};
    routes.addAll(MyRoutes.routes());

    return ScreenUtilInit(
      // same design size as globall_app
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          key: ValueKey(context.locale.languageCode),
          navigatorKey: NavigatorUtils.navigatorKey,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          navigatorObservers: [NavigatorUtils.appNavigatorObserver],
          title: FlavorsConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: AppColours.primary,
            colorScheme:
                ColorScheme.fromSeed(seedColor: AppColours.primary),
            scaffoldBackgroundColor: AppColours.colorWhite,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            textTheme:
                GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
          ),
          // keeps text readable on every phone size and stops huge system
          // font settings from breaking layouts
          builder: (context, child) =>
              ResponsiveUtils.clampTextScale(context, child),
          routes: routes,
          initialRoute: MyRoutes.initScreen,
        );
      },
    );
  }
}
