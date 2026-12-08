
import 'dart:convert';

import 'package:grandMastii/features/party/models/room_lock_json.dart';

/// Model for user's room data from profile API
/// Matches the structure returned in the "my_room" field
class MyRoom {
  final int id;
  final String roomCode;
  final String title;
  final int themeId;
  final int roomType;
  final String roomTopicId;
  final int hostId;
  final int maxUsers;
  final String language;
  final bool isLocked;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? endedAt;
  final String? roomAvatarImg;
  final bool? isGroupChatEnabled;
  final bool isQueueMode;
  final String? roomPassword;

  const MyRoom({
    required this.id,
    required this.roomCode,
    required this.title,
    required this.themeId,
    required this.roomType,
    required this.roomTopicId,
    required this.hostId,
    required this.maxUsers,
    required this.language,
    required this.isLocked,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.endedAt,
    this.roomAvatarImg,
    this.isGroupChatEnabled,
    required this.isQueueMode,
    this.roomPassword,
  });

  factory MyRoom.fromJson(Map<String, dynamic> json) {
    return MyRoom(
      id: json['id'] as int,
      roomCode: json['room_code'] as String,
      title: json['title'] as String,
      themeId: json['themeId'] as int? ?? json['theme_id'] as int? ?? 1,
      roomType: json['roomType'] as int? ?? json['room_type'] as int? ?? 1,
      roomTopicId: json['roomTopicId'] as String? ??
          json['room_topic_id'] as String? ??
          'chat',
      hostId: json['host_id'] as int,
      maxUsers: json['max_users'] as int? ?? 10,
      language: json['language'] as String? ?? 'en',
      isLocked: parseRoomIsLocked(json),
      status: json['status'] as String? ?? 'ended',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      roomAvatarImg: json['room_avtar_img'] as String?,
      isGroupChatEnabled: json['is_grp_chat_allowed'] != null
          ? (json['is_grp_chat_allowed'] as int? ?? 0) != 0
          : null,
      isQueueMode: (json['is_queue_mode'] as int? ?? 0) == 1,
      roomPassword: parseRoomPassword(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_code': roomCode,
      'title': title,
      'themeId': themeId,
      'roomType': roomType,
      'roomTopicId': roomTopicId,
      'host_id': hostId,
      'max_users': maxUsers,
      'language': language,
      'is_locked': isLocked ? 1 : 0,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'room_avtar_img': roomAvatarImg,
      if (isGroupChatEnabled != null)
        'is_grp_chat_allowed': (isGroupChatEnabled == true) ? 1 : 0,
      'is_queue_mode': isQueueMode ? 1 : 0,
      'room_password': roomPassword,
    };
  }

  /// Convert to JSON string for database storage
  String toJsonString() {
    return jsonEncode(toJson());
  }

  /// Create from JSON string (for database retrieval)
  factory MyRoom.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return MyRoom.fromJson(json);
  }

  bool get isLive => status == 'live';
  bool get isEnded => status == 'ended';
}
