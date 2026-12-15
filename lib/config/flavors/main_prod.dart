import 'package:love_loop/config/flavors/flavor_values.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';

/// flutter run --flavor prod -t lib/config/flavors/main_prod.dart
void main() => runFlavor(FlavorValues.of(Flavor.prod));
