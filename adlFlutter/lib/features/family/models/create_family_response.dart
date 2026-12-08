/// Response model for Create Family API
class CreateFamilyResponse {
  final bool status;
  final String message;
  final int familyId;

  const CreateFamilyResponse({
    required this.status,
    required this.message,
    required this.familyId,
  });

  factory CreateFamilyResponse.fromJson(Map<String, dynamic> json) {
    return CreateFamilyResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      familyId: _parseInt(json['family_id'], 0),
    );
  }

  static int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'family_id': familyId,
    };
  }
}
