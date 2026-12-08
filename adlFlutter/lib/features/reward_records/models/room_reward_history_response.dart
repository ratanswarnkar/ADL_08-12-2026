import 'room_reward_history_item.dart';

/// Response model for room reward history API.
/// API: GET /api/room-reward-history/{roomId}
class RoomRewardHistoryResponse {
  final bool status;
  final int totalRecords;
  final List<RoomRewardHistoryItem> data;

  const RoomRewardHistoryResponse({
    required this.status,
    required this.totalRecords,
    this.data = const [],
  });

  factory RoomRewardHistoryResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    return RoomRewardHistoryResponse(
      status: json['status'] as bool? ?? false,
      totalRecords: json['total_records'] as int? ?? 0,
      data: list
          .map((e) => RoomRewardHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'total_records': totalRecords,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}
