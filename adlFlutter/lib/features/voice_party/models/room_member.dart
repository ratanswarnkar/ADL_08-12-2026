class RoomMember {
  final int id;
  final int roomId;
  final int userId;
  final String role;
  final bool isOnMic;
  final int? micPosition;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final bool isKicked;
  final bool isBanned;
  final bool isQueued;
  final String name;
  final String? avatarUrl;

  const RoomMember({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.role,
    required this.isOnMic,
    this.micPosition,
    required this.joinedAt,
    this.leftAt,
    required this.isKicked,
    required this.isBanned,
    this.isQueued = false,
    required this.name,
    this.avatarUrl,
  });

  /// Parse is_queu field which can be bool, int, or string
  static bool _parseIsQueued(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  factory RoomMember.fromJson(Map<String, dynamic> json) {
    return RoomMember(
      id: json['id'] as int,
      roomId: json['room_id'] as int,
      userId: json['user_id'] as int,
      role: json['role'] as String? ?? 'listener',
      isOnMic: (json['is_on_mic'] as int? ?? 0) == 1,
      micPosition: json['mic_position'] as int?,
      joinedAt: DateTime.parse(json['joined_at'] as String),
      leftAt: json['left_at'] != null
          ? DateTime.parse(json['left_at'] as String)
          : null,
      isKicked: (json['is_kicked'] as int? ?? 0) == 1,
      isBanned: (json['is_banned'] as int? ?? 0) == 1,
      isQueued: _parseIsQueued(json['is_queu']),
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'user_id': userId,
      'role': role,
      'is_on_mic': isOnMic ? 1 : 0,
      'mic_position': micPosition,
      'joined_at': joinedAt.toIso8601String(),
      'left_at': leftAt?.toIso8601String(),
      'is_kicked': isKicked ? 1 : 0,
      'is_banned': isBanned ? 1 : 0,
      'is_queu': isQueued ? 1 : 0,
      'name': name,
      'avatar_url': avatarUrl,
    };
  }

  RoomMember copyWith({
    int? id,
    int? roomId,
    int? userId,
    String? role,
    bool? isOnMic,
    int? micPosition,
    DateTime? joinedAt,
    DateTime? leftAt,
    bool? isKicked,
    bool? isBanned,
    bool? isQueued,
    String? name,
    String? avatarUrl,
  }) {
    return RoomMember(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      isOnMic: isOnMic ?? this.isOnMic,
      micPosition: micPosition ?? this.micPosition,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
      isKicked: isKicked ?? this.isKicked,
      isBanned: isBanned ?? this.isBanned,
      isQueued: isQueued ?? this.isQueued,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

