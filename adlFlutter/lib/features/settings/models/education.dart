class Education {
  final int id;
  final String name;
  final String slug;
  final int status;

  Education({
    required this.id,
    required this.name,
    required this.slug,
    required this.status,
  });

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      status: json['status'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'status': status,
    };
  }
}

