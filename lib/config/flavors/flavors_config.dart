enum Flavor { dev, staging, prod }

class FlavorsConfig {
  final Flavor appFlavor;

  /// Love Loop API, e.g. https://api.loveloop.app/api/v1
  final String baseUrl;
  final String name;
  final String envFile;

  /// Supabase project URL + anon (public) key. Used only for Realtime chat:
  /// every other call goes through [baseUrl]. Empty = live chat off.
  final String supabaseUrl;
  final String supabaseAnonKey;

  /// When true every service answers from the in-memory [MockBackend]
  /// so the app is fully usable without a server.
  final bool useMockApi;

  static FlavorsConfig? _instance;

  factory FlavorsConfig({
    required Flavor appFlavor,
    required String baseUrl,
    required String name,
    required String envFile,
    String supabaseUrl = '',
    String supabaseAnonKey = '',
    bool useMockApi = false,
  }) {
    _instance ??= FlavorsConfig._internal(appFlavor, baseUrl, name, envFile,
        supabaseUrl, supabaseAnonKey, useMockApi);
    return _instance!;
  }

  FlavorsConfig._internal(this.appFlavor, this.baseUrl, this.name,
      this.envFile, this.supabaseUrl, this.supabaseAnonKey, this.useMockApi);

  static FlavorsConfig get instance => _instance!;
  static Flavor get flavor => _instance!.appFlavor;
  static String get baseUrlValue => _instance!.baseUrl;
  static String get appName => _instance!.name;
  static String get envFileName => _instance!.envFile;
  static bool get isMock => _instance?.useMockApi ?? true;

  static bool get hasRealtime =>
      !isMock &&
      _instance!.supabaseUrl.isNotEmpty &&
      _instance!.supabaseAnonKey.isNotEmpty;
}

/// `--dart-define=NAME=value` wins over the value written in the flavor file,
/// so CI and real devices can point somewhere else without code changes.
String defineOr(String value, String fallback) =>
    value.isNotEmpty ? value : fallback;
