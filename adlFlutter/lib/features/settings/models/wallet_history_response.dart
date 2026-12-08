import 'gold_purchase_history_item.dart';

/// Response model for wallet history API.
/// API: GET /api/wallet-history/{userId}
class WalletHistoryResponse {
  final bool status;
  final String message;
  final List<GoldPurchaseHistoryItem> goldPurchase;
  final List<dynamic> diamondToGold;

  const WalletHistoryResponse({
    required this.status,
    required this.message,
    this.goldPurchase = const [],
    this.diamondToGold = const [],
  });

  factory WalletHistoryResponse.fromJson(Map<String, dynamic> json) {
    final goldList = json['data']?['gold_purchase'] as List<dynamic>? ?? [];
    final diamondList =
        json['data']?['diamond_to_gold'] as List<dynamic>? ?? [];

    return WalletHistoryResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      goldPurchase: goldList
          .map((e) => GoldPurchaseHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      diamondToGold: List.from(diamondList),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': {
        'gold_purchase': goldPurchase.map((e) => e.toJson()).toList(),
        'diamond_to_gold': diamondToGold,
      },
    };
  }
}
