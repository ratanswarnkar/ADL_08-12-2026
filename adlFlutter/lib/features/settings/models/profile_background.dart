class ProfileBackground {
  final int id;
  final String url;
  final int status;
  final String createdAt;

  ProfileBackground({
    required this.id,
    required this.url,
    required this.status,
    required this.createdAt,
  });

  factory ProfileBackground.fromJson(Map<String, dynamic> json) {
    return ProfileBackground(
      id: json['id'] as int,
      url: json['url'] as String,
      status: json['status'] as int,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'status': status,
      'created_at': createdAt,
    };
  }
}