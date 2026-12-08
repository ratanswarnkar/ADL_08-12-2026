/// Category ID for lucky gifts (backend returns is_lucky: 1 for these).
const int luckyGiftCategoryId = 7;

class RoomGift {
  final int id;
  final int categoryId;
  final int? subcategoryId;
  final String name;
  final String icon;
  final String thumbnailImage;
  final String animation;
  final int coinValue;
  final int status;
  final String createdAt;
  final bool? _isLuckyFromApi;

  RoomGift({
    required this.id,
    required this.categoryId,
    this.subcategoryId,
    required this.name,
    required this.icon,
    required this.thumbnailImage,
    required this.animation,
    required this.coinValue,
    required this.status,
    required this.createdAt,
    bool? isLuckyFromApi,
  }) : _isLuckyFromApi = isLuckyFromApi;

  factory RoomGift.fromJson(Map<String, dynamic> json) {
    final isLuckyRaw = json['is_lucky'];
    final isLuckyFromApi = isLuckyRaw == true || isLuckyRaw == 1 ? true : (isLuckyRaw == false || isLuckyRaw == 0 ? false : null);
    return RoomGift(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      subcategoryId: json['subcategory_id'] as int?,
      name: json['name'] as String? ?? '',
      icon: json['image'] as String? ?? json['icon'] as String? ?? '',
      thumbnailImage: json['image'] as String? ?? json['thumbnail_image'] as String? ?? '',
      animation: json['animation'] as String? ?? '',
      coinValue: json['coin_value'] as int? ?? 0,
      status: json['status'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
      isLuckyFromApi: isLuckyFromApi,
    );
  }

  /// True if this is a lucky gift (API is_lucky: 1 or category 7).
  bool get isLucky => _isLuckyFromApi ?? (categoryId == luckyGiftCategoryId);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'subcategory_id': subcategoryId,
      'name': name,
      'icon': icon,
      'thumbnail_image': thumbnailImage,
      'animation': animation,
      'coin_value': coinValue,
      'status': status,
      'created_at': createdAt,
    };
  }
}
