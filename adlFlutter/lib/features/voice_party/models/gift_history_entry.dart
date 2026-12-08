/// Gift history entry from room:join response (today's gifts received in room).
class GiftHistoryEntry {
  final int id;
  final int roomId;
  final int senderId;
  final int receiverId;
  final int giftId;
  final int diamondsUsed;
  final String senderName;
  final String? senderAvatar;
  final int? senderOnlineStatus;
  final DateTime? createdAt;

  const GiftHistoryEntry({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.receiverId,
    required this.giftId,
    required this.diamondsUsed,
    required this.senderName,
    this.senderAvatar,
    this.senderOnlineStatus,
    this.createdAt,
  });

  factory GiftHistoryEntry.fromJson(Map<String, dynamic> json) {
    DateTime? createdAt;
    final createdAtStr = json['created_at'] as String?;
    if (createdAtStr != null) {
      try {
        createdAt = DateTime.tryParse(createdAtStr);
      } catch (_) {}
    }

    return GiftHistoryEntry(
      id: json['id'] as int? ?? 0,
      roomId: json['room_id'] as int? ?? 0,
      senderId: json['sender_id'] as int? ?? 0,
      receiverId: json['receiver_id'] as int? ?? 0,
      giftId: json['gift_id'] as int? ?? 0,
      diamondsUsed: int.parse(json['diamonds_used'].toString()),
      senderName: json['sender_name'] as String? ?? 'Unknown',
      senderAvatar: json['sender_avatar'] as String?,
      senderOnlineStatus: json['sender_online_status'] as int?,
      createdAt: createdAt,
    );
  }

  /// True if the gift was received today (based on createdAt).
  bool get isToday {
    if (createdAt == null) return true;
    final now = DateTime.now();
    return createdAt!.year == now.year &&
        createdAt!.month == now.month &&
        createdAt!.day == now.day;
  }
}
