/// Response model for Quit Family API
class QuitFamilyResponse {
  final bool status;
  final String message;

  const QuitFamilyResponse({
    required this.status,
    required this.message,
  });

  factory QuitFamilyResponse.fromJson(Map<String, dynamic> json) {
    return QuitFamilyResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
      };
}
