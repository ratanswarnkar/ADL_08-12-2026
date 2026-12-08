class BlockedUser {
  final int id;
  final int roomId;
  final int userId;
  final int blockedBy;
  final DateTime createdAt;
  final String name;
  final String? avatarUrl;
  final int onlineStatus;

  const BlockedUser({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.blockedBy,
    required this.createdAt,
    required this.name,
    this.avatarUrl,
    required this.onlineStatus,
  });

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      id: _asInt(json['id']),
      roomId: _asInt(json['room_id'] ?? json['roomId']),
      userId: _asInt(json['user_id'] ?? json['userId']),
      blockedBy: _asInt(json['blocked_by'] ?? json['blockedBy']),
      createdAt: _asDateTime(json['created_at'] ?? json['createdAt']),
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? json['avatarUrl'] as String?,
      onlineStatus: _asInt(json['online_status'] ?? json['onlineStatus']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'user_id': userId,
      'blocked_by': blockedBy,
      'created_at': createdAt.toIso8601String(),
      'name': name,
      'avatar_url': avatarUrl,
      'online_status': onlineStatus,
    };
  }

  BlockedUser copyWith({
    int? id,
    int? roomId,
    int? userId,
    int? blockedBy,
    DateTime? createdAt,
    String? name,
    String? avatarUrl,
    int? onlineStatus,
  }) {
    return BlockedUser(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      userId: userId ?? this.userId,
      blockedBy: blockedBy ?? this.blockedBy,
      createdAt: createdAt ?? this.createdAt,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      onlineStatus: onlineStatus ?? this.onlineStatus,
    );
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static DateTime _asDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    if (value is num) {
      final n = value.toInt();
      if (n > 100000000000) {
        return DateTime.fromMillisecondsSinceEpoch(n);
      }
      return DateTime.fromMillisecondsSinceEpoch(n * 1000);
    }
    return DateTime.now();
  }
}
