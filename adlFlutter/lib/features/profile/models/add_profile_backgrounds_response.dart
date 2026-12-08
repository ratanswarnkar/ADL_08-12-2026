/// Response model for Add Profile Backgrounds API
class AddProfileBackgroundsResponse {
  final bool status;
  final String message;
  final Map<String, dynamic>? data;

  const AddProfileBackgroundsResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory AddProfileBackgroundsResponse.fromJson(Map<String, dynamic> json) {
    return AddProfileBackgroundsResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        if (data != null) 'data': data,
      };
}
