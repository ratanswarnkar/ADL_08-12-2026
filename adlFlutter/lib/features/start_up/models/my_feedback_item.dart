class MyFeedbackItem {
  final int id;
  final int userId;
  final String type;
  final String message;
  final String? image;
  final String? adminReply;
  final String status;
  final String createdAt;
  final String updatedAt;

  const MyFeedbackItem({
    required this.id,
    required this.userId,
    required this.type,
    required this.message,
    required this.image,
    required this.adminReply,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MyFeedbackItem.fromJson(Map<String, dynamic> json) {
    return MyFeedbackItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      type: (json['type'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      image: json['image']?.toString(),
      adminReply: json['admin_reply']?.toString(),
      status: (json['status'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? '').toString(),
    );
  }
}
