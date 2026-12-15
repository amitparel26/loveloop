import 'package:love_loop/constants/enum_constants.dart';

class PaymentResultModel {
  PaymentStatus status;
  String? transactionId;
  String? message;

  PaymentResultModel({required this.status, this.transactionId, this.message});

  bool get isSuccess => status == PaymentStatus.success;
}

/// Response of swipe API
class SwipeResultModel {
  SwipeResultStatus status;
  String? matchId;
  String? message;

  SwipeResultModel({required this.status, this.matchId, this.message});

  factory SwipeResultModel.fromJson(Map<String, dynamic> json) =>
      SwipeResultModel(
        status: json['is_match'] == true
            ? SwipeResultStatus.matched
            : SwipeResultStatus.saved,
        matchId: json['match_id'],
        message: json['message'],
      );
}
