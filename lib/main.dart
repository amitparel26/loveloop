import 'package:flutter/services.dart' show appFlavor;
import 'package:love_loop/config/flavors/flavor_values.dart';

/// `flutter run --flavor <dev|staging|prod>` without `-t` lands here and runs
/// the matching flavor. Always pass `--flavor`: Android has no build without
/// one, and iOS would build the prod app id with dev settings.
void main() => runFlavor(FlavorValues.of(flavorFromName(appFlavor)));
