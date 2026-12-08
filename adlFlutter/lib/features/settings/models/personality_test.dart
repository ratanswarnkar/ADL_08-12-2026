class PersonalityTest {
  final int id;
  final String title;
  final String image;
  final String description;
  final int status;
  final String createdAt;

  PersonalityTest({
    required this.id,
    required this.title,
    required this.image,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory PersonalityTest.fromJson(Map<String, dynamic> json) {
    return PersonalityTest(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as int,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'description': description,
      'status': status,
      'created_at': createdAt,
    };
  }
}