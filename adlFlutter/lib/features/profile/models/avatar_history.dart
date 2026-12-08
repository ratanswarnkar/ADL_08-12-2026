enum AvatarType {
  preset('preset'),
  uploaded('uploaded'),
  gif('gif');

  const AvatarType(this.value);
  final String value;

  factory AvatarType.fromString(String value) {
    return AvatarType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AvatarType.preset,
    );
  }
}

class AvatarHistory {
  const AvatarHistory({
    required this.id,
    required this.userId,
    required this.avatarUrl,
    required this.avatarType,
    required this.createdAt,
    required this.isActive,
  });

  final int id;
  final int userId;
  final String avatarUrl;
  final AvatarType avatarType;
  final DateTime createdAt;
  final bool isActive;

  factory AvatarHistory.fromJson(Map<String, dynamic> json) {
    return AvatarHistory(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      avatarUrl: json['avatar_url'] as String? ?? '',
      avatarType: AvatarType.fromString(json['avatar_type'] as String? ?? 'preset'),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      isActive: (json['is_active'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'avatar_url': avatarUrl,
      'avatar_type': avatarType.value,
      'created_at': createdAt.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  AvatarHistory copyWith({
    int? id,
    int? userId,
    String? avatarUrl,
    AvatarType? avatarType,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return AvatarHistory(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarType: avatarType ?? this.avatarType,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
