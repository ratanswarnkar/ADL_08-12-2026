class RoomChatMessageUserDetails {
  final int id;
  final String name;
  final String? avatarUrl;

  const RoomChatMessageUserDetails({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  factory RoomChatMessageUserDetails.fromJson(Map<String, dynamic> json) {
    return RoomChatMessageUserDetails(
      id: _parseInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString() ?? json['avatarUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar_url': avatarUrl,
    };
  }
}

class RoomChatMessage {
  final int id;
  final int roomId;
  final int userId;
  final String message;
  final DateTime createdAt;
  final RoomChatMessageUserDetails? userDetails;
  final String? type; // 'text', 'gift', etc.
  final String? customMessage; // Custom message or JSON string for gift data
  final int? taggedUserId;
  final String? taggedUserName;

  const RoomChatMessage({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.message,
    required this.createdAt,
    this.userDetails,
    this.type,
    this.customMessage,
    this.taggedUserId,
    this.taggedUserName,
  });

  factory RoomChatMessage.fromJson(Map<String, dynamic> json) {
    return RoomChatMessage(
      id: _parseInt(json['id']) ?? 0,
      roomId:
          _parseInt(json['room_id']) ??
          _parseInt(json['roomId']) ??
          0,
      userId:
          _parseInt(json['user_id']) ??
          _parseInt(json['userId']) ??
          0,
      message: json['message'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : (json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString()) ??
                  DateTime.now()
              : DateTime.now()),
      userDetails:
          json['userdetails'] is Map
              ? RoomChatMessageUserDetails.fromJson(
                  Map<String, dynamic>.from(json['userdetails'] as Map),
                )
              : json['userDetails'] is Map
                  ? RoomChatMessageUserDetails.fromJson(
                      Map<String, dynamic>.from(json['userDetails'] as Map),
                    )
                  : null,
      type: json['type'] as String?,
      customMessage:
          json['custom_message'] as String? ??
          json['customMessage'] as String?,
      taggedUserId:
          _parseInt(json['tagged_user_id']) ??
          _parseInt(json['taggedUserId']),
      taggedUserName: json['tagged_user_name'] as String? ??
          json['taggedUserName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'user_id': userId,
      'message': message,
      'created_at': createdAt.toIso8601String(),
      if (userDetails != null) 'userdetails': userDetails!.toJson(),
      if (type != null) 'type': type,
      if (customMessage != null) 'custom_message': customMessage,
      if (taggedUserId != null) 'tagged_user_id': taggedUserId,
      if (taggedUserName != null) 'tagged_user_name': taggedUserName,
    };
  }

  RoomChatMessage copyWith({
    int? id,
    int? roomId,
    int? userId,
    String? message,
    DateTime? createdAt,
    RoomChatMessageUserDetails? userDetails,
    String? type,
    String? customMessage,
    int? taggedUserId,
    String? taggedUserName,
  }) {
    return RoomChatMessage(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      userDetails: userDetails ?? this.userDetails,
      type: type ?? this.type,
      customMessage: customMessage ?? this.customMessage,
      taggedUserId: taggedUserId ?? this.taggedUserId,
      taggedUserName: taggedUserName ?? this.taggedUserName,
    );
  }

  bool isMentioningUser(int? userId) {
    if (userId == null || taggedUserId == null) return false;
    return taggedUserId == userId;
  }

  // Helper to check if message is a gift
  bool get isGiftMessage => type == 'gift';

    /// Voice room host broadcast chess lobby code (group chat `type` = chess_invite).
    bool get isChessInviteMessage =>
      type == 'chess_invite' || type == 'chessInvite';

}

/// Safely parse int from dynamic — handles int, double, String, or null.
int? _parseInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

