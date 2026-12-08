/// Response model for seller-transfer API
class SellerTransferResponse {
  final String orderNumber;

  const SellerTransferResponse({
    required this.orderNumber,
  });

  factory SellerTransferResponse.fromJson(Map<String, dynamic> json) {
    return SellerTransferResponse(
      orderNumber: json['orderNumber'] as String? ?? '',
    );
  }
}
