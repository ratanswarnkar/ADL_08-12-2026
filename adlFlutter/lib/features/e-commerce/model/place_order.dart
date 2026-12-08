class PlaceOrderRequest {
  final int userId;
  final int addressId;
  final String paymentMethod;

  const PlaceOrderRequest({
    required this.userId,
    required this.addressId,
    required this.paymentMethod,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'addressId': addressId,
      'paymentMethod': paymentMethod,
    };
  }
}

class PlaceOrderData {
  final int orderId;
  final String orderNumber;
  final double totalAmount;

  const PlaceOrderData({
    required this.orderId,
    required this.orderNumber,
    required this.totalAmount,
  });

  factory PlaceOrderData.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return PlaceOrderData(
      orderId: int.tryParse(json['orderId']?.toString() ?? '') ?? 0,
      orderNumber: json['orderNumber']?.toString() ?? '',
      totalAmount: parseDouble(json['totalAmount']),
    );
  }
}

class PlaceOrderResponse {
  final bool success;
  final String message;
  final PlaceOrderData? data;

  const PlaceOrderResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory PlaceOrderResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return PlaceOrderResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? PlaceOrderData.fromJson(rawData)
          : null,
    );
  }
}
