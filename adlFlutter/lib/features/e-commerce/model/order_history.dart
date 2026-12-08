import 'package:flutter/material.dart';

/// Represents one product line inside an order from the orders-history API.
///
/// JSON shape (from `data.orders[].items[]`):
/// ```json
/// {
///   "orderId": 2,                           ← from order object
///   "order_number": "ORD_177...",           ← from order object
///   "final_amount": "2750.00",              ← from order object
///   "order_status": "PLACED",              ← from order object
///   "created_at": "2026-04-11T08:13:32Z",  ← from order object
///   "items": [{
///     "id": 2,
///     "order_id": 2,
///     "product_id": 3,
///     "product_variant_id": 3,
///     "product_name": "T-Shirt",
///     "variant_details": null,
///     "price": "550.00",
///     "quantity": 5,
///     "total": "2750.00",
///     "created_at": "...",
///     "variant_id": 3,
///     "image": "https://...",
///     "attributes": [{"attribute_name":"Color","attribute_value":"Blue"}]
///   }]
/// }
/// ```
class EcomOrderHistoryItem {
  // ── From order object ──────────────────────────────────────────────────────
  /// orderId — unique order id
  final int id;

  /// order_number e.g. "ORD_1775895212536"
  final String? orderNumber;

  /// order_status e.g. "PLACED", "SHIPPED", "DELIVERED", "CANCELLED"
  final String? status;

  /// final_amount — total order value
  final double? totalAmount;

  /// created_at of the order
  final DateTime? createdAt;

  // ── From item object ───────────────────────────────────────────────────────
  /// item.id — row id in order_items table
  final int itemId;

  /// item.product_id — used for review API
  final int productId;

  /// item.product_variant_id / item.variant_id
  final int? variantId;

  /// item.product_name
  final String title;

  /// item.image URL
  final String? imageUrl;

  /// item.price — unit price
  final double unitPrice;

  /// item.quantity
  final int quantity;

  /// item.total — line total (price × quantity)
  final double itemTotal;

  /// item.created_at
  final DateTime? itemCreatedAt;

  /// item.attributes e.g. [{"attribute_name":"Color","attribute_value":"Blue"}]
  final List<Map<String, String>> attributes;

  const EcomOrderHistoryItem({
    required this.id,
    this.orderNumber,
    this.status,
    this.totalAmount,
    this.createdAt,
    required this.itemId,
    required this.productId,
    this.variantId,
    required this.title,
    this.imageUrl,
    this.unitPrice = 0,
    this.quantity = 1,
    this.itemTotal = 0,
    this.itemCreatedAt,
    this.attributes = const [],
  });

  factory EcomOrderHistoryItem.fromOrderAndItem(
    Map<String, dynamic> order,
    Map<String, dynamic> item,
  ) {
    // ── helpers ──────────────────────────────────────────────────────────────
    int parseInt(dynamic v, {int fallback = 0}) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    double parseDouble(dynamic v, {double fallback = 0}) {
      if (v == null) return fallback;
      if (v is double) return v;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? fallback;
    }

    DateTime? parseDate(dynamic v) {
      final s = v?.toString() ?? '';
      if (s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    List<Map<String, String>> parseAttributes(dynamic raw) {
      if (raw is! List) return const [];
      return raw.whereType<Map>().map((a) {
        return {
          'attribute_name': a['attribute_name']?.toString() ?? '',
          'attribute_value': a['attribute_value']?.toString() ?? '',
        };
      }).toList();
    }

    // ── build ─────────────────────────────────────────────────────────────────
    return EcomOrderHistoryItem(
      // order-level
      id: parseInt(order['orderId']),
      orderNumber: order['order_number']?.toString(),
      status: order['order_status']?.toString(),
      totalAmount: parseDouble(order['final_amount']) == 0
          ? null
          : parseDouble(order['final_amount']),
      createdAt: parseDate(order['created_at']),
      // item-level
      itemId: parseInt(item['id']),
      productId: parseInt(item['product_id'] ?? item['productId']),
      variantId: parseInt(item['product_variant_id'] ?? item['variant_id']) == 0
          ? null
          : parseInt(item['product_variant_id'] ?? item['variant_id']),
      title: item['product_name']?.toString() ?? 'Order Item',
      imageUrl: item['image']?.toString(),
      unitPrice: parseDouble(item['price']),
      quantity: parseInt(item['quantity'], fallback: 1),
      itemTotal: parseDouble(item['total']),
      itemCreatedAt: parseDate(item['created_at']),
      attributes: parseAttributes(item['attributes']),
    );
  }

  // ── convenience getters ───────────────────────────────────────────────────

  String get normalizedStatus {
    final v = (status ?? '').toUpperCase();
    if (v == 'PLACED') return 'Order Placed';
    if (v == 'CANCELLED') return 'Cancelled';
    if (v == 'SHIPPED') return 'Shipped';
    if (v == 'DELIVERED') return 'Delivered';
    return status ?? 'Order Placed';
  }

  Color get statusColor {
    final t = normalizedStatus.toLowerCase();
    if (t.contains('deliver')) return const Color(0xFF1E8E3E);
    if (t.contains('shipped')) return const Color(0xFF2874F0);
    if (t.contains('cancel')) return Colors.red;
    return Colors.black87;
  }

  /// Human-readable attribute summary e.g. "Color: Blue, Size: L"
  String get attributeSummary {
    if (attributes.isEmpty) return '';
    return attributes
        .map((a) => '${a['attribute_name']}: ${a['attribute_value']}')
        .join(', ');
  }
}
