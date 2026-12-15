import 'package:love_loop/my_models/chat_message_model.dart';
import 'package:love_loop/my_models/user_profile_model.dart';

class MatchModel {
  String? id;
  UserProfileModel? user;
  DateTime? matchedAt;
  ChatMessageModel? lastMessage;
  int unreadCount;

  /// true if this match was created through a ₹50 pay-per-match unlock
  bool viaPayment;

  MatchModel({
    this.id,
    this.user,
    this.matchedAt,
    this.lastMessage,
    this.unreadCount = 0,
    this.viaPayment = false,
  });

  bool get hasConversation => lastMessage != null;

  factory MatchModel.fromJson(Map<String, dynamic> json) => MatchModel(
        id: json['id'],
        user: json['user'] != null
            ? UserProfileModel.fromJson(json['user'])
            : null,
        matchedAt: json['matched_at'] != null
            ? DateTime.tryParse(json['matched_at'])
            : null,
        lastMessage: json['last_message'] != null
            ? ChatMessageModel.fromJson(json['last_message'])
            : null,
        unreadCount: json['unread_count'] ?? 0,
        viaPayment: json['via_payment'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user': user?.toJson(),
        'matched_at': matchedAt?.toIso8601String(),
        'last_message': lastMessage?.toJson(),
        'unread_count': unreadCount,
        'via_payment': viaPayment,
      };
}
