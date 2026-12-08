/// Pagination information from API response
class PaginationInfo {
  final int? oldestSequence;
  final int? newestSequence;
  final DateTime? oldestTimestamp;
  final DateTime? newestTimestamp;
  final bool hasMore;
  final int count;
  final int requestedLimit;

  PaginationInfo({
    this.oldestSequence,
    this.newestSequence,
    this.oldestTimestamp,
    this.newestTimestamp,
    required this.hasMore,
    required this.count,
    required this.requestedLimit,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      oldestSequence: json['oldestSequence'] as int?,
      newestSequence: json['newestSequence'] as int?,
      oldestTimestamp: json['oldestTimestamp'] != null
          ? DateTime.parse(json['oldestTimestamp'] as String)
          : null,
      newestTimestamp: json['newestTimestamp'] != null
          ? DateTime.parse(json['newestTimestamp'] as String)
          : null,
      hasMore: json['hasMore'] as bool? ?? false,
      count: json['count'] as int? ?? 0,
      requestedLimit: json['requestedLimit'] as int? ?? 50,
    );
  }
}