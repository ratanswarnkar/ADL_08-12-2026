import 'youtube_video.dart';

enum VideoPlayerState {
  unstarted,
  ended,
  playing,
  paused,
  buffering,
  cued,
  unknown,
}

class VideoSyncState {
  final YouTubeVideo? currentVideo;
  final VideoPlayerState playerState;
  final double currentTime;
  final double duration;
  final String lastActionBy;
  final String lastActionByName;
  final int lastActionTimestamp;
  final bool isAdmin;
  final bool isInSync;
  final int networkDelay;
  final List<String> connectedUsers;

  const VideoSyncState({
    this.currentVideo,
    this.playerState = VideoPlayerState.unknown,
    this.currentTime = 0.0,
    this.duration = 0.0,
    this.lastActionBy = '',
    this.lastActionByName = '',
    this.lastActionTimestamp = 0,
    this.isAdmin = false,
    this.isInSync = true,
    this.networkDelay = 0,
    this.connectedUsers = const [],
  });

  VideoSyncState copyWith({
    YouTubeVideo? currentVideo,
    VideoPlayerState? playerState,
    double? currentTime,
    double? duration,
    String? lastActionBy,
    String? lastActionByName,
    int? lastActionTimestamp,
    bool? isAdmin,
    bool? isInSync,
    int? networkDelay,
    List<String>? connectedUsers,
  }) {
    return VideoSyncState(
      currentVideo: currentVideo ?? this.currentVideo,
      playerState: playerState ?? this.playerState,
      currentTime: currentTime ?? this.currentTime,
      duration: duration ?? this.duration,
      lastActionBy: lastActionBy ?? this.lastActionBy,
      lastActionByName: lastActionByName ?? this.lastActionByName,
      lastActionTimestamp: lastActionTimestamp ?? this.lastActionTimestamp,
      isAdmin: isAdmin ?? this.isAdmin,
      isInSync: isInSync ?? this.isInSync,
      networkDelay: networkDelay ?? this.networkDelay,
      connectedUsers: connectedUsers ?? this.connectedUsers,
    );
  }

  // Calculate if user is out of sync (more than 2 seconds difference)
  bool get isOutOfSync {
    if (lastActionTimestamp == 0) return false;
    final timeSinceLastAction =
        DateTime.now().millisecondsSinceEpoch - lastActionTimestamp;
    return timeSinceLastAction > 2000; // 2 seconds
  }

  // Calculate expected position based on last sync
  double get expectedPosition {
    if (playerState != VideoPlayerState.playing || lastActionTimestamp == 0) {
      return currentTime;
    }

    final elapsed = (DateTime.now().millisecondsSinceEpoch - lastActionTimestamp) / 1000.0;
    return currentTime + elapsed;
  }

  @override
  List<Object?> get props => [
        currentVideo,
        playerState,
        currentTime,
        duration,
        lastActionBy,
        lastActionByName,
        lastActionTimestamp,
        isAdmin,
        isInSync,
        networkDelay,
        connectedUsers,
      ];
}
