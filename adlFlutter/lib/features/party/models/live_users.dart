// class LiveStream {
//   final String hostImage;
//   final String hostName;
//   final int liveId;
//   final int totalUsers;
//
//   LiveStream({
//     required this.hostImage,
//     required this.hostName,
//     required this.liveId,
//     required this.totalUsers,
//   });
//
//   factory LiveStream.fromJson(Map<String, dynamic> json) {
//     return LiveStream(
//       hostImage: json['hostImage'] ?? '',
//       hostName: json['hostName'] ?? '',
//       liveId: json['liveId'] ?? 0,
//       totalUsers: json['totalUsers'] ?? 0,
//     );
//   }
// }
class LiveStream {
  final String hostImage;
  final String hostName;
  final int liveId;
  final int hostId; // <--- Yeh line add karo
  final int totalUsers;

  LiveStream({
    required this.hostImage,
    required this.hostName,
    required this.liveId,
    required this.hostId, // <--- Yeh line add karo
    required this.totalUsers,
  });

  factory LiveStream.fromJson(Map<String, dynamic> json) {
    return LiveStream(
      hostImage: json['hostImage'] ?? '',
      hostName: json['hostName'] ?? '',
      liveId: json['liveId'] ?? 0,
      hostId: json['hostId'] ?? 0, // <--- Logs ke 'hostId' se map karo
      totalUsers: json['totalUsers'] ?? 0,
    );
  }
}
