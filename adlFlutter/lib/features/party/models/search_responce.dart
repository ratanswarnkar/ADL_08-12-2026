import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/party/models/live_room.dart';
import 'package:grandMastii/features/party/models/room_lock_json.dart';

class SearchResponse {
  final bool success;
  final String message;
  final List<SearchUser> users;
  final List<SearchRoom> rooms;

  const SearchResponse({
    required this.success,
    required this.message,
    required this.users,
    required this.rooms,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    return SearchResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      users: (json['users'] as List<dynamic>?)
          ?.map((user) => SearchUser.fromJson(user as Map<String, dynamic>))
          .toList() ??
          [],
      rooms: (json['rooms'] as List<dynamic>?)
          ?.map((room) => SearchRoom.fromJson(room as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'users': users.map((user) => user.toJson()).toList(),
      'rooms': rooms.map((room) => room.toJson()).toList(),
    };
  }
}

class SearchUser {
  final int id;
  final String username;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String phone;
  final String? avatarUrl;
  final int status;
  final String? name;
  final String? gender;
  final DateTime? dob;
  final String? age;
  final String? interestedIn;
  final String? contentLanguage;
  final int onlineStatus;
  final int isVerified;
  final String? verifyAudioUrl;
  final String? rashi;
  final String? lastCallMatch;
  final String? roomCode;

  const SearchUser({
    required this.id,
    required this.username,
    this.email,
    this.firstName,
    this.lastName,
    required this.phone,
    this.avatarUrl,
    required this.status,
    this.name,
    this.gender,
    this.dob,
    this.age,
    this.interestedIn,
    this.contentLanguage,
    required this.onlineStatus,
    required this.isVerified,
    this.verifyAudioUrl,
    this.rashi,
    this.lastCallMatch,
    this.roomCode,
  });

  factory SearchUser.fromJson(Map<String, dynamic> json) {
    return SearchUser(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      status: json['status'] as int? ?? 1,
      name: json['name'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] != null
          ? DateTime.parse(json['dob'] as String)
          : null,
      age: json['age'] as String?,
      interestedIn: json['interested_in'] as String?,
      contentLanguage: json['content_language'] as String?,
      onlineStatus: json['online_status'] as int? ?? 0,
      isVerified: json['is_verified'] as int? ?? 0,
      verifyAudioUrl: json['verify_audio_url'] as String?,
      rashi: json['rashi'] as String?,
      lastCallMatch: json['last_call_match'] as String?,
      roomCode: json['room_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      if (email != null) 'email': email,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      'phone': phone,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'status': status,
      if (name != null) 'name': name,
      if (gender != null) 'gender': gender,
      if (dob != null) 'dob': dob!.toIso8601String(),
      if (age != null) 'age': age,
      if (interestedIn != null) 'interested_in': interestedIn,
      if (contentLanguage != null) 'content_language': contentLanguage,
      'online_status': onlineStatus,
      'is_verified': isVerified,
      if (verifyAudioUrl != null) 'verify_audio_url': verifyAudioUrl,
      if (rashi != null) 'rashi': rashi,
      if (lastCallMatch != null) 'last_call_match': lastCallMatch,
      if (roomCode != null) 'room_code': roomCode,
    };
  }

  // Convert to HomePostUser for compatibility
  HomePostUser toHomePostUser() {
    return HomePostUser(
      id: id,
      name: name ?? username,
      avatarUrl: avatarUrl,
    );
  }
}

class SearchRoom {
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
  final DateTime? updatedAt;
  final DateTime? endedAt;
  final String? roomAvtarImg;
  final bool isGroupChatAllowed;
  final bool isQueueMode;
  final String? roomPassword;

  const SearchRoom({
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
    this.updatedAt,
    this.endedAt,
    this.roomAvtarImg,
    required this.isGroupChatAllowed,
    required this.isQueueMode,
    this.roomPassword,
  });

  factory SearchRoom.fromJson(Map<String, dynamic> json) {
    return SearchRoom(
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
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      roomAvtarImg: json['room_avtar_img'] as String?,
      isGroupChatAllowed: (json['is_grp_chat_allowed'] as int? ?? 0) == 1,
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
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (endedAt != null) 'ended_at': endedAt!.toIso8601String(),
      if (roomAvtarImg != null) 'room_avtar_img': roomAvtarImg,
      'is_grp_chat_allowed': isGroupChatAllowed ? 1 : 0,
      'is_queue_mode': isQueueMode ? 1 : 0,
      'room_password': roomPassword,
    };
  }

  // Convert to LiveRoom for compatibility
  LiveRoom toLiveRoom(HomePostUser host) {
    return LiveRoom(
      id: id,
      roomCode: roomCode,
      title: title,
      themeId: themeId,
      roomType: roomType,
      roomTopicId: roomTopicId,
      hostId: hostId,
      maxUsers: maxUsers,
      language: language,
      isLocked: isLocked,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? createdAt, // Use createdAt as fallback if updatedAt is null
      endedAt: endedAt,
      host: host,
      roomAvtarImg: roomAvtarImg,
      isGroupChatEnabled: isGroupChatAllowed,
      isQueueMode: isQueueMode,
      roomPassword: roomPassword,
    );
  }
}