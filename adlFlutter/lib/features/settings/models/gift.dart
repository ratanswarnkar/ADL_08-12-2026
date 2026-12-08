class Gift {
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

  Gift({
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
  });

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory Gift.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']);
    final categoryId = _parseInt(json['category_id']) ?? 0;
    if (id == null) {
      throw FormatException('Gift missing id: $json');
    }
    return Gift(
      id: id,
      categoryId: categoryId,
      subcategoryId: _parseInt(json['subcategory_id']),
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      thumbnailImage: json['thumbnail_image'] as String? ?? '',
      animation: json['animation'] as String? ?? '',
      coinValue: _parseInt(json['coin_value']) ?? 0,
      status: _parseInt(json['status']) ?? 1,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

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
