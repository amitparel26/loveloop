import 'package:love_loop/config/flavors/flavor_values.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';

/// flutter run --flavor staging -t lib/config/flavors/main_staging.dart
void main() => runFlavor(FlavorValues.of(Flavor.staging));
