import 'dart:async';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:just_audio/just_audio.dart';
import 'package:state_notifier/state_notifier.dart';
import 'audio_player_state.dart';

class AudioPlayerController extends StateNotifier<AudioPlayerState> {
  AudioPlayerController() : super(const AudioPlayerState()) {
    _initAudioPlayer();
  }

  late AudioPlayer _audioPlayer;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  Timer? _positionTimer;

  // final List<String> audioUrls = [
  //   "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
  //   "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
  //   "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
  //   "https://samplelib.com/lib/preview/mp3/sample-3s.mp3",
  //   "https://samplelib.com/lib/preview/mp3/sample-6s.mp3",
  //   "https://samplelib.com/lib/preview/mp3/sample-15s.mp3",
  //   "https://samplelib.com/lib/preview/mp3/sample-30s.mp3",
  //   "https://files.freemusicarchive.org/storage-freemusicarchive-org/music/no_curator/Scott_Joplin/Scott_Joplin_The_Complete_Rags/Scott_Joplin_-_The_Entertainer.mp3",
  //   "https://files.freemusicarchive.org/storage-freemusicarchive-org/music/ccCommunity/Komiku/It_s_time_for_adventure/Komiku_-_12_-_Friends.mp3",
  //   "https://files.freemusicarchive.org/storage-freemusicarchive-org/music/Oddio_Overplay/Dee_Yan-Key/Syncopation/Dee_Yan-Key_-_07_-_Swinging_in_the_Rain.mp3",
  // ];

  void _initAudioPlayer() {
    _audioPlayer = AudioPlayer();
    _setupListeners();
  }

  void _setupListeners() {
    // Listen to position changes
    _positionSubscription = _audioPlayer.positionStream.listen((position) {
      if (mounted) {
        state = state.copyWith(position: position);

        // Check if audio has completed (position reached duration)
        if (state.duration > Duration.zero &&
            position >= state.duration &&
            state.status == AudioPlayerStatus.playing) {
          print('AudioPlayer: Position reached duration, marking as completed');
          state = state.copyWith(
            status: AudioPlayerStatus.idle,
            position: Duration.zero,
          );
        }
      }
    });

    // Listen to duration changes
    _durationSubscription = _audioPlayer.durationStream.listen((duration) {
      if (mounted) {
        state = state.copyWith(
          duration: duration ?? Duration.zero,
        );
      }
    });

    // Listen to player state changes
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((playerState) {
      if (mounted) {
        AudioPlayerStatus newStatus;
        switch (playerState.processingState) {
          case ProcessingState.idle:
            newStatus = AudioPlayerStatus.idle;
            break;
          case ProcessingState.loading:
            newStatus = AudioPlayerStatus.loading;
            break;
          case ProcessingState.ready:
            newStatus = playerState.playing
                ? AudioPlayerStatus.playing
                : AudioPlayerStatus.paused;
            break;
          case ProcessingState.buffering:
            newStatus = AudioPlayerStatus.loading;
            break;
          case ProcessingState.completed:
            // When audio completes, set to idle
            newStatus = AudioPlayerStatus.idle;
            break;
          default:
            newStatus = AudioPlayerStatus.idle;
        }

        // Debug logging
        print('AudioPlayer: processingState=${playerState.processingState}, playing=${playerState.playing}, newStatus=$newStatus');

        state = state.copyWith(status: newStatus);

        // Reset position when audio completes
        if (playerState.processingState == ProcessingState.completed) {
          state = state.copyWith(position: Duration.zero);
          print('AudioPlayer: Audio completed, resetting position and setting status to idle');
        }
      }
    });

    // Listen to errors
    _audioPlayer.playbackEventStream.listen(
      (event) {},
      onError: (error) {
        if (mounted) {
          state = state.copyWith(
            status: AudioPlayerStatus.error,
            errorMessage: error.toString(),
          );
        }
      },
    );
  }

  /// Play a random audio URL
  Future<void> playRandomAudio(String url) async {
    // if (audioUrls.isEmpty) return;

    // Stop current audio first
    await stop();

    // Small delay for smoother transition
    await Future.delayed(const Duration(milliseconds: 200));

    // final random = Random();
    // final randomUrl = audioUrls[random.nextInt(audioUrls.length)];
    await playAudio(url);
  }

  /// Play a specific audio URL
  Future<void> playAudio(String url) async {
    try {
      if (state.currentUrl == url && state.isPlaying) {
        return; // Already playing this audio
      }

      state = state.copyWith(
        status: AudioPlayerStatus.loading,
        currentUrl: url,
        errorMessage: null,
      );

      await _audioPlayer.setUrl(url);
      await _audioPlayer.play();

      state = state.copyWith(status: AudioPlayerStatus.playing);
    } catch (e) {
      state = state.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Pause the current audio
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      state = state.copyWith(status: AudioPlayerStatus.paused);
    } catch (e) {
      state = state.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Resume the paused audio
  Future<void> resume() async {
    try {
      await _audioPlayer.play();
      state = state.copyWith(status: AudioPlayerStatus.playing);
    } catch (e) {
      state = state.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Stop the current audio
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      state = state.copyWith(
        status: AudioPlayerStatus.stopped,
        position: Duration.zero,
      );
    } catch (e) {
      state = state.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Seek to a specific position
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      state = state.copyWith(position: position);
    } catch (e) {
      state = state.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Set volume (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    try {
      final clampedVolume = volume.clamp(0.0, 1.0);
      await _audioPlayer.setVolume(clampedVolume);
      state = state.copyWith(volume: clampedVolume);
    } catch (e) {
      state = state.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Toggle mute
  Future<void> toggleMute() async {
    if (state.isMuted) {
      await setVolume(state.volume);
      state = state.copyWith(isMuted: false);
    } else {
      await setVolume(0.0);
      state = state.copyWith(isMuted: true);
    }
  }

  /// Dispose resources
  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _positionTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

final audioPlayerProvider =
    StateNotifierProvider<AudioPlayerController, AudioPlayerState>(
  (ref) => AudioPlayerController(),
);

