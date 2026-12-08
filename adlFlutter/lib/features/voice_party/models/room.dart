// int? _parseTotalCounting(dynamic v) {
//   if (v == null) return null;
//   if (v is int) return v;
//   if (v is num) return v.toInt();
//   return int.tryParse(v.toString());
// }
//
// class Room {
//   final int id;
//   final String roomCode;
//   final String title;
//   final int themeId;
//   final int roomType;
//   final String roomTopicId;
//   final int hostId;
//   final int maxUsers;
//   final String language;
//   final bool isLocked;
//   final String status;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//   final DateTime? endedAt;
//   final String? roomAvatarImg;
//   final String? roomBio;
//   final bool? isGroupChatEnabled;
//   final bool isQueueMode;
//   final String? roomPassword;
//   final bool? isCharisma;
//   final Map<String, dynamic>? gameData;
//
//   /// Total gift counting (diamonds) from room data - when API sends it
//   final int? totalCounting;
//
//   const Room({
//     required this.id,
//     required this.roomCode,
//     required this.title,
//     required this.themeId,
//     required this.roomType,
//     required this.roomTopicId,
//     required this.hostId,
//     required this.maxUsers,
//     required this.language,
//     required this.isLocked,
//     required this.status,
//     required this.createdAt,
//     required this.updatedAt,
//     this.endedAt,
//     this.roomAvatarImg,
//     this.roomBio,
//     this.isGroupChatEnabled,
//     required this.isQueueMode,
//     this.roomPassword,
//     this.isCharisma,
//     this.totalCounting,
//     this.gameData,
//   });
//
//   factory Room.fromJson(Map<String, dynamic> json) {
//     return Room(
//       id: json['id'] as int,
//       roomCode: json['room_code'] as String,
//       title: json['title'] as String,
//       themeId: json['themeId'] as int? ?? json['theme_id'] as int? ?? 1,
//       roomType: json['roomType'] as int? ?? json['room_type'] as int? ?? 1,
//       roomTopicId:
//           json['roomTopicId'] as String? ??
//           json['room_topic_id'] as String? ??
//           'chat',
//       hostId: json['host_id'] as int,
//       maxUsers: json['max_users'] as int? ?? 10,
//       language: json['language'] as String? ?? 'en',
//       isLocked: (json['is_locked'] as int? ?? 0) == 1,
//       status: json['status'] as String? ?? 'live',
//       createdAt: DateTime.parse(json['created_at'] as String),
//       updatedAt: DateTime.parse(json['updated_at'] as String),
//       endedAt: json['ended_at'] != null
//           ? DateTime.parse(json['ended_at'] as String)
//           : null,
//       roomAvatarImg: json['room_avtar_img'] as String?,
//       roomBio:
//           json['room_bio'] as String? ?? json['room_description'] as String?,
//       isGroupChatEnabled: json['is_grp_chat_allowed'] != null
//           ? (json['is_grp_chat_allowed'] as int? ?? 0) != 0
//           : null,
//       isQueueMode: (json['is_queue_mode'] as int? ?? 0) == 1,
//       roomPassword: json['room_password'] as String?,
//       isCharisma: json['is_chrishma'] != null
//           ? (json['is_chrishma'] as int? ?? 0) != 0
//           : null,
//       gameData: json['game_data'] as Map<String, dynamic>?,
//       totalCounting: _parseTotalCounting(
//         json['total_counting'] ?? json['totalCounting'],
//       ),
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'room_code': roomCode,
//       'title': title,
//       'themeId': themeId,
//       'roomType': roomType,
//       'roomTopicId': roomTopicId,
//       'host_id': hostId,
//       'max_users': maxUsers,
//       'language': language,
//       'is_locked': isLocked ? 1 : 0,
//       'status': status,
//       'created_at': createdAt.toIso8601String(),
//       'updated_at': updatedAt.toIso8601String(),
//       'ended_at': endedAt?.toIso8601String(),
//       'room_avtar_img': roomAvatarImg,
//       if (roomBio != null) 'room_bio': roomBio,
//       if (isGroupChatEnabled != null)
//         'is_grp_chat_allowed': (isGroupChatEnabled == true) ? 1 : 0,
//       'is_queue_mode': isQueueMode ? 1 : 0,
//       'room_password': roomPassword,
//       if (isCharisma != null) 'is_chrishma': isCharisma! ? 1 : 0,
//       if (totalCounting != null) 'total_counting': totalCounting,
//       'game_data': gameData,
//     };
//   }
//
//   Room copyWith({
//     int? id,
//     String? roomCode,
//     String? title,
//     int? themeId,
//     int? roomType,
//     String? roomTopicId,
//     int? hostId,
//     int? maxUsers,
//     String? language,
//     bool? isLocked,
//     String? status,
//     DateTime? createdAt,
//     DateTime? updatedAt,
//     DateTime? endedAt,
//     String? roomAvatarImg,
//     String? roomBio,
//     bool? isGroupChatEnabled,
//     bool? isQueueMode,
//     String? roomPassword,
//     bool? isCharisma,
//     int? totalCounting,
//   }) {
//     return Room(
//       id: id ?? this.id,
//       roomCode: roomCode ?? this.roomCode,
//       title: title ?? this.title,
//       themeId: themeId ?? this.themeId,
//       roomType: roomType ?? this.roomType,
//       roomTopicId: roomTopicId ?? this.roomTopicId,
//       hostId: hostId ?? this.hostId,
//       maxUsers: maxUsers ?? this.maxUsers,
//       language: language ?? this.language,
//       isLocked: isLocked ?? this.isLocked,
//       status: status ?? this.status,
//       createdAt: createdAt ?? this.createdAt,
//       updatedAt: updatedAt ?? this.updatedAt,
//       endedAt: endedAt ?? this.endedAt,
//       roomAvatarImg: roomAvatarImg ?? this.roomAvatarImg,
//       roomBio: roomBio ?? this.roomBio,
//       isGroupChatEnabled: isGroupChatEnabled ?? this.isGroupChatEnabled,
//       isQueueMode: isQueueMode ?? this.isQueueMode,
//       roomPassword: roomPassword ?? this.roomPassword,
//       isCharisma: isCharisma ?? this.isCharisma,
//       totalCounting: totalCounting ?? this.totalCounting,
//       gameData: gameData ?? this.gameData,
//     );
//   }
// }

import 'dart:convert'; // 1. Ye import zaroori hai jsonDecode ke liye

import 'package:grandMastii/features/party/models/room_lock_json.dart';

int? _parseTotalCounting(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

class Room {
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
  final String? roomBio;
  final bool? isGroupChatEnabled;
  final bool isQueueMode;
  final String? roomPassword;
  final bool? isCharisma;
  final Map<String, dynamic>? gameData;

  final int? totalCounting;

  const Room({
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
    this.roomBio,
    this.isGroupChatEnabled,
    required this.isQueueMode,
    this.roomPassword,
    this.isCharisma,
    this.totalCounting,
    this.gameData,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    // 2. Safe parsing for gameData
    Map<String, dynamic>? parsedGameData;
    final rawGameData = json['game_data'];

    if (rawGameData != null) {
      if (rawGameData is String && rawGameData.isNotEmpty) {
        try {
          parsedGameData = jsonDecode(rawGameData) as Map<String, dynamic>;
        } catch (e) {
          print("Error parsing game_data string: $e");
        }
      } else if (rawGameData is Map<String, dynamic>) {
        parsedGameData = rawGameData;
      }
    }

    return Room(
      id: json['id'] as int,
      roomCode: json['room_code'] as String,
      title: json['title'] as String,
      themeId: json['themeId'] as int? ?? json['theme_id'] as int? ?? 1,
      roomType: json['roomType'] as int? ?? json['room_type'] as int? ?? 1,
      roomTopicId:
          json['roomTopicId'] as String? ??
          json['room_topic_id'] as String? ??
          'chat',
      hostId: json['host_id'] as int,
      maxUsers: json['max_users'] as int? ?? 10,
      language: json['language'] as String? ?? 'en',
      isLocked: parseRoomIsLocked(json),
      status: json['status'] as String? ?? 'live',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      roomAvatarImg: json['room_avtar_img'] as String?,
      roomBio:
          json['room_bio'] as String? ?? json['room_description'] as String?,
      isGroupChatEnabled: json['is_grp_chat_allowed'] != null
          ? (json['is_grp_chat_allowed'] as int? ?? 0) != 0
          : null,
      isQueueMode: (json['is_queue_mode'] as int? ?? 0) == 1,
      roomPassword: parseRoomPassword(json),
      isCharisma: json['is_chrishma'] != null
          ? (json['is_chrishma'] as int? ?? 0) != 0
          : null,
      gameData: parsedGameData, // 3. Use the parsed map here
      totalCounting: _parseTotalCounting(
        json['total_counting'] ?? json['totalCounting'],
      ),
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
      if (roomBio != null) 'room_bio': roomBio,
      if (isGroupChatEnabled != null)
        'is_grp_chat_allowed': (isGroupChatEnabled == true) ? 1 : 0,
      'is_queue_mode': isQueueMode ? 1 : 0,
      'room_password': roomPassword,
      if (isCharisma != null) 'is_chrishma': isCharisma! ? 1 : 0,
      if (totalCounting != null) 'total_counting': totalCounting,
      'game_data': gameData,
    };
  }

  // 4. copyWith function fixed (added gameData parameter)
  Room copyWith({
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
    String? roomAvatarImg,
    String? roomBio,
    bool? isGroupChatEnabled,
    bool? isQueueMode,
    String? roomPassword,
    bool? isCharisma,
    int? totalCounting,
    Map<String, dynamic>? gameData,
  }) {
    return Room(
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
      roomAvatarImg: roomAvatarImg ?? this.roomAvatarImg,
      roomBio: roomBio ?? this.roomBio,
      isGroupChatEnabled: isGroupChatEnabled ?? this.isGroupChatEnabled,
      isQueueMode: isQueueMode ?? this.isQueueMode,
      roomPassword: roomPassword ?? this.roomPassword,
      isCharisma: isCharisma ?? this.isCharisma,
      totalCounting: totalCounting ?? this.totalCounting,
      gameData: gameData ?? this.gameData,
    );
  }
}
