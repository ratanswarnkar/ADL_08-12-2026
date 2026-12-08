import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/party/models/room_lock_json.dart';

class UserRoomsResponse {
  final bool status;
  final int count;
  final List<UserRoom> followUs;
  final List<UserRoom> recently;
  final UserRoom? manageRoom;

  const UserRoomsResponse({
    required this.status,
    required this.count,
    required this.followUs,
    required this.recently,
    this.manageRoom,
  });

  factory UserRoomsResponse.fromJson(Map<String, dynamic> json) {
    return UserRoomsResponse(
      status: json['status'] as bool? ?? false,
      count: json['count'] as int? ?? 0,
      followUs: (json['followUs'] as List<dynamic>?)
              ?.map((room) => UserRoom.fromJson(room as Map<String, dynamic>))
              .toList() ??
          [],
      recently: (json['recently'] as List<dynamic>?)
              ?.map((room) => UserRoom.fromJson(room as Map<String, dynamic>))
              .toList() ??
          [],
      manageRoom: json['manageRoom'] != null
          ? UserRoom.fromJson(json['manageRoom'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'count': count,
      'followUs': followUs.map((room) => room.toJson()).toList(),
      'recently': recently.map((room) => room.toJson()).toList(),
      'manageRoom': manageRoom?.toJson(),
    };
  }
}

class UserRoom {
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
  final DateTime? endedAt;
  final DateTime? joinedAt;
  final int? currentRoomType;
  final String hostName;
  final String hostAvatar;
  final String? email;

  const UserRoom({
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
    required this.hostName,
    required this.hostAvatar,
    this.endedAt,
    this.joinedAt,
    this.currentRoomType,
    this.email,
  });

  factory UserRoom.fromJson(Map<String, dynamic> json) {
    return UserRoom(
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
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      joinedAt: json['joined_at'] != null
          ? DateTime.parse(json['joined_at'] as String)
          : null,
      currentRoomType: json['current_room_type'] as int?,
      hostName: json['host_name'] as String,
      hostAvatar: json['host_avatar'] as String,
      email: json['email'] as String?,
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
      'ended_at': endedAt?.toIso8601String(),
      'joined_at': joinedAt?.toIso8601String(),
      'current_room_type': currentRoomType,
      'host_name': hostName,
      'host_avatar': hostAvatar,
      'email': email,
    };
  }

  // Helper getters
  bool get isLive => status == 'live';
  bool get isEnded => status == 'ended';

  // Convert to HomePostUser for compatibility with existing UI
  HomePostUser get host => HomePostUser(
        id: hostId,
        name: hostName,
        avatarUrl: hostAvatar,
      );
}
