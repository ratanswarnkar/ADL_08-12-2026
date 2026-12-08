class FavouriteListItem {
  final int productId;
  final String name;
  final String imageUrl;
  final bool isFavourite;
  final double? price;
  final double? originalPrice;
  final double? avgRating;
  final int totalReviews;

  const FavouriteListItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.isFavourite,
    this.price,
    this.originalPrice,
    this.avgRating,
    this.totalReviews = 0,
  });

  factory FavouriteListItem.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return FavouriteListItem(
      productId: parseInt(
        json['product_id'] ?? json['productId'] ?? json['id'],
      ),
      name: (json['name'] ?? json['title'] ?? json['product_name'] ?? '')
          .toString(),
      imageUrl: (json['image'] ?? json['image_url'] ?? json['thumbnail'] ?? '')
          .toString(),
      isFavourite:
          json['isFavourite'] == true ||
          json['is_favourite'] == true ||
          json['favourite'] == true ||
          json['favorite'] == true,
      price: parseDouble(
        json['price'] ?? json['sale_price'] ?? json['final_price'],
      ),
      originalPrice: parseDouble(
        json['original_price'] ?? json['mrp'] ?? json['regular_price'],
      ),
      avgRating: parseDouble(json['avg_rating'] ?? json['average_rating']),
      totalReviews: parseInt(json['total_reviews'] ?? json['reviews_count']),
    );
  }
}
