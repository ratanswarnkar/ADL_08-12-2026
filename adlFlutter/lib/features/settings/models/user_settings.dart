class UserSettings {
  final int id;
  final int userId;
  final bool matchSwitch;
  final bool preventFollowingRoom;
  final String whoCanChatToMe;
  final bool mysteriousVisitor;
  final String pushNotification;
  final bool inAppNotification;
  final String contentLanguage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserSettings({
    required this.id,
    required this.userId,
    this.matchSwitch = true,
    this.preventFollowingRoom = false,
    this.whoCanChatToMe = 'every',
    this.mysteriousVisitor = false,
    this.pushNotification = 'all',
    this.inAppNotification = true,
    this.contentLanguage = 'English',
    this.createdAt,
    this.updatedAt,
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      matchSwitch: _parseBool(json['match_switch'], defaultValue: true),
      preventFollowingRoom:
          _parseBool(json['prevent_following_room'], defaultValue: false),
      whoCanChatToMe: (json['who_can_chat_to_me'] as String?) ?? 'every',
      mysteriousVisitor:
          _parseBool(json['mysterious_visitor'], defaultValue: false),
      pushNotification: (json['push_notification'] as String?) ?? 'all',
      inAppNotification:
          _parseBool(json['in_app_notification'], defaultValue: true),
      contentLanguage: (json['content_language'] as String?) ?? 'English',
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'match_switch': matchSwitch,
      'prevent_following_room': preventFollowingRoom,
      'who_can_chat_to_me': whoCanChatToMe,
      'mysterious_visitor': mysteriousVisitor,
      'push_notification': pushNotification,
      'in_app_notification': inAppNotification,
      'content_language': contentLanguage,
    };
  }

  UserSettings copyWith({
    int? id,
    int? userId,
    bool? matchSwitch,
    bool? preventFollowingRoom,
    String? whoCanChatToMe,
    bool? mysteriousVisitor,
    String? pushNotification,
    bool? inAppNotification,
    String? contentLanguage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      matchSwitch: matchSwitch ?? this.matchSwitch,
      preventFollowingRoom: preventFollowingRoom ?? this.preventFollowingRoom,
      whoCanChatToMe: whoCanChatToMe ?? this.whoCanChatToMe,
      mysteriousVisitor: mysteriousVisitor ?? this.mysteriousVisitor,
      pushNotification: pushNotification ?? this.pushNotification,
      inAppNotification: inAppNotification ?? this.inAppNotification,
      contentLanguage: contentLanguage ?? this.contentLanguage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

bool _parseBool(
  dynamic value, {
  required bool defaultValue,
}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return defaultValue;
}

int _parseInt(dynamic value, {int defaultValue = 0}) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? defaultValue;
  }
  return defaultValue;
}

DateTime? _parseDate(dynamic value) {
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
