class SplashImg {
  final int id;
  final String image;
  final int status;
  final String createdAt;

  SplashImg({
    required this.id,
    required this.image,
    required this.status,
    required this.createdAt,
  });

  factory SplashImg.fromJson(Map<String, dynamic> json) {
    return SplashImg(
      id: json['id'] as int,
      image: json['image'] as String,
      status: json['status'] as int,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'status': status,
      'created_at': createdAt,
    };
  }
}
