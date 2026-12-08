import 'package:grandMastii/core/api/api_config.dart';

class Product {
  final int id;
  final String title;
  final String? imageUrl;
  final double? price;
  final double? originalPrice;
  final int? discount;
  final String? description;

  Product({
    required this.id,
    required this.title,
    this.imageUrl,
    this.price,
    this.originalPrice,
    this.discount,
    this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v.replaceAll(',', '').trim());
      return null;
    }

    int? parseInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.round();
      if (v is String) {
        final cleaned = v.replaceAll('%', '').trim();
        return int.tryParse(cleaned) ?? double.tryParse(cleaned)?.round();
      }
      return null;
    }

    String? pickImage(dynamic v) {
      if (v == null) return null;
      if (v is String) {
        final trimmed = v.trim();
        return trimmed.isEmpty ? null : trimmed;
      }
      if (v is Map) {
        final candidate =
            v['url'] ??
            v['path'] ??
            v['image_url'] ??
            v['image'] ??
            v['thumbnail'];
        return pickImage(candidate);
      }
      if (v is List && v.isNotEmpty) {
        for (final item in v) {
          final picked = pickImage(item);
          if (picked != null) return picked;
        }
      }
      return null;
    }

    String normalizeImageUrl(String url) {
      final trimmed = url.trim();
      if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
        return trimmed;
      }
      var base = ApiConfig.baseUrlByEnvironment;
      base = base.replaceFirst('/api/', '');
      return base + (trimmed.startsWith('/') ? trimmed.substring(1) : trimmed);
    }

    Map<String, dynamic>? firstVariant;
    if (json['variants'] is List && (json['variants'] as List).isNotEmpty) {
      final first = (json['variants'] as List).first;
      if (first is Map) {
        firstVariant = Map<String, dynamic>.from(first);
      }
    }

    final id = parseId(json['id'] ?? json['product_id'] ?? json['pid']);
    final title =
        (json['title'] ?? json['name'] ?? json['product_name'] ?? '').toString();

    final rawImage =
        pickImage(json['image'] ?? json['image_url'] ?? json['thumbnail']) ??
        pickImage(json['images']) ??
        pickImage(firstVariant?['images']) ??
        pickImage(
          firstVariant?['image'] ??
              firstVariant?['image_url'] ??
              firstVariant?['thumbnail'],
        );
    final imageUrl = rawImage == null ? null : normalizeImageUrl(rawImage);

    final variantPrice = parseDouble(firstVariant?['price']);
    final variantDiscountedPrice = parseDouble(
      firstVariant?['discounted_price'] ?? firstVariant?['selling_price'],
    );
    final topSellingPrice = parseDouble(
      json['discounted_price'] ??
          json['selling_price'] ??
          json['price'] ??
          json['rate'],
    );
    final basePrice = parseDouble(json['base_price']);
    final topOriginalPrice = parseDouble(
      json['mrp'] ?? json['original_price'],
    );

    double? price;
    double? originalPrice;
    if (variantDiscountedPrice != null && variantDiscountedPrice > 0) {
      price = variantDiscountedPrice;
      originalPrice =
          (variantPrice != null && variantPrice > variantDiscountedPrice)
          ? variantPrice
          : topOriginalPrice;
    } else {
      price = (variantPrice != null && variantPrice > 0)
          ? variantPrice
          : (topSellingPrice ?? basePrice);
      originalPrice = topOriginalPrice;
    }

    var discount = parseInt(firstVariant?['discount'] ?? json['discount']);
    if ((discount == null || discount <= 0) &&
        originalPrice != null &&
        price != null &&
        originalPrice > price) {
      discount = ((originalPrice - price) / originalPrice * 100).round();
    }
    if (discount != null && discount <= 0) {
      discount = null;
    }

    final description = (json['description'] ?? json['desc'] ?? '').toString();

    return Product(
      id: id,
      title: title,
      imageUrl: imageUrl,
      price: price,
      originalPrice: originalPrice,
      discount: discount,
      description: description == '' ? null : description,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'image': imageUrl,
        'price': price,
        'original_price': originalPrice,
        'discount': discount,
        'description': description,
      };
}
