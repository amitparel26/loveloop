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
          // Supabase → Project Settings → API (both values are public)
          supabaseUrl: defineOr(
              _supabaseUrlOverride, 'https://YOUR-DEV-PROJECT.supabase.co'),
          supabaseAnonKey: defineOr(_supabaseKeyOverride,
              'sb_publishable_4mC-LL2te6SsXNpWBUn4uQ_QvHBob5V'),
        );
      case Flavor.staging:
        return FlavorValues(
          flavor: Flavor.staging,
          name: 'Love Loop Staging',
          baseUrl: defineOr(
              _apiOverride, 'https://staging.api.loveloop.app/api/v1'),
          envFile: '.env.staging',
          supabaseUrl: defineOr(
              _supabaseUrlOverride, 'https://YOUR-STAGING-PROJECT.supabase.co'),
          supabaseAnonKey: defineOr(_supabaseKeyOverride, ''),
        );
      case Flavor.prod:
        return FlavorValues(
          flavor: Flavor.prod,
          name: 'Love Loop',
          baseUrl: defineOr(_apiOverride, 'https://api.loveloop.app/api/v1'),
          envFile: '.env',
          supabaseUrl: defineOr(
              _supabaseUrlOverride, 'https://YOUR-PROD-PROJECT.supabase.co'),
          supabaseAnonKey: defineOr(_supabaseKeyOverride, ''),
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
