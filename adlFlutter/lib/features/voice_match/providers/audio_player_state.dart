enum AudioPlayerStatus {
  idle,
  loading,
  playing,
  paused,
  stopped,
  error,
}

class AudioPlayerState {
  final AudioPlayerStatus status;
  final String? currentUrl;
  final Duration position;
  final Duration duration;
  final double volume;
  final bool isMuted;
  final String? errorMessage;

  const AudioPlayerState({
    this.status = AudioPlayerStatus.idle,
    this.currentUrl,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.volume = 1.0,
    this.isMuted = false,
    this.errorMessage,
  });

  AudioPlayerState copyWith({
    AudioPlayerStatus? status,
    String? currentUrl,
    Duration? position,
    Duration? duration,
    double? volume,
    bool? isMuted,
    String? errorMessage,
  }) {
    return AudioPlayerState(
      status: status ?? this.status,
      currentUrl: currentUrl ?? this.currentUrl,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      volume: volume ?? this.volume,
      isMuted: isMuted ?? this.isMuted,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isPlaying => status == AudioPlayerStatus.playing;
  bool get isLoading => status == AudioPlayerStatus.loading;
  bool get hasError => status == AudioPlayerStatus.error;
}

