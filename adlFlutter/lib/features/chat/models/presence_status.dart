/// User presence status for online/offline tracking
enum PresenceStatus {
  /// User is online and active
  online,
  
  /// User is offline
  offline,
  
  /// User is away (inactive for a period)
  away,
  
  /// User is typing
  typing,
  
  /// User is in a call
  inCall,
}

extension PresenceStatusExtension on PresenceStatus {
  String get value {
    switch (this) {
      case PresenceStatus.online:
        return 'online';
      case PresenceStatus.offline:
        return 'offline';
      case PresenceStatus.away:
        return 'away';
      case PresenceStatus.typing:
        return 'typing';
      case PresenceStatus.inCall:
        return 'in_call';
    }
  }

  static PresenceStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'online':
        return PresenceStatus.online;
      case 'offline':
        return PresenceStatus.offline;
      case 'away':
        return PresenceStatus.away;
      case 'typing':
        return PresenceStatus.typing;
      case 'in_call':
        return PresenceStatus.inCall;
      default:
        return PresenceStatus.offline;
    }
  }
}

/// Represents user presence information
class UserPresence {
  final int userId;
  final PresenceStatus status;
  final DateTime? lastSeenAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  UserPresence({
    required this.userId,
    required this.status,
    this.lastSeenAt,
    required this.updatedAt,
    this.metadata,
  });

  factory UserPresence.fromJson(Map<String, dynamic> json) {
    return UserPresence(
      userId: (json['user_id'] ?? json['userId']) as int,
      status: PresenceStatusExtension.fromString(
        json['status'] as String? ?? 'offline',
      ),
      lastSeenAt: json['last_seen'] != null
          ? DateTime.parse(json['last_seen'] as String)
          : json['last_seen_at'] != null
              ? DateTime.parse(json['last_seen_at'] as String)
              : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : json['timestamp'] != null
              ? DateTime.parse(json['timestamp'] as String)
              : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'status': status.value,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt!.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (metadata != null) 'metadata': metadata,
    };
  }

  UserPresence copyWith({
    int? userId,
    PresenceStatus? status,
    DateTime? lastSeenAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return UserPresence(
      userId: userId ?? this.userId,
      status: status ?? this.status,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isOnline => status == PresenceStatus.online;
  bool get isOffline => status == PresenceStatus.offline;
  bool get isTyping => status == PresenceStatus.typing;
}
