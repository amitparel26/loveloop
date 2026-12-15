import 'package:flutter_test/flutter_test.dart';
import 'package:love_loop/config/flavors/flavor_values.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';

void main() {
  group('flavors', () {
    test('native flavor names map to Flavor, default dev', () {
      expect(flavorFromName('dev'), Flavor.dev);
      expect(flavorFromName('staging'), Flavor.staging);
      expect(flavorFromName('prod'), Flavor.prod);
      expect(flavorFromName(null), Flavor.dev);
      expect(flavorFromName('unknown'), Flavor.dev);
    });

    test('each flavor has its own name, dev is local, live ones use https', () {
      final values = Flavor.values.map(FlavorValues.of).toList();
      expect(values.map((v) => v.name).toSet().length, Flavor.values.length);
      expect(FlavorValues.of(Flavor.dev).baseUrl,
          isNot(FlavorValues.of(Flavor.prod).baseUrl));
      expect(FlavorValues.of(Flavor.prod).baseUrl, startsWith('https://'));
      expect(FlavorValues.of(Flavor.staging).baseUrl, startsWith('https://'));
      expect(values.every((v) => !v.useMockApi), isTrue);
    });

    test('the demo flavor runs on mock data', () {
      expect(FlavorValues.mock.useMockApi, isTrue);
    });
  });
}
