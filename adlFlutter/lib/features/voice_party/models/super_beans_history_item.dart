/// One row from GET /api/superbeans-history/{userId}
class SuperBeansHistoryItem {
  final int id;
  final int userId;
  final String amount;
  final String balanceBefore;
  final String balanceAfter;
  final String transactionType;
  final String? referenceId;
  final String? description;
  final DateTime? createdAt;

  const SuperBeansHistoryItem({
    required this.id,
    required this.userId,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.transactionType,
    this.referenceId,
    this.description,
    this.createdAt,
  });

  /// Display amount without trailing zeros (e.g. "200.0000" → "200")
  String get amountDisplay => _trimAmount(amount);

  String get balanceAfterDisplay => _trimAmount(balanceAfter);

  bool get isCredit {
    final t = transactionType.toUpperCase();
    return t.contains('RECEIVED') ||
        t.contains('CREDIT') ||
        t.contains('ADD') ||
        t.contains('REWARD') ||
        t.contains('BONUS');
  }

  String get typeLabel {
    return transactionType
        .split('_')
        .where((p) => p.isNotEmpty)
        .map(
          (p) =>
              '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  factory SuperBeansHistoryItem.fromJson(Map<String, dynamic> json) {
    return SuperBeansHistoryItem(
      id: _int(json['id']),
      userId: _int(json['user_id'] ?? json['userId']),
      amount: json['amount']?.toString() ?? '0',
      balanceBefore:
          (json['balance_before'] ?? json['balanceBefore'])?.toString() ?? '0',
      balanceAfter:
          (json['balance_after'] ?? json['balanceAfter'])?.toString() ?? '0',
      transactionType:
          (json['transaction_type'] ?? json['transactionType'])?.toString() ??
          '',
      referenceId:
          (json['reference_id'] ?? json['referenceId'])?.toString(),
      description: json['description']?.toString(),
      createdAt: _date(json['created_at'] ?? json['createdAt']),
    );
  }

  static String _trimAmount(String raw) {
    final parsed = double.tryParse(raw);
    if (parsed == null) return raw;
    if (parsed == parsed.roundToDouble()) {
      return parsed.toInt().toString();
    }
    return parsed.toString();
  }

  static int _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _date(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
