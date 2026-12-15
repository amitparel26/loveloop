import 'package:love_loop/my_models/user_profile_model.dart';

/// Someone who liked the current user (shown in the "Likes You" tab).
class LikeModel {
  String? id;
  UserProfileModel? fromUser;
  bool isSuperLike;
  DateTime? createdAt;

  /// true once the current user has paid ₹50 (pay-per-match) or is premium
  bool isUnlocked;

  LikeModel({
    this.id,
    this.fromUser,
    this.isSuperLike = false,
    this.createdAt,
    this.isUnlocked = false,
  });

  factory LikeModel.fromJson(Map<String, dynamic> json) => LikeModel(
        id: json['id'],
        fromUser: json['from_user'] != null
            ? UserProfileModel.fromJson(json['from_user'])
            : null,
        isSuperLike: json['is_super_like'] ?? false,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'])
            : null,
        isUnlocked: json['is_unlocked'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'from_user': fromUser?.toJson(),
        'is_super_like': isSuperLike,
        'created_at': createdAt?.toIso8601String(),
        'is_unlocked': isUnlocked,
      };
}
