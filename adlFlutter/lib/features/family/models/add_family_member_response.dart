/// Response model for Add Family Member API
class AddFamilyMemberResponse {
  final bool status;
  final String message;

  const AddFamilyMemberResponse({
    required this.status,
    required this.message,
  });

  factory AddFamilyMemberResponse.fromJson(Map<String, dynamic> json) {
    return AddFamilyMemberResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
      };
}
