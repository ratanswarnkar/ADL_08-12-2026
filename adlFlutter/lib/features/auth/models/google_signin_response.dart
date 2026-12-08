import 'register_response.dart';
import 'user_data.dart';

class GoogleSignInResponse {
  final bool status;
  final String message;
  final bool? register; // true if user exists, false if not found
  final String? accessToken;
  final String? tokenType;
  final UserData? data;

  GoogleSignInResponse({
    required this.status,
    required this.message,
    this.register,
    this.accessToken,
    this.tokenType,
    this.data,
  });

  factory GoogleSignInResponse.fromJson(Map<String, dynamic> json) {
    return GoogleSignInResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      register: json['register'] as bool?,
      accessToken: json['access_token'] as String?,
      tokenType: json['token_type'] as String?,
      data: json['data'] != null
          ? UserData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  bool get userExists => register == true;
  bool get userNotFound => register == false;

  RegisterResponse toRegisterResponse(UserData? updatedUser) {
    return RegisterResponse(
      status: true,
      message: message,
      accessToken: accessToken,
      tokenType: tokenType,
      data: updatedUser ?? data,
    );
  }
}

