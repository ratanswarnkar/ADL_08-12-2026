class Avatar {
  final int id;
  final String avatarUrl;
  final String type; // 'male' or 'female'
  final String createdAt;

  Avatar({
    required this.id,
    required this.avatarUrl,
    required this.type,
    required this.createdAt,
  });

  factory Avatar.fromJson(Map<String, dynamic> json) {
    return Avatar(
      id: json['id'] as int,
      avatarUrl: json['avatar_url'] as String? ?? '',
      type: json['type'] as String? ?? 'male', // Default to 'male' for backward compatibility
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'avatar_url': avatarUrl,
      'type': type,
      'created_at': createdAt,
    };
  }
}

