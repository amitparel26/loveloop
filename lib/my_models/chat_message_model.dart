import 'package:love_loop/constants/enum_constants.dart';

class ChatMessageModel {
  String? id;
  String? matchId;
  String? senderId;
  String? text;
  DateTime? sentAt;
  MessageStatus status;

  ChatMessageModel({
    this.id,
    this.matchId,
    this.senderId,
    this.text,
    this.sentAt,
    this.status = MessageStatus.sent,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: json['id'],
        matchId: json['match_id'],
        senderId: json['sender_id'],
        text: json['text'],
        sentAt:
            json['sent_at'] != null ? DateTime.tryParse(json['sent_at']) : null,
        status: MessageStatus.values.firstWhere(
            (s) => s.name == json['status'],
            orElse: () => MessageStatus.sent),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'match_id': matchId,
        'sender_id': senderId,
        'text': text,
        'sent_at': sentAt?.toIso8601String(),
        'status': status.name,
      };
}
