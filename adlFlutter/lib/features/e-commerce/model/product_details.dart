import 'package:grandMastii/core/api/api_config.dart';

class ProductReview {
  final int rating;
  final String review;
  final DateTime? createdAt;
  final String? userName;

  const ProductReview({
    required this.rating,
    required this.review,
    this.createdAt,
    this.userName,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v, {int fallback = 0}) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    DateTime? parseDate(dynamic v) {
      final raw = v?.toString() ?? '';
      if (raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    }

    return ProductReview(
      rating: parseInt(json['rating']),
      review: json['review']?.toString() ?? '',
      createdAt: parseDate(json['created_at']),
      userName: json['user_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'review': review,
    'created_at': createdAt?.toIso8601String(),
    'user_name': userName,
  };
}

class ProductRatingSummary {
  final int oneStar;
  final int twoStar;
  final int threeStar;
  final int fourStar;
  final int fiveStar;
  final int total;
  final double? avgRating;

  const ProductRatingSummary({
    this.oneStar = 0,
    this.twoStar = 0,
    this.threeStar = 0,
    this.fourStar = 0,
    this.fiveStar = 0,
    this.total = 0,
    this.avgRating,
  });

  factory ProductRatingSummary.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v, {int fallback = 0}) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ProductRatingSummary(
      oneStar: parseInt(json['1']),
      twoStar: parseInt(json['2']),
      threeStar: parseInt(json['3']),
      fourStar: parseInt(json['4']),
      fiveStar: parseInt(json['5']),
      total: parseInt(json['total']),
      avgRating: parseDouble(json['avg_rating']),
    );
  }

  Map<String, dynamic> toJson() => {
    '1': oneStar,
    '2': twoStar,
    '3': threeStar,
    '4': fourStar,
    '5': fiveStar,
    'total': total,
    'avg_rating': avgRating,
  };
}

class ProductDetail {
  final int id;
  final String title;
  final String? description;
  final double? price;
  final double? originalPrice;
  final List<String> images;
  final List<Map<String, dynamic>> variantsRaw;
  final double? rating;
  final int? reviews;
  final List<ProductReview> reviewList;
  final ProductRatingSummary? ratingSummary;
  final bool isFavourite;
  final bool? inStock;

  ProductDetail({
    required this.id,
    required this.title,
    this.description,
    this.price,
    this.originalPrice,
    required this.images,
    this.variantsRaw = const [],
    this.rating,
    this.reviews,
    this.reviewList = const [],
    this.ratingSummary,
    this.isFavourite = false,
    this.inStock,
  });

  /// Unique product highlights aggregated from variant attributes.
  List<Map<String, String>> get uniqueAttributes {
    final grouped = <String, List<String>>{};
    for (final variant in variantsRaw) {
      final rawAttrs = variant['attributes'];
      if (rawAttrs is! List) continue;
      for (final entry in rawAttrs) {
        if (entry is! Map) continue;
        final title =
            (entry['attribute_name'] ??
                    entry['name'] ??
                    entry['title'] ??
                    '')
                .toString()
                .trim();
        final value = (entry['attribute_value'] ?? entry['value'] ?? '')
            .toString()
            .trim();
        if (title.isEmpty || value.isEmpty) continue;
        final values = grouped.putIfAbsent(title, () => <String>[]);
        if (!values.contains(value)) {
          values.add(value);
        }
      }
    }
    return grouped.entries
        .map((e) => {'title': e.key, 'value': e.value.join(', ')})
        .toList();
  }

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is String) return double.tryParse(v.replaceAll(',', ''));
      return null;
    }

    int? parseIntOrNull(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    String? pickImage(dynamic v) {
      if (v == null) return null;
      if (v is String) return v.isEmpty ? null : v;
      if (v is Map<String, dynamic>) {
        return (v['url'] ??
                v['path'] ??
                v['image_url'] ??
                v['image'] ??
                v['thumbnail'])
            ?.toString();
      }
      if (v is List && v.isNotEmpty) {
        final first = v.first;
        if (first is String) return first;
        if (first is Map<String, dynamic>)
          return (first['url'] ?? first['image'] ?? first['thumbnail'])
              ?.toString();
      }
      return null;
    }

    String normalize(String url) {
      final trimmed = url.trim();
      if (trimmed.startsWith('http://') || trimmed.startsWith('https://'))
        return trimmed;
      var base = ApiConfig.baseUrlByEnvironment;
      base = base.replaceFirst('/api/', '');
      return base + (trimmed.startsWith('/') ? trimmed.substring(1) : trimmed);
    }

    // gather images from various possible keys
    final images = <String>[];
    try {
      // direct arrays
      if (json['images'] is List) {
        for (final it in (json['images'] as List)) {
          final p = pickImage(it);
          if (p != null && p.isNotEmpty) images.add(normalize(p));
        }
      }

      // gallery
      if (images.isEmpty && json['gallery'] is List) {
        for (final it in (json['gallery'] as List)) {
          final p = pickImage(it);
          if (p != null && p.isNotEmpty) images.add(normalize(p));
        }
      }

      // top-level keys
      if (images.isEmpty) {
        final cand = pickImage(
          json['image'] ??
              json['image_url'] ??
              json['thumbnail'] ??
              json['photo'],
        );
        if (cand != null && cand.isNotEmpty) images.add(normalize(cand));
      }

      // variants -> first variant images
      if (images.isEmpty &&
          json['variants'] is List &&
          (json['variants'] as List).isNotEmpty) {
        final firstVar = (json['variants'] as List).first;
        if (firstVar is Map<String, dynamic>) {
          if (firstVar['images'] is List) {
            for (final it in (firstVar['images'] as List)) {
              final p = pickImage(it);
              if (p != null && p.isNotEmpty) images.add(normalize(p));
            }
          } else {
            final p = pickImage(firstVar['image'] ?? firstVar['image_url']);
            if (p != null && p.isNotEmpty) images.add(normalize(p));
          }
        }
      }
    } catch (_) {}

    // ensure unique and non-empty
    final uniq = <String>[];
    for (final s in images) {
      if (s.trim().isEmpty) continue;
      if (!uniq.contains(s)) uniq.add(s);
    }

    final id = parseId(json['id'] ?? json['product_id'] ?? json['pid']);
    final title = (json['title'] ?? json['name'] ?? json['product_name'] ?? '')
        .toString();
    final description =
        (json['description'] ?? json['desc'] ?? json['short_description'])
            ?.toString();
    final price = parseDouble(
      json['price'] ?? json['selling_price'] ?? json['base_price'],
    );
    final originalPrice = parseDouble(json['mrp'] ?? json['original_price']);
    final rating = parseDouble(
      json['rating'] ??
          json['avg_rating'] ??
          (json['rating_summary'] is Map<String, dynamic>
              ? (json['rating_summary'] as Map<String, dynamic>)['avg_rating']
              : null),
    );

    final reviewList = <ProductReview>[];
    if (json['reviews'] is List) {
      for (final raw in (json['reviews'] as List)) {
        if (raw is Map<String, dynamic>) {
          reviewList.add(ProductReview.fromJson(raw));
        }
      }
    }

    final ratingSummary = json['rating_summary'] is Map<String, dynamic>
        ? ProductRatingSummary.fromJson(
            json['rating_summary'] as Map<String, dynamic>,
          )
        : null;

    final reviews =
        parseIntOrNull(json['total_reviews'] ?? json['reviews']) ??
        ratingSummary?.total ??
        reviewList.length;

    final isFavourite =
        json['isFavourite'] == true ||
        json['is_favourite'] == true ||
        json['favorite'] == true ||
        json['favourite'] == true;

    final inStock = json['in_stock'] is bool ? json['in_stock'] as bool : null;

    return ProductDetail(
      id: id,
      title: title,
      description: description,
      price: price,
      originalPrice: originalPrice,
      images: uniq.isEmpty ? <String>[] : uniq,
      variantsRaw: (json['variants'] is List)
          ? List<Map<String, dynamic>>.from(
              (json['variants'] as List).whereType<Map<String, dynamic>>(),
            )
          : <Map<String, dynamic>>[],
      rating: rating,
      reviews: reviews,
      reviewList: reviewList,
      ratingSummary: ratingSummary,
      isFavourite: isFavourite,
      inStock: inStock,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'original_price': originalPrice,
    'images': images,
    'variants': variantsRaw,
    'rating': rating,
    'reviews': reviews,
    'is_favourite': isFavourite,
    'review_list': reviewList.map((e) => e.toJson()).toList(),
    'rating_summary': ratingSummary?.toJson(),
    'in_stock': inStock,
  };
}
