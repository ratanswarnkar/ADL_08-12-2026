class RoomGiftCategory {
  final int id;
  final String name;
  final String icon;
  final int sortOrder;
  final int status;
  final String createdAt;

  RoomGiftCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.sortOrder,
    required this.status,
    required this.createdAt,
  });

  factory RoomGiftCategory.fromJson(Map<String, dynamic> json) {
    return RoomGiftCategory(
      id: json['id'] as int,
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
      'name': name,
      'icon': icon,
      'sort_order': sortOrder,
      'status': status,
      'created_at': createdAt,
    };
  }
}
