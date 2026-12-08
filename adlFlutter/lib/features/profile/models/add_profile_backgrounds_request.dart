/// Request model for Add Profile Backgrounds API
/// POST user-add-profile-backgrounds
class AddProfileBackgroundsRequest {
  final int userId;
  final List<String> images;

  const AddProfileBackgroundsRequest({
    required this.userId,
    required this.images,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'images': images,
      };
}
