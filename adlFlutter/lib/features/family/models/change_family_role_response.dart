/// Response model for POST /api/family/change-role
class ChangeFamilyRoleResponse {
  final bool status;
  final String message;

  const ChangeFamilyRoleResponse({
    required this.status,
    required this.message,
  });

  factory ChangeFamilyRoleResponse.fromJson(Map<String, dynamic> json) {
    return ChangeFamilyRoleResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
      };
}
