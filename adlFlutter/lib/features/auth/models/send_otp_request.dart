class SendOtpRequest {
  final String mobile;

  SendOtpRequest({
    required this.mobile,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
    };
  }
}

