class CreateRoomRequest {
  final int userId;
  final String title;
  final int themeId;
  final String topicId;
  final int roomTypeId;
  final String? roomImg;
  final String? roomBio;

  const CreateRoomRequest({
    required this.userId,
    required this.title,
    required this.themeId,
    required this.topicId,
    required this.roomTypeId,
    this.roomImg,
    this.roomBio,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'user_id': userId,
      'title': title,
      'theme_id': themeId,
      'topic_id': topicId,
      'room_type_id': roomTypeId,
    };
    if (roomImg != null && roomImg!.isNotEmpty) {
      map['room_img'] = roomImg!;
    }
    if (roomBio != null && roomBio!.isNotEmpty) {
      map['room_bio'] = roomBio!;
      map['room_description'] = roomBio!; // Backend SQL uses room_description column
    }
    return map;
  }
}

