import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'youtube_player_config.dart';
import 'youtube_playlist.dart';

enum PlayerStatus {
  uninitialized,
  loading,
  ready,
  playing,
  paused,
  ended,
  error,
}

class YouTubePlayerState {
  final PlayerStatus status;
  final YouTubePlaylist? currentPlaylist;
  final YouTubePlayerConfig config;
  final Duration currentPosition;
  final Duration totalDuration;
  final bool isMuted;
  final double volume;
  final bool isFullscreen;
  final YouTubePlayerMode currentMode;
  final String? errorMessage;
  final bool isBuffering;

  const YouTubePlayerState({
    this.status = PlayerStatus.uninitialized,
    this.currentPlaylist,
    required this.config,
    this.currentPosition = Duration.zero,
    this.totalDuration = Duration.zero,
    this.isMuted = false,
    this.volume = 1.0,
    this.isFullscreen = false,
    this.currentMode = YouTubePlayerMode.portrait,
    this.errorMessage,
    this.isBuffering = false,
  });

  YouTubePlayerState copyWith({
    PlayerStatus? status,
    YouTubePlaylist? currentPlaylist,
    YouTubePlayerConfig? config,
    Duration? currentPosition,
    Duration? totalDuration,
    bool? isMuted,
    double? volume,
    bool? isFullscreen,
    YouTubePlayerMode? currentMode,
    String? errorMessage,
    bool? isBuffering,
  }) {
    return YouTubePlayerState(
      status: status ?? this.status,
      currentPlaylist: currentPlaylist ?? this.currentPlaylist,
      config: config ?? this.config,
      currentPosition: currentPosition ?? this.currentPosition,
      totalDuration: totalDuration ?? this.totalDuration,
      isMuted: isMuted ?? this.isMuted,
      volume: volume ?? this.volume,
      isFullscreen: isFullscreen ?? this.isFullscreen,
      currentMode: currentMode ?? this.currentMode,
      errorMessage: errorMessage ?? this.errorMessage,
      isBuffering: isBuffering ?? this.isBuffering,
    );
  }

  bool get isPlaying => status == PlayerStatus.playing;
  bool get isPaused => status == PlayerStatus.paused;
  bool get isReady => status == PlayerStatus.ready || status == PlayerStatus.playing || status == PlayerStatus.paused;
  bool get hasError => status == PlayerStatus.error;
  bool get isEnded => status == PlayerStatus.ended;

  bool get canPlay => isReady && !isPlaying;
  bool get canPause => isReady && isPlaying;
  bool get canSeek => isReady;

  double get progress => totalDuration.inMilliseconds > 0
      ? currentPosition.inMilliseconds / totalDuration.inMilliseconds
      : 0.0;

  @override
  List<Object?> get props => [
        status,
        currentPlaylist,
        config,
        currentPosition,
        totalDuration,
        isMuted,
        volume,
        isFullscreen,
        currentMode,
        errorMessage,
        isBuffering,
      ];
}
