class CallingRequest {
  final String userId;
  final String userName;
  final String userImage;
  final String type;
  final DateTime requestTime;

  CallingRequest({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.type,
    required this.requestTime,
  });

  bool get isVideo => type == 'video';
}
