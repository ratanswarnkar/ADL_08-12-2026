class HomeBanner {
  final int id;
  final String type;
  final String title;
  final String? description;
  final String image;
  final String? imagePublicId;
  /// Room ID to join when banner is tapped. Null = tap does nothing.
  final int? redirectId;
  final int status;
  final String createdAt;
  final String updatedAt;

  HomeBanner({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    required this.image,
    this.imagePublicId,
    this.redirectId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    final redirectIdRaw = json['redirect_id'];
    int? redirectId;
    if (redirectIdRaw != null) {
      if (redirectIdRaw is int) {
        redirectId = redirectIdRaw;
      } else if (redirectIdRaw is String) {
        redirectId = int.tryParse(redirectIdRaw);
      } else if (redirectIdRaw is double) {
        redirectId = redirectIdRaw.toInt();
      }
    }
    return HomeBanner(
      id: json['id'] as int? ?? 0,
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      image: json['image'] as String? ?? '',
      imagePublicId: json['image_public_id'] as String?,
      redirectId: redirectId,
      status: json['status'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'image': image,
      'image_public_id': imagePublicId,
      'redirect_id': redirectId,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
