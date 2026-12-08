import 'user_data.dart';

class RegisterResponse {
  final bool status;
  final String message;
  final String? accessToken;
  final String? tokenType;
  final UserData? data;

  RegisterResponse({
    required this.status,
    required this.message,
    this.accessToken,
    this.tokenType,
    this.data,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      accessToken: json['access_token'] as String?,
      tokenType: json['token_type'] as String?,
      data: json['data'] != null
          ? UserData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

