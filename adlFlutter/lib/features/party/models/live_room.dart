import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/party/models/room_lock_json.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';

class LiveRoom {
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
  final HomePostUser host;
  final String? roomAvtarImg;
  final bool? isGroupChatEnabled;
  final bool isQueueMode;
  final String? roomPassword;

  final List<RoomMember>? members;
  final Map<int, bool>? lockedPositions;

  const LiveRoom({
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
    required this.host,
    this.endedAt,
    this.roomAvtarImg,
    this.isGroupChatEnabled,
    required this.isQueueMode,
    this.roomPassword,

    this.members,
    this.lockedPositions,
  });

  factory LiveRoom.fromJson(Map<String, dynamic> json) {
    // Parse members if available
    List<RoomMember>? parsedMembers;
    if (json['members'] != null && json['members'] is List) {
      parsedMembers = (json['members'] as List<dynamic>).map((m) {
        return RoomMember.fromJson(m as Map<String, dynamic>);
      }).toList();
    }

    // Parse locked_positions if available: {"4": true} -> {4: true}
    Map<int, bool>? parsedLockedPositions;
    if (json['locked_positions'] != null && json['locked_positions'] is Map) {
      parsedLockedPositions = {};
      (json['locked_positions'] as Map<String, dynamic>).forEach((key, value) {
        final position = int.tryParse(key);
        if (position != null && value is bool) {
          parsedLockedPositions![position] = value;
        }
      });
      if (parsedLockedPositions.isEmpty) {
        parsedLockedPositions = null;
      }
    }

    return LiveRoom(
      id: json['id'] as int? ?? 0,
      roomCode: json['room_code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      themeId: json['themeId'] as int? ?? json['theme_id'] as int? ?? 1,
      roomType: json['roomType'] as int? ?? json['room_type'] as int? ?? 1,
      roomTopicId:
          json['roomTopicId'] as String? ??
          json['room_topic_id'] as String? ??
          'chat',
      hostId: json['host_id'] as int? ?? 0,
      maxUsers: json['max_users'] as int? ?? 10,
      language: json['language'] as String? ?? 'en',
      isLocked: parseRoomIsLocked(json),
      status: json['status'] as String? ?? 'live',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      host: HomePostUser.fromJson(json),
      isGroupChatEnabled: json['is_grp_chat_allowed'] != null
          ? (json['is_grp_chat_allowed'] as int? ?? 0) != 0
          : null,
      isQueueMode: (json['is_queue_mode'] as int? ?? 0) == 1,
      roomPassword: parseRoomPassword(json),
      roomAvtarImg: json['room_avtar_img'] as String?,

      members: parsedMembers,
      lockedPositions: parsedLockedPositions,
    );
  }

  Map<String, dynamic> toJson() {
    // Convert locked_positions from {4: true} -> {"4": true} for JSON serialization
    Map<String, bool>? lockedPositionsJson;
    if (lockedPositions != null && lockedPositions!.isNotEmpty) {
      lockedPositionsJson = {};
      lockedPositions!.forEach((position, isLocked) {
        lockedPositionsJson![position.toString()] = isLocked;
      });
    }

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
      'user_id': host.id,
      'user_name': host.name,
      'avatar_url': host.avatarUrl,
      if (roomAvtarImg != null) 'room_avtar_img': roomAvtarImg,
      if (isGroupChatEnabled != null)
        'is_grp_chat_allowed': (isGroupChatEnabled == true) ? 1 : 0,
      'is_queue_mode': isQueueMode ? 1 : 0,
      'room_password': roomPassword,

      // Include members and locked_positions for database persistence
      if (members != null && members!.isNotEmpty)
        'members': members!.map((m) => m.toJson()).toList(),
      if (lockedPositionsJson != null && lockedPositionsJson.isNotEmpty)
        'locked_positions': lockedPositionsJson,
    };
  }

  LiveRoom copyWith({
    int? id,
    String? roomCode,
    String? title,
    int? themeId,
    int? roomType,
    String? roomTopicId,
    int? hostId,
    int? maxUsers,
    String? language,
    bool? isLocked,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? endedAt,
    HomePostUser? host,
    String? roomAvtarImg,
    bool? isGroupChatEnabled,
    bool? isQueueMode,
    String? roomPassword,
    List<RoomMember>? members,
    Map<int, bool>? lockedPositions,
  }) {
    return LiveRoom(
      id: id ?? this.id,
      roomCode: roomCode ?? this.roomCode,
      title: title ?? this.title,
      themeId: themeId ?? this.themeId,
      roomType: roomType ?? this.roomType,
      roomTopicId: roomTopicId ?? this.roomTopicId,
      hostId: hostId ?? this.hostId,
      maxUsers: maxUsers ?? this.maxUsers,
      language: language ?? this.language,
      isLocked: isLocked ?? this.isLocked,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      endedAt: endedAt ?? this.endedAt,
      host: host ?? this.host,
      roomAvtarImg: roomAvtarImg ?? this.roomAvtarImg,
      isGroupChatEnabled: isGroupChatEnabled ?? this.isGroupChatEnabled,
      isQueueMode: isQueueMode ?? this.isQueueMode,

      roomPassword: roomPassword ?? this.roomPassword,
      members: members ?? this.members,
      lockedPositions: lockedPositions ?? this.lockedPositions,
    );
  }

  /// Get active members (not left the room)
  List<RoomMember> get activeMembers {
    if (members == null) return [];
    return members!.where((member) => member.leftAt == null).toList();
  }

  /// Get members on seats (have mic position)
  List<RoomMember> get membersOnSeats {
    return activeMembers.where((member) => member.micPosition != null).toList()
      ..sort((a, b) => (a.micPosition ?? 999).compareTo(b.micPosition ?? 999));
  }

  bool get isLive => status == 'live';
  bool get isEnded => status == 'ended';
}

/// Unified model for room state data (room + members + locked_positions)
/// Used for both join room response and active/new room events
class RoomStateData {
  final Map<String, dynamic>? room;
  final List<dynamic>? members;
  final Map<String, dynamic>? lockedPositions;

  const RoomStateData({this.room, this.members, this.lockedPositions});

  factory RoomStateData.fromJson(Map<String, dynamic> json) {
    return RoomStateData(
      room: json['room'] as Map<String, dynamic>?,
      members: json['members'] as List<dynamic>?,
      lockedPositions: json['locked_positions'] as Map<String, dynamic>?,
    );
  }

  /// Convert to LiveRoom with members and locked positions
  LiveRoom toLiveRoom() {
    if (room == null) {
      throw ArgumentError('Room data is required');
    }

    // Parse members if available
    final List<RoomMember>? parsedMembers = members?.map((m) {
      return RoomMember.fromJson(m as Map<String, dynamic>);
    }).toList();

    // Parse locked_positions: {"4": true} -> {4: true}
    final Map<int, bool> parsedLockedPositions = {};
    if (lockedPositions != null) {
      lockedPositions!.forEach((key, value) {
        final position = int.tryParse(key);
        if (position != null && value is bool) {
          parsedLockedPositions[position] = value;
        }
      });
    }

    // Create LiveRoom from room data
    final liveRoom = LiveRoom.fromJson(room!);

    // Return LiveRoom with members and locked positions
    return liveRoom.copyWith(
      members: parsedMembers,
      lockedPositions: parsedLockedPositions.isNotEmpty
          ? parsedLockedPositions
          : null,
    );
  }
}

class LiveRoomsResponse {
  final bool status;
  final List<LiveRoom> rooms;

  const LiveRoomsResponse({required this.status, required this.rooms});

  factory LiveRoomsResponse.fromJson(Map<String, dynamic> json) {
    final roomsData = json['rooms'];

    if (roomsData == null) {
      return LiveRoomsResponse(
        status: json['status'] as bool? ?? false,
        rooms: [],
      );
    }

    List<LiveRoom> parsedRooms = [];

    // Handle both single room object and array of rooms
    if (roomsData is Map<String, dynamic>) {
      // Single room object: {room: {...}, members: [...], locked_positions: {...}}
      // Check if it's the new format (has 'room' key)
      if (roomsData.containsKey('room') && roomsData['room'] is Map) {
        // New format: parse as RoomStateData
        final roomStateData = RoomStateData.fromJson(roomsData);
        parsedRooms = [roomStateData.toLiveRoom()];
      } else {
        // Old format: parse directly as LiveRoom
        parsedRooms = [LiveRoom.fromJson(roomsData)];
      }
    } else if (roomsData is List<dynamic>) {
      // Array of rooms - parse each room
      parsedRooms = roomsData.map((roomData) {
        if (roomData is Map<String, dynamic>) {
          // Check if it's the new format (has 'room' key)
          if (roomData.containsKey('room') && roomData['room'] is Map) {
            // New format: parse as RoomStateData
            final roomStateData = RoomStateData.fromJson(roomData);
            return roomStateData.toLiveRoom();
          } else {
            // Old format: parse directly as LiveRoom
            return LiveRoom.fromJson(roomData);
          }
        }
        throw ArgumentError('Invalid room data format');
      }).toList();
    } else {
      // Unknown format
      return LiveRoomsResponse(
        status: json['status'] as bool? ?? false,
        rooms: [],
      );
    }

    return LiveRoomsResponse(
      status: json['status'] as bool? ?? false,
      rooms: parsedRooms,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'rooms': rooms.map((room) => room.toJson()).toList(),
    };
  }
}
