import 'user_gift_history_item.dart';

class UserGiftHistoryResponse {
  final bool status;
  final String message;
  final int totalGifts;
  final int totalDiamonds;
  final int limit;
  final int offset;
  final bool hasMore;
  final List<UserGiftHistoryItem> history;

  const UserGiftHistoryResponse({
    required this.status,
    required this.message,
    required this.totalGifts,
    required this.totalDiamonds,
    required this.limit,
    required this.offset,
    required this.hasMore,
    required this.history,
  });

  factory UserGiftHistoryResponse.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'];
    final items = rawHistory is List
        ? rawHistory
            .whereType<Map>()
            .map((e) => UserGiftHistoryItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <UserGiftHistoryItem>[];

    return UserGiftHistoryResponse(
      status: json['status'] == true,
      message: json['message'] as String? ?? '',
      totalGifts: _int(json['total_gifts']),
      totalDiamonds: _int(json['total_diamonds']),
      limit: _int(json['limit']),
      offset: _int(json['offset']),
      hasMore: json['has_more'] == true,
      history: items,
    );
  }

  static int _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
