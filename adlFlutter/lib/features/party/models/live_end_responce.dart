class LiveEndResponse {
  final int status;
  final String message;

  LiveEndResponse({required this.status, required this.message});

  factory LiveEndResponse.fromJson(Map<String, dynamic> json) {
    return LiveEndResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
    );
  }
}
