class RoomTheme {
  final int id;
  final String name;
  final String image;
  final int unlockLevel;
  final int status;

  const RoomTheme({
    required this.id,
    required this.name,
    required this.image,
    required this.unlockLevel,
    required this.status,
  });

  factory RoomTheme.fromJson(Map<String, dynamic> json) {
    return RoomTheme(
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

  static List<RoomTheme> defaultSeed() {
    return const [
      RoomTheme(
        id: 1,
        name: 'Basic',
        image:
            'assets/images/room/room_background.png',
            // 'https://res.cloudinary.com/di6naa8s3/image/upload/v1764324556/roomthemes/nx8g3cdxbbyv4bi7crwk.png',
        unlockLevel: 0,
        status: 1,
      ),
    ];
  }
}

