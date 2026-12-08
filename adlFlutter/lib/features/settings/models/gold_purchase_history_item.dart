/// Model for gold purchase history item from wallet-history API.
/// API: GET /api/wallet-history/{userId}
class GoldPurchaseHistoryItem {
  final int id;
  final int packageId;
  final int golds;
  final int bonusGolds;
  final String amount;
  final String paymentMethod;
  final String paymentStatus;
  final String transactionId;
  final DateTime createdAt;
  final String packageName;

  const GoldPurchaseHistoryItem({
    required this.id,
    required this.packageId,
    required this.golds,
    required this.bonusGolds,
    required this.amount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionId,
    required this.createdAt,
    required this.packageName,
  });

  factory GoldPurchaseHistoryItem.fromJson(Map<String, dynamic> json) {
    return GoldPurchaseHistoryItem(
      id: json['id'] as int? ?? 0,
      packageId: json['package_id'] as int? ?? 0,
      golds: json['golds'] as int? ?? 0,
      bonusGolds: json['bonus_golds'] as int? ?? 0,
      amount: json['amount']?.toString() ?? '0',
      paymentMethod: json['payment_method'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? '',
      transactionId: json['transaction_id'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      packageName: json['package_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'package_id': packageId,
      'golds': golds,
      'bonus_golds': bonusGolds,
      'amount': amount,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'transaction_id': transactionId,
      'created_at': createdAt.toIso8601String(),
      'package_name': packageName,
    };
  }

  int get totalGolds => golds + bonusGolds;
}
