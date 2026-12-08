class Occupation {
  final int id;
  final String name;
  final String slug;
  final int status;

  Occupation({
    required this.id,
    required this.name,
    required this.slug,
    required this.status,
  });

  factory Occupation.fromJson(Map<String, dynamic> json) {
    return Occupation(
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

