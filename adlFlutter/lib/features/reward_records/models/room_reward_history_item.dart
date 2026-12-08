/// Model for room reward history item from API.
/// API: GET /api/room-reward-history/{roomId}
class RoomRewardHistoryItem {
  final int id;
  final int roomId;
  final int totalGifting;
  final int bonusAmount;
  final DateTime rewardDate;
  final DateTime createdAt;

  const RoomRewardHistoryItem({
    required this.id,
    required this.roomId,
    required this.totalGifting,
    required this.bonusAmount,
    required this.rewardDate,
    required this.createdAt,
  });

  factory RoomRewardHistoryItem.fromJson(Map<String, dynamic> json) {
    return RoomRewardHistoryItem(
      id: json['id'] as int? ?? 0,
      roomId: json['room_id'] as int? ?? 0,
      totalGifting: json['total_gifting'] as int? ?? 0,
      bonusAmount: json['bonus_amount'] as int? ?? 0,
      rewardDate: json['reward_date'] != null
          ? DateTime.parse(json['reward_date'] as String)
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'total_gifting': totalGifting,
      'bonus_amount': bonusAmount,
      'reward_date': rewardDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
