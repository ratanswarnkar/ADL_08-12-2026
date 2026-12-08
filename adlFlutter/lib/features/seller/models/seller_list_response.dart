import 'seller.dart';

/// Response model for the seller-list API endpoint
class SellerListResponse {
  final bool status;
  final String message;
  final List<Seller> sellerList;

  SellerListResponse({
    required this.status,
    required this.message,
    required this.sellerList,
  });

  factory SellerListResponse.fromJson(Map<String, dynamic> json) {
    final payload = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    final sellerListRaw =
        payload['sellerList'] ??
        payload['seller_list'] ??
        payload['sellers'] ??
        <dynamic>[];
    final sellerList = <Seller>[];
    if (sellerListRaw is List) {
      for (final item in sellerListRaw) {
        if (item is Map) {
          sellerList.add(
            Seller.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return SellerListResponse(
      status: json['status'] == true || json['status'] == 1 || json['status'] == '1',
      message: (json['message'] ?? payload['message'] ?? '').toString(),
      sellerList: sellerList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'sellerList': sellerList.map((e) => e.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'SellerListResponse(status: $status, message: $message, sellerList: ${sellerList.length} items)';
  }
}
