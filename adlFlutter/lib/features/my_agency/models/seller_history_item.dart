/// Model for seller history transaction from API.
class SellerHistoryItem {
  final int id;
  final int sellerId;
  final int? userId;
  final String type;
  final int goldAmount;
  final double? usdtAmount;
  final double? exchangeRate;
  final String? orderNumber;
  final String status;
  final String createdAt;

  const SellerHistoryItem({
    required this.id,
    required this.sellerId,
    this.userId,
    required this.type,
    required this.goldAmount,
    this.usdtAmount,
    this.exchangeRate,
    this.orderNumber,
    required this.status,
    required this.createdAt,
  });

  factory SellerHistoryItem.fromJson(Map<String, dynamic> json) {
    return SellerHistoryItem(
      id: json['id'] as int? ?? 0,
      sellerId: json['seller_id'] as int? ?? 0,
      userId: json['user_id'] as int?,
      type: json['type'] as String? ?? '',
      goldAmount: json['gold_amount'] as int? ?? 0,
      usdtAmount: (json['usdt_amount'] as num?)?.toDouble(),
      exchangeRate: (json['exchange_rate'] as num?)?.toDouble(),
      orderNumber: json['order_number'] as String?,
      status: json['status'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'user_id': userId,
      'type': type,
      'gold_amount': goldAmount,
      'usdt_amount': usdtAmount,
      'exchange_rate': exchangeRate,
      'order_number': orderNumber,
      'status': status,
      'created_at': createdAt,
    };
  }

  /// Formatted date for display (e.g. "2026/02/22 16:21:59")
  String get formattedDate {
    if (createdAt.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt);
      return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
    } catch (_) {
      return createdAt;
    }
  }
}
