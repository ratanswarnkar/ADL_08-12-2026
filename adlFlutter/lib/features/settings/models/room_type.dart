class RoomType {
  final int id;
  final String name;
  final String image;
  final int unlockLevel;
  final int status;

  const RoomType({
    required this.id,
    required this.name,
    required this.image,
    required this.unlockLevel,
    required this.status,
  });

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      image: json['image'] as String? ?? '',
      unlockLevel: json['unlock_level'] as int? ?? 0,
      status: json['status'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'unlock_level': unlockLevel,
      'status': status,
    };
  }

  static List<RoomType> defaultSeed() {
    return const [
      RoomType(
        id: 1,
        name: 'Chat',
        image: 'https://google.com/test.png',
        unlockLevel: 0,
        status: 1,
      ),
      RoomType(
        id: 2,
        name: 'Talent',
        image: 'https://google.com/test.png',
        unlockLevel: 0,
        status: 1,
      ),
      RoomType(
        id: 3,
        name: 'Video',
        image: 'https://google.com/test.png',
        unlockLevel: 0,
        status: 1,
      ),
    ];
  }
}

