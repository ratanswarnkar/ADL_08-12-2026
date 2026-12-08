class RoomGiftSubcategory {
  final int id;
  final int categoryId;
  final String name;
  final String icon;
  final int sortOrder;
  final int status;
  final String createdAt;

  RoomGiftSubcategory({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.icon,
    required this.sortOrder,
    required this.status,
    required this.createdAt,
  });

  factory RoomGiftSubcategory.fromJson(Map<String, dynamic> json) {
    return RoomGiftSubcategory(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      sortOrder: json['sort_order'] as int? ?? 0,
      status: json['status'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'icon': icon,
      'sort_order': sortOrder,
      'status': status,
      'created_at': createdAt,
    };
  }
}
