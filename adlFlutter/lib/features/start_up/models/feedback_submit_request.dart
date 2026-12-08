class FeedbackSubmitRequest {
  final int userId;
  final String type;
  final String message;

  const FeedbackSubmitRequest({
    required this.userId,
    required this.type,
    required this.message,
  });

  Map<String, dynamic> toJson() {
    return {'user_id': userId, 'type': type, 'message': message.trim()};
  }
}
