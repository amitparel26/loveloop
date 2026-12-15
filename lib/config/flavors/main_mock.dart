import 'package:love_loop/config/flavors/flavor_values.dart';

/// Offline demo: every service answers from the in-memory MockBackend.
/// Sign in with any phone number and the code 123456.
///   flutter run --flavor dev -t lib/config/flavors/main_mock.dart
void main() => runFlavor(FlavorValues.mock);
