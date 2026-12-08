
class YouTubeVideo  {
  final String id;
  final String title;
  final String thumbnailUrl;
  final String channelName;
  final Duration duration;
  final String? description;
  final DateTime? publishedAt;

  const YouTubeVideo({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.channelName,
    required this.duration,
    this.description,
    this.publishedAt,
  });

  factory YouTubeVideo.fromMap(Map<String, dynamic> map) {
    return YouTubeVideo(
      id: map['id'] as String,
      title: map['title'] as String,
      thumbnailUrl: map['thumbnailUrl'] as String,
      channelName: map['channelName'] as String,
      duration: Duration(seconds: map['durationSeconds'] as int),
      description: map['description'] as String?,
      publishedAt: map['publishedAt'] != null
          ? DateTime.parse(map['publishedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'thumbnailUrl': thumbnailUrl,
      'channelName': channelName,
      'durationSeconds': duration.inSeconds,
      'description': description,
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  String get videoUrl => 'https://www.youtube.com/watch?v=$id';

  @override
  List<Object?> get props => [id, title, thumbnailUrl, channelName, duration, description, publishedAt];
}
