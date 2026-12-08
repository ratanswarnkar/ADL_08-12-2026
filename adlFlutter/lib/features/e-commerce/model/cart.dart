class CartItem {
  final int id;
  final int productId;
  final int? variantId;
  final String title;
  final String? image;
  final int quantity;
  final double? price;

  CartItem({
    required this.id,
    required this.productId,
    this.variantId,
    required this.title,
    this.image,
    required this.quantity,
    this.price,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString());
    }

    // try to read nested variant object if present
    int? vId;
    String? variantImage;
    try {
      final variantObj = json['variant'];
      if (variantObj is Map) {
        vId = parseInt(variantObj['id'] ?? variantObj['variant_id'] ?? variantObj['product_variant_id']);
        if (vId == 0) vId = null;
        final vi = variantObj['image'] ?? variantObj['image_url'] ?? variantObj['thumbnail'];
        if (vi != null) variantImage = vi.toString();
      }
    } catch (_) {}

    final topVariantId = parseInt(json['variantId'] ?? json['variant_id'] ?? json['product_variant_id']);
    final resolvedVariantId = (topVariantId == 0) ? vId : topVariantId;

    // Resolve id fields (cart item id preferred)
    final resolvedId = parseInt(json['cart_item_id'] ?? json['cart_id'] ?? json['item_id'] ?? json['id']);

    // Resolve image: top-level image preferred, then variant image
    final resolvedImage = (json['image'] ?? json['image_url'] ?? json['thumbnail'])?.toString() ?? variantImage;

    return CartItem(
      id: resolvedId,
      productId: parseInt(json['productId'] ?? json['product_id'] ?? json['pid']),
      variantId: resolvedVariantId == 0 ? null : resolvedVariantId,
      title: (json['title'] ?? json['name'] ?? json['product_name'] ?? '').toString(),
      image: resolvedImage,
      quantity: parseInt(json['quantity'] ?? json['qty'] ?? json['quantity']),
      price: parseDouble(json['price'] ?? json['selling_price'] ?? json['amount']),
    );
  }
}

class CartResponse {
  final List<CartItem> items;
  final double? subtotal;
  final int totalCount;

  CartResponse({required this.items, this.subtotal, required this.totalCount});

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final itemsRaw = <dynamic>[];
    try {
      if (json['items'] is List) itemsRaw.addAll(json['items'] as List);
      else if (json['data'] is List) itemsRaw.addAll(json['data'] as List);
      else if (json['cart_items'] is List) itemsRaw.addAll(json['cart_items'] as List);
    } catch (_) {}

    final items = itemsRaw.whereType<Map<String, dynamic>>().map((e) => CartItem.fromJson(e)).toList();
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return CartResponse(
      items: items,
      subtotal: parseDouble(json['subtotal'] ?? json['total'] ?? json['sub_total']),
      totalCount: (items.length),
    );
  }
}
