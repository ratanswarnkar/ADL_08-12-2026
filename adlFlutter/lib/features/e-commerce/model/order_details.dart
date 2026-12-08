class EcomOrderDetailsAddress {
  final String? name;
  final String? mobile;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pincode;

  const EcomOrderDetailsAddress({
    this.name,
    this.mobile,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pincode,
  });

  factory EcomOrderDetailsAddress.fromJson(Map<String, dynamic> json) {
    return EcomOrderDetailsAddress(
      name: json['name']?.toString(),
      mobile: json['mobile']?.toString(),
      addressLine1: json['address_line1']?.toString(),
      addressLine2: json['address_line2']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
    );
  }

  String get fullAddress {
    final parts = <String>[
      if ((addressLine1 ?? '').trim().isNotEmpty) addressLine1!.trim(),
      if ((addressLine2 ?? '').trim().isNotEmpty) addressLine2!.trim(),
      if ((city ?? '').trim().isNotEmpty) city!.trim(),
      if ((state ?? '').trim().isNotEmpty) state!.trim(),
      if ((pincode ?? '').trim().isNotEmpty) pincode!.trim(),
    ];
    return parts.join(', ');
  }
}

class EcomOrderDetailsItem {
  final int id;
  final int orderId;
  final int productId;
  final int? productVariantId;
  final String productName;
  final String? variantDetails;
  final double price;
  final int quantity;
  final double total;
  final DateTime? createdAt;
  final int? variantId;
  final String? image;
  final List<Map<String, String>> attributes;

  const EcomOrderDetailsItem({
    required this.id,
    required this.orderId,
    required this.productId,
    this.productVariantId,
    required this.productName,
    this.variantDetails,
    required this.price,
    required this.quantity,
    required this.total,
    this.createdAt,
    this.variantId,
    this.image,
    this.attributes = const [],
  });

  factory EcomOrderDetailsItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, {int fallback = 0}) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    double parseDouble(dynamic value, {double fallback = 0}) {
      if (value == null) return fallback;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? fallback;
    }

    DateTime? parseDate(dynamic value) {
      final raw = value?.toString() ?? '';
      if (raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    }

    List<Map<String, String>> parseAttributes(dynamic raw) {
      if (raw is! List) return const [];
      return raw.whereType<Map>().map((entry) {
        return {
          'attribute_name': entry['attribute_name']?.toString() ?? '',
          'attribute_value': entry['attribute_value']?.toString() ?? '',
        };
      }).toList();
    }

    return EcomOrderDetailsItem(
      id: parseInt(json['id']),
      orderId: parseInt(json['order_id']),
      productId: parseInt(json['product_id']),
      productVariantId: parseInt(json['product_variant_id']) == 0
          ? null
          : parseInt(json['product_variant_id']),
      productName: json['product_name']?.toString() ?? 'Order Item',
      variantDetails: json['variant_details']?.toString(),
      price: parseDouble(json['price']),
      quantity: parseInt(json['quantity'], fallback: 1),
      total: parseDouble(json['total']),
      createdAt: parseDate(json['created_at']),
      variantId: parseInt(json['variant_id']) == 0
          ? null
          : parseInt(json['variant_id']),
      image: json['image']?.toString(),
      attributes: parseAttributes(json['attributes']),
    );
  }

  String get attributeSummary {
    if (attributes.isEmpty) return '';
    return attributes
        .map(
          (entry) => '${entry['attribute_name']}: ${entry['attribute_value']}',
        )
        .join(', ');
  }
}

class EcomOrderDetails {
  final int orderId;
  final String? orderNumber;
  final String? status;
  final double totalAmount;
  final String? paymentMethod;
  final DateTime? createdAt;
  final EcomOrderDetailsAddress? address;
  final List<EcomOrderDetailsItem> items;

  const EcomOrderDetails({
    required this.orderId,
    this.orderNumber,
    this.status,
    this.totalAmount = 0,
    this.paymentMethod,
    this.createdAt,
    this.address,
    this.items = const [],
  });

  factory EcomOrderDetails.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, {int fallback = 0}) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    double parseDouble(dynamic value, {double fallback = 0}) {
      if (value == null) return fallback;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? fallback;
    }

    DateTime? parseDate(dynamic value) {
      final raw = value?.toString() ?? '';
      if (raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    }

    final items = <EcomOrderDetailsItem>[];
    if (json['items'] is List) {
      for (final rawItem in (json['items'] as List)) {
        if (rawItem is Map<String, dynamic>) {
          items.add(EcomOrderDetailsItem.fromJson(rawItem));
        }
      }
    }

    return EcomOrderDetails(
      orderId: parseInt(json['orderId'] ?? json['order_id']),
      orderNumber:
          json['orderNumber']?.toString() ?? json['order_number']?.toString(),
      status: json['status']?.toString(),
      totalAmount: parseDouble(json['totalAmount'] ?? json['final_amount']),
      paymentMethod:
          json['paymentMethod']?.toString() ??
          json['payment_method']?.toString(),
      createdAt: parseDate(json['created_at']),
      address: json['address'] is Map<String, dynamic>
          ? EcomOrderDetailsAddress.fromJson(
              json['address'] as Map<String, dynamic>,
            )
          : null,
      items: items,
    );
  }

  String get normalizedStatus {
    final value = (status ?? '').toUpperCase();
    if (value == 'PLACED') return 'Order Placed';
    if (value == 'CANCELLED') return 'Cancelled';
    if (value == 'SHIPPED') return 'Shipped';
    if (value == 'DELIVERED') return 'Delivered';
    return status ?? 'Order Placed';
  }
}
