import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/utils/utils.dart';

class UserProfileModel {
  String? id;
  String? name;
  DateTime? dateOfBirth;
  Gender? gender;
  ShowMe? showMe;
  List<String> photos;
  String? bio;
  List<String> interests;
  String? jobTitle;
  String? company;
  String? school;
  String? city;
  double? distanceKm;
  bool isVerified;
  bool isOnline;

  /// Own profile only: which of [photos] is the verified selfie
  String? verifiedPhoto;

  UserProfileModel({
    this.id,
    this.name,
    this.dateOfBirth,
    this.gender,
    this.showMe,
    List<String>? photos,
    this.bio,
    List<String>? interests,
    this.jobTitle,
    this.company,
    this.school,
    this.city,
    this.distanceKm,
    this.isVerified = false,
    this.isOnline = false,
    this.verifiedPhoto,
  })  : photos = photos ?? [],
        interests = interests ?? [];

  int get age => calculateAge(dateOfBirth);

  /// The verified selfie is still one of the photos
  bool get hasVerifiedPhoto =>
      verifiedPhoto != null && photos.contains(verifiedPhoto);

  String? get mainPhoto => photos.isNotEmpty ? photos.first : null;

  String get firstName => (name ?? '').split(' ').first;

  String get workLine {
    if ((jobTitle ?? '').isNotEmpty && (company ?? '').isNotEmpty) {
      return '$jobTitle at $company';
    }
    return jobTitle ?? company ?? '';
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'],
      name: json['name'],
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.tryParse(json['date_of_birth'])
          : null,
      gender: json['gender'] != null
          ? GenderExtension.fromApi(json['gender'])
          : null,
      showMe:
          json['show_me'] != null ? ShowMeExtension.fromApi(json['show_me']) : null,
      photos: (json['photos'] as List?)?.map((e) => e.toString()).toList(),
      bio: json['bio'],
      interests:
          (json['interests'] as List?)?.map((e) => e.toString()).toList(),
      jobTitle: json['job_title'],
      company: json['company'],
      school: json['school'],
      city: json['city'],
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      isVerified: json['is_verified'] ?? false,
      isOnline: json['is_online'] ?? false,
      verifiedPhoto: json['verified_photo'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date_of_birth': dateOfBirth?.toIso8601String(),
        'gender': gender?.apiValue,
        'show_me': showMe?.name,
        'photos': photos,
        'bio': bio,
        'interests': interests,
        'job_title': jobTitle,
        'company': company,
        'school': school,
        'city': city,
        'distance_km': distanceKm,
        'is_verified': isVerified,
        'is_online': isOnline,
        'verified_photo': verifiedPhoto,
      };

  UserProfileModel copy() => UserProfileModel.fromJson(toJson());
}
