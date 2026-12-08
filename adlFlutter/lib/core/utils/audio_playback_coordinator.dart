import 'package:just_audio/just_audio.dart';

/// Ensures that only one [AudioPlayer] instance plays audio at a time.
class AudioPlaybackCoordinator {
  AudioPlaybackCoordinator._();

  static final AudioPlaybackCoordinator instance =
      AudioPlaybackCoordinator._();

  AudioPlayer? _activePlayer;

  /// Pauses the currently active player (if any) before the provided [player]
  /// begins playback.
  Future<void> activate(AudioPlayer player) async {
    if (_activePlayer == player) return;
    if (_activePlayer != null) {
      try {
        await _activePlayer!.pause();
      } catch (_) {
        // Ignore pause failures on stale players.
      }
    }
    _activePlayer = player;
  }

  /// Clears the reference if the provided [player] was the active one.
  void release(AudioPlayer player) {
    if (_activePlayer == player) {
      _activePlayer = null;
    }
  }
}

