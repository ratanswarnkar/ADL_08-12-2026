import 'gift_history_entry.dart';

/// Gift history from room:join response with daily, weekly, and monthly lists.
class GiftHistory {
  final List<GiftHistoryEntry> dailyHistory;
  final List<GiftHistoryEntry> weeklyHistory;
  final List<GiftHistoryEntry> monthlyHistory;

  const GiftHistory({
    this.dailyHistory = const [],
    this.weeklyHistory = const [],
    this.monthlyHistory = const [],
  });

  factory GiftHistory.fromJson(Map<String, dynamic> json) {
    List<GiftHistoryEntry> _parseList(dynamic list) {
      if (list == null || list is! List) return [];
      return (list as List<dynamic>)
          .map((e) =>
              e is Map<String, dynamic>
                  ? GiftHistoryEntry.fromJson(e)
                  : e is Map
                      ? GiftHistoryEntry.fromJson(
                          Map<String, dynamic>.from(e),
                        )
                      : null)
          .whereType<GiftHistoryEntry>()
          .toList();
    }

    final giftHistory = json['giftHistory'] as Map<String, dynamic>?;
    if (giftHistory == null) {
      return const GiftHistory();
    }

    return GiftHistory(
      dailyHistory: _parseList(giftHistory['daily_history']),
      weeklyHistory: _parseList(giftHistory['weekly_history']),
      monthlyHistory: _parseList(giftHistory['monthly_history']),
    );
  }

  /// Parse from room:join response (giftHistory at root level).
  factory GiftHistory.fromResponse(Map<String, dynamic> json) {
    return GiftHistory.fromJson(json);
  }

  GiftHistory copyWith({
    List<GiftHistoryEntry>? dailyHistory,
    List<GiftHistoryEntry>? weeklyHistory,
    List<GiftHistoryEntry>? monthlyHistory,
  }) {
    return GiftHistory(
      dailyHistory: dailyHistory ?? this.dailyHistory,
      weeklyHistory: weeklyHistory ?? this.weeklyHistory,
      monthlyHistory: monthlyHistory ?? this.monthlyHistory,
    );
  }

  /// Total diamonds from daily history (for totalCounting fallback).
  int get dailyTotal =>
      dailyHistory.fold<int>(0, (sum, e) => sum + e.diamondsUsed);
}
