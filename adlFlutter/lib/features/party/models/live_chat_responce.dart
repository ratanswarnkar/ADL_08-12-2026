class LiveChatMessage {
  final String userId;
  final String userName;
  final String? userImage;
  final String message;
  final String type;
  final DateTime timestamp;

  LiveChatMessage({
    required this.userId,
    required this.userName,
    this.userImage,
    required this.message,
    this.type = 'text',
    required this.timestamp,
  });

  factory LiveChatMessage.fromJson(Map<String, dynamic> json) {
    var userName = json['userName']?.toString() ?? 'User';
    String? userImage = json['userImage'] as String?;
    final ud = json['userdetails'];
    if (ud is Map) {
      userName = ud['name']?.toString() ?? userName;
      final av = ud['avatar_url'] ?? ud['image'];
      if (av != null) userImage = av.toString();
    }
    return LiveChatMessage(
      userId: json['userId']?.toString() ?? '',
      userName: userName,
      userImage: userImage,
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'text',
      timestamp: DateTime.now(),
    );
  }
}
