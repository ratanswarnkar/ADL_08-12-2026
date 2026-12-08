/// Gap information for offline sync
class GapInfo {
  final int lastKnownSequence;
  final int currentMaxSequence;
  final int missingCount;
  final int receivedCount;
  final int totalMessages;

  GapInfo({
    required this.lastKnownSequence,
    required this.currentMaxSequence,
    required this.missingCount,
    required this.receivedCount,
    required this.totalMessages,
  });

  factory GapInfo.fromJson(Map<String, dynamic> json) {
    return GapInfo(
      lastKnownSequence: json['lastKnownSequence'] as int? ?? 0,
      currentMaxSequence: json['currentMaxSequence'] as int? ?? 0,
      missingCount: json['missingCount'] as int? ?? 0,
      receivedCount: json['receivedCount'] as int? ?? 0,
      totalMessages: json['totalMessages'] as int? ?? 0,
    );
  }
}
