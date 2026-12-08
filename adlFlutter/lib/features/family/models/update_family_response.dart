/// Response model for Family Update API
class UpdateFamilyResponse {
  final bool status;
  final String message;

  const UpdateFamilyResponse({
    required this.status,
    required this.message,
  });

  factory UpdateFamilyResponse.fromJson(Map<String, dynamic> json) {
    return UpdateFamilyResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
    };
  }
}

