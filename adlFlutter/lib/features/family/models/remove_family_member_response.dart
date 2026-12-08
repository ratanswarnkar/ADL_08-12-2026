/// Response model for POST /api/family-remove-member
class RemoveFamilyMemberResponse {
  final bool status;
  final String message;

  const RemoveFamilyMemberResponse({
    required this.status,
    required this.message,
  });

  factory RemoveFamilyMemberResponse.fromJson(Map<String, dynamic> json) {
    return RemoveFamilyMemberResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
      };
}
