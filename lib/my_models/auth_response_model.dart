class AuthResponseModel {
  bool? success;
  String? message;
  AuthModel? user;

  AuthResponseModel({this.success, this.message, this.user});

  AuthResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    user = json['data'] != null ? AuthModel.fromJson(json['data']) : null;
  }
}

class AuthModel {
  String? id;
  String? phone;
  String? email;
  String? accessToken;
  String? refreshToken;
  bool? isOnboarded;

  AuthModel(
      {this.id,
      this.phone,
      this.email,
      this.accessToken,
      this.refreshToken,
      this.isOnboarded});

  bool get isLoggedIn => id?.isNotEmpty == true;

  AuthModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    phone = json['phone'];
    email = json['email'];
    accessToken = json['access_token'];
    refreshToken = json['refresh_token'];
    isOnboarded = json['is_onboarded'];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'email': email,
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'is_onboarded': isOnboarded,
      };

  AuthModel copyWith({bool? isOnboarded}) => AuthModel(
        id: id,
        phone: phone,
        email: email,
        accessToken: accessToken,
        refreshToken: refreshToken,
        isOnboarded: isOnboarded ?? this.isOnboarded,
      );
}
