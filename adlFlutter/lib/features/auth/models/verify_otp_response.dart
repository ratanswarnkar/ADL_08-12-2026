import 'user_data.dart';

class VerifyOtpResponse {
  final bool status;
  final bool? register; // true if user exists, false if not found
  final String message;
  final String? accessToken;
  final String? tokenType;
  final UserData? data;

  VerifyOtpResponse({
    required this.status,
    this.register,
    required this.message,
    this.accessToken,
    this.tokenType,
    this.data,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      status: json['status'] as bool? ?? false,
      register: json['register'] as bool?,
      message: json['message'] as String? ?? '',
      accessToken: json['access_token'] as String?,
      tokenType: json['token_type'] as String?,
      data: json['data'] != null
          ? UserData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  bool get userExists => register == true;
  bool get userNotFound => register == false;
}

