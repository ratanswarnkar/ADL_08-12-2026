class VerifyOtpRequest {
  final String mobile;
  final String otp;
  final String? fcmToken;

  VerifyOtpRequest({
    required this.mobile,
    required this.otp,
    this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'otp': otp,
      if (fcmToken != null && fcmToken!.isNotEmpty) 'fcm_token': fcmToken,
    };
  }
}

