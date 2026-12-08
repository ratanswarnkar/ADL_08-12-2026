class LoginRequest {
  final String mobile;
  final String password;
  final String? fcmToken;

  LoginRequest({required this.mobile, required this.password, this.fcmToken});

  Map<String, dynamic> toJson() {
    return {
      "mobile": mobile,
      "password": password,
      if (fcmToken != null) "fcm_token": fcmToken,
    };
  }
}
