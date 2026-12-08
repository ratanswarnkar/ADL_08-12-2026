class RoomMusic {
  final int id;
  final int roomId;
  final String title;
  final String mediaUrl;
  final String mediaType;
  final int status;
  final DateTime createdAt;

  const RoomMusic({
    required this.id,
    required this.roomId,
    required this.title,
    required this.mediaUrl,
    required this.mediaType,
    required this.status,
    required this.createdAt,
  });

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    throw FormatException('RoomMusic: expected int, got $v');
  }

  static int _statusFromJson(dynamic v) {
    if (v == null) return 1;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 1;
  }

  /// REST envelope: `{ "status": true, "data": { "id", "room_id", ... } }` or a flat row.
  factory RoomMusic.fromApiEnvelope(Map<String, dynamic> envelope) {
    final data = envelope['data'];
    if (data is Map) {
      return RoomMusic.fromJson(Map<String, dynamic>.from(data));
    }
    return RoomMusic.fromJson(envelope);
  }

  factory RoomMusic.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['created_at'];
    return RoomMusic(
      id: _asInt(json['id']),
      roomId: _asInt(json['room_id']),
      title: json['title'] as String? ?? 'Unknown',
      mediaUrl: json['media_url'] as String,
      mediaType: json['media_type'] as String? ?? 'audio',
      status: _statusFromJson(json['status']),
      createdAt: createdRaw != null
          ? DateTime.parse(createdRaw as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'title': title,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  RoomMusic copyWith({
    int? id,
    int? roomId,
    String? title,
    String? mediaUrl,
    String? mediaType,
    int? status,
    DateTime? createdAt,
  }) {
    return RoomMusic(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      title: title ?? this.title,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomMusic &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
