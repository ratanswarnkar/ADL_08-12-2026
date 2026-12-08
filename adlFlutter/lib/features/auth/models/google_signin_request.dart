class GoogleSignInRequest {
  final String email;

  GoogleSignInRequest({
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }
}

