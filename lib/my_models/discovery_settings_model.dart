import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/my_models/location_model.dart';

class DiscoverySettingsModel {
  double maxDistanceKm;
  int minAge;
  int maxAge;
  ShowMe showMe;
  bool showMeOnLoveLoop;

  /// Discover shows only people with a verified photo
  bool verifiedOnly;

  /// Where Discover looks for people. `null` = my current location.
  LocationModel? location;

  DiscoverySettingsModel({
    this.maxDistanceKm = 50,
    this.minAge = 18,
    this.maxAge = 40,
    this.showMe = ShowMe.everyone,
    this.showMeOnLoveLoop = true,
    this.verifiedOnly = false,
    this.location,
  });

  factory DiscoverySettingsModel.fromJson(Map<String, dynamic> json) =>
      DiscoverySettingsModel(
        maxDistanceKm: (json['max_distance_km'] as num?)?.toDouble() ?? 50,
        minAge: json['min_age'] ?? 18,
        maxAge: json['max_age'] ?? 40,
        showMe: ShowMeExtension.fromApi(json['show_me']),
        showMeOnLoveLoop: json['show_me_on_love_loop'] ?? true,
        verifiedOnly: json['verified_only'] ?? false,
        location: json['location'] is Map<String, dynamic>
            ? LocationModel.fromJson(json['location'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'max_distance_km': maxDistanceKm,
        'min_age': minAge,
        'max_age': maxAge,
        'show_me': showMe.name,
        'show_me_on_love_loop': showMeOnLoveLoop,
        'verified_only': verifiedOnly,
        'location': location?.toJson(),
      };

  /// Flat params for `GET /discover`. Without latitude/longitude the server
  /// should use the user's current location.
  Map<String, dynamic> toQueryParameters() => {
        'max_distance_km': maxDistanceKm,
        'min_age': minAge,
        'max_age': maxAge,
        'show_me': showMe.name,
        'verified_only': verifiedOnly,
        if (location != null) ...{
          'latitude': location!.latitude,
          'longitude': location!.longitude,
        },
      };

  DiscoverySettingsModel copy() => DiscoverySettingsModel.fromJson(toJson());
}
