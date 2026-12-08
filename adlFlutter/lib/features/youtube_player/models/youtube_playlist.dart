import 'youtube_video.dart';

class YouTubePlaylist {
  final String id;
  final String name;
  final List<YouTubeVideo> videos;
  final int currentIndex;
  final bool isShuffleEnabled;
  final bool isRepeatEnabled;

  const YouTubePlaylist({
    required this.id,
    required this.name,
    required this.videos,
    this.currentIndex = 0,
    this.isShuffleEnabled = false,
    this.isRepeatEnabled = false,
  });

  YouTubeVideo? get currentVideo {
    if (videos.isEmpty || currentIndex < 0 || currentIndex >= videos.length) {
      return null;
    }
    return videos[currentIndex];
  }

  bool get hasNext => videos.isNotEmpty && (currentIndex < videos.length - 1 || isRepeatEnabled);
  bool get hasPrevious => videos.isNotEmpty && currentIndex > 0;

  YouTubePlaylist copyWith({
    String? id,
    String? name,
    List<YouTubeVideo>? videos,
    int? currentIndex,
    bool? isShuffleEnabled,
    bool? isRepeatEnabled,
  }) {
    return YouTubePlaylist(
      id: id ?? this.id,
      name: name ?? this.name,
      videos: videos ?? this.videos,
      currentIndex: currentIndex ?? this.currentIndex,
      isShuffleEnabled: isShuffleEnabled ?? this.isShuffleEnabled,
      isRepeatEnabled: isRepeatEnabled ?? this.isRepeatEnabled,
    );
  }

  YouTubePlaylist nextVideo() {
    if (!hasNext) return this;

    int nextIndex = currentIndex + 1;
    if (nextIndex >= videos.length) {
      if (isRepeatEnabled) {
        nextIndex = 0;
      } else {
        return this; // Stay at current
      }
    }

    return copyWith(currentIndex: nextIndex);
  }

  YouTubePlaylist previousVideo() {
    if (!hasPrevious) return this;

    return copyWith(currentIndex: currentIndex - 1);
  }

  factory YouTubePlaylist.fromMap(Map<String, dynamic> map) {
    return YouTubePlaylist(
      id: map['id'] as String,
      name: map['name'] as String,
      videos: (map['videos'] as List<dynamic>)
          .map((v) => YouTubeVideo.fromMap(v as Map<String, dynamic>))
          .toList(),
      currentIndex: map['currentIndex'] as int? ?? 0,
      isShuffleEnabled: map['isShuffleEnabled'] as bool? ?? false,
      isRepeatEnabled: map['isRepeatEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'videos': videos.map((v) => v.toMap()).toList(),
      'currentIndex': currentIndex,
      'isShuffleEnabled': isShuffleEnabled,
      'isRepeatEnabled': isRepeatEnabled,
    };
  }

  @override
  List<Object?> get props => [id, name, videos, currentIndex, isShuffleEnabled, isRepeatEnabled];
}
