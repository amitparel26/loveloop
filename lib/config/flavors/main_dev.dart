import 'package:love_loop/config/flavors/flavor_values.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';

/// flutter run --flavor dev -t lib/config/flavors/main_dev.dart
void main() => runFlavor(FlavorValues.of(Flavor.dev));
