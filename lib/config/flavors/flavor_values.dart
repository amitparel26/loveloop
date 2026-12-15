import 'dart:io';

import 'package:love_loop/common/main_common.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';

/// Everything that differs between flavors, in one place.
///
/// The native side (Android productFlavors / iOS schemes) gives each flavor
/// its own app id and name, so dev, staging and prod install side by side:
///
/// | flavor  | app id                    | name              |
/// |---------|---------------------------|-------------------|
/// | dev     | com.loveloop.app.dev      | Love Loop Dev     |
/// | staging | com.loveloop.app.staging  | Love Loop Staging |
/// | prod    | com.loveloop.app          | Love Loop         |
///
/// Any value can be overridden at build time with `--dart-define`:
/// API_BASE_URL, SUPABASE_URL, SUPABASE_ANON_KEY.
class FlavorValues {
  final Flavor flavor;
  final String name;
  final String baseUrl;
  final String envFile;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final bool useMockApi;

  const FlavorValues({
    required this.flavor,
    required this.name,
    required this.baseUrl,
    required this.envFile,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.useMockApi = false,
  });

  /// Live backend on Render (see love_loop_backend/render.yaml).
  static const liveApiUrl = 'https://loveloop-api.onrender.com/api/v1';

  /// One Supabase project for now, shared by every flavor
  /// (Project Settings → Data API; both values are public).
  static const supabaseProjectUrl = 'https://YOUR-PROJECT-REF.supabase.co';
  static const supabasePublishableKey =
      'sb_publishable_4mC-LL2te6SsXNpWBUn4uQ_QvHBob5V';

  static const _apiOverride = String.fromEnvironment('API_BASE_URL');
  static const _supabaseUrlOverride = String.fromEnvironment('SUPABASE_URL');
  static const _supabaseKeyOverride =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  factory FlavorValues.of(Flavor flavor) {
    switch (flavor) {
      case Flavor.dev:
        return FlavorValues(
          flavor: Flavor.dev,
          name: 'Love Loop Dev',
          // the backend on this computer; the Android emulator reaches it
          // as 10.0.2.2. Real phone: --dart-define=API_BASE_URL=http://<LAN-IP>:3000/api/v1
          baseUrl: defineOr(
              _apiOverride,
              Platform.isAndroid
                  ? 'http://10.0.2.2:3000/api/v1'
                  : 'http://localhost:3000/api/v1'),
          envFile: '.env.dev',
          supabaseUrl: defineOr(_supabaseUrlOverride, supabaseProjectUrl),
          supabaseAnonKey:
              defineOr(_supabaseKeyOverride, supabasePublishableKey),
        );
      case Flavor.staging:
        return FlavorValues(
          flavor: Flavor.staging,
          name: 'Love Loop Staging',
          // the live server
          baseUrl: defineOr(_apiOverride, liveApiUrl),
          envFile: '.env.staging',
          supabaseUrl: defineOr(_supabaseUrlOverride, supabaseProjectUrl),
          supabaseAnonKey:
              defineOr(_supabaseKeyOverride, supabasePublishableKey),
        );
      case Flavor.prod:
        return FlavorValues(
          flavor: Flavor.prod,
          name: 'Love Loop',
          // the live server; give prod its own once you have real users
          baseUrl: defineOr(_apiOverride, liveApiUrl),
          envFile: '.env',
          supabaseUrl: defineOr(_supabaseUrlOverride, supabaseProjectUrl),
          supabaseAnonKey:
              defineOr(_supabaseKeyOverride, supabasePublishableKey),
        );
    }
  }

  /// Offline demo on in-memory data (installed as the dev app).
  static const mock = FlavorValues(
    flavor: Flavor.dev,
    name: 'Love Loop (demo)',
    baseUrl: '',
    envFile: '.env.dev',
    useMockApi: true,
  );
}

/// Native flavor name (`flutter run --flavor <name>`) → [Flavor].
/// No flavor (plain `flutter run`) means dev.
Flavor flavorFromName(String? name) => Flavor.values.firstWhere(
      (f) => f.name == name,
      orElse: () => Flavor.dev,
    );

Future<void> runFlavor(FlavorValues values) => mainCommon(
      appFlavor: values.flavor,
      baseUrl: values.baseUrl,
      name: values.name,
      envFile: values.envFile,
      supabaseUrl: values.supabaseUrl,
      supabaseAnonKey: values.supabaseAnonKey,
      useMockApi: values.useMockApi,
    );
