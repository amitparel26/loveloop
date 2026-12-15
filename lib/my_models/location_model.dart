import 'dart:math';

/// A place the user can switch Discover to (like a "passport" location).
/// `null` everywhere in the app means "my current location".
class LocationModel {
  final String id;
  final String name;
  final String? country;
  final double latitude;
  final double longitude;

  const LocationModel({
    required this.id,
    required this.name,
    this.country,
    required this.latitude,
    required this.longitude,
  });

  String get displayName =>
      (country ?? '').isEmpty ? name : '$name, $country';

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] ?? '',
        country: json['country'],
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
      };

  /// Great-circle distance in km (haversine)
  double distanceTo(double lat, double lng) =>
      haversineKm(latitude, longitude, lat, lng);

  @override
  bool operator ==(Object other) => other is LocationModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a));
}

/// Cities offered in the "Add a location" search.
/// Swap this for a places/geocoding API when the backend supports it.
class PopularLocations {
  PopularLocations._();

  /// Used as "my current location" by the mock backend
  static const LocationModel home = mumbai;

  static const mumbai = LocationModel(
      id: 'mumbai', name: 'Mumbai', country: 'India',
      latitude: 19.0760, longitude: 72.8777);
  static const delhi = LocationModel(
      id: 'delhi', name: 'New Delhi', country: 'India',
      latitude: 28.6139, longitude: 77.2090);
  static const bengaluru = LocationModel(
      id: 'bengaluru', name: 'Bengaluru', country: 'India',
      latitude: 12.9716, longitude: 77.5946);
  static const pune = LocationModel(
      id: 'pune', name: 'Pune', country: 'India',
      latitude: 18.5204, longitude: 73.8567);
  static const hyderabad = LocationModel(
      id: 'hyderabad', name: 'Hyderabad', country: 'India',
      latitude: 17.3850, longitude: 78.4867);
  static const chennai = LocationModel(
      id: 'chennai', name: 'Chennai', country: 'India',
      latitude: 13.0827, longitude: 80.2707);
  static const kolkata = LocationModel(
      id: 'kolkata', name: 'Kolkata', country: 'India',
      latitude: 22.5726, longitude: 88.3639);
  static const jaipur = LocationModel(
      id: 'jaipur', name: 'Jaipur', country: 'India',
      latitude: 26.9124, longitude: 75.7873);
  static const goa = LocationModel(
      id: 'goa', name: 'Goa', country: 'India',
      latitude: 15.4909, longitude: 73.8278);
  static const dubai = LocationModel(
      id: 'dubai', name: 'Dubai', country: 'UAE',
      latitude: 25.2048, longitude: 55.2708);
  static const singapore = LocationModel(
      id: 'singapore', name: 'Singapore', country: 'Singapore',
      latitude: 1.3521, longitude: 103.8198);
  static const london = LocationModel(
      id: 'london', name: 'London', country: 'UK',
      latitude: 51.5072, longitude: -0.1276);
  static const newYork = LocationModel(
      id: 'new_york', name: 'New York', country: 'USA',
      latitude: 40.7128, longitude: -74.0060);

  static const List<LocationModel> all = [
    mumbai, delhi, bengaluru, pune, hyderabad, chennai, kolkata, jaipur, goa,
    dubai, singapore, london, newYork,
  ];

  static List<LocationModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((l) =>
            l.name.toLowerCase().contains(q) ||
            (l.country ?? '').toLowerCase().contains(q))
        .toList();
  }
}
