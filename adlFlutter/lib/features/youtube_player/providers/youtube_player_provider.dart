import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/youtube_player_config.dart';
import '../models/youtube_player_state.dart';
import '../models/youtube_playlist.dart';

final youtubePlayerConfigProvider = Provider<YouTubePlayerConfig>((ref) {
  return const YouTubePlayerConfig();
});

final youtubePlayerControllerProvider = NotifierProvider<YouTubePlayerControllerNotifier, YoutubePlayerController?>(YouTubePlayerControllerNotifier.new);

class YouTubePlayerControllerNotifier extends Notifier<YoutubePlayerController?> {
  @override
  YoutubePlayerController? build() => null;

  void initialize(String videoId, {YouTubePlayerConfig? config}) {
    print('🎵 Creating YoutubePlayerController with videoId: $videoId');
    try {
      final controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: YoutubePlayerFlags(
          autoPlay: config?.autoPlay ?? false, // Use config or default to false
          mute: config?.mute ?? false,
          showLiveFullscreenButton: config?.showFullscreenButton ?? true,
          enableCaption: config?.enableCaption ?? false,
          forceHD: _getForceHDFromQuality(config?.initialQuality),
          hideControls: !(config?.showControls ?? true),
        ),
      );

      // Note: We'll manually update state when needed to avoid circular dependencies

      state = controller;
    } catch (e) {
      print('❌ Error initializing YouTube controller: $e');
      state = null;
    }
  }

  bool _getForceHDFromQuality(YouTubePlayerQuality? quality) {
    switch (quality) {
      case YouTubePlayerQuality.hd720:
      case YouTubePlayerQuality.hd1080:
      case YouTubePlayerQuality.hd1440:
      case YouTubePlayerQuality.hd2160:
        return true;
      default:
        return false;
    }
  }

  void disposeController() {
    state?.dispose();
    state = null;
  }
}

final youtubePlayerStateProvider = NotifierProvider<YouTubePlayerStateNotifier, YouTubePlayerState>(YouTubePlayerStateNotifier.new);

class YouTubePlayerStateNotifier extends Notifier<YouTubePlayerState> {

  @override
  YouTubePlayerState build() {
    final config = ref.watch(youtubePlayerConfigProvider);
    return YouTubePlayerState(config: config);
  }


  void loadPlaylist(YouTubePlaylist playlist) {
    state = state.copyWith(currentPlaylist: playlist);

    // Initialize controller if it doesn't exist
    var controllerNotifier = ref.read(youtubePlayerControllerProvider.notifier);
    if (playlist.currentVideo != null) {
      // Dispose of existing controller if it exists
      if (controllerNotifier.state != null) {
        controllerNotifier.disposeController();
      }

      // Add a small delay to ensure flutter_inappwebview is initialized
      Future.delayed(const Duration(milliseconds: 500), () {
        controllerNotifier.initialize(playlist.currentVideo!.id, config: state.config);
      });
    }
  }

  void play() {
    final controller = ref.read(youtubePlayerControllerProvider);
    controller?.play();
    // Update state to playing
    state = state.copyWith(status: PlayerStatus.playing);
  }

  void pause() {
    final controller = ref.read(youtubePlayerControllerProvider);
    controller?.pause();
    // Update state to paused
    state = state.copyWith(status: PlayerStatus.paused);
  }

  void seekTo(Duration position) {
    final controller = ref.read(youtubePlayerControllerProvider);
    controller?.seekTo(position);
    // Update position in state
    state = state.copyWith(currentPosition: position);
  }

  void setVolume(double volume) {
    final controller = ref.read(youtubePlayerControllerProvider);
    controller?.setVolume((volume * 100).toInt());
    // Update volume in state
    state = state.copyWith(volume: volume);
  }

  void toggleMute() {
    final controller = ref.read(youtubePlayerControllerProvider);
    if (controller != null) {
      if (state.isMuted) {
        controller.unMute();
      } else {
        controller.mute();
      }
    }
  }

  void nextVideo() {
    if (state.currentPlaylist?.hasNext ?? false) {
      final updatedPlaylist = state.currentPlaylist!.nextVideo();
      state = state.copyWith(currentPlaylist: updatedPlaylist);

      final controller = ref.read(youtubePlayerControllerProvider);
      if (controller != null && updatedPlaylist.currentVideo != null) {
        controller.load(updatedPlaylist.currentVideo!.id);
      }
    }
  }

  void previousVideo() {
    if (state.currentPlaylist?.hasPrevious ?? false) {
      final updatedPlaylist = state.currentPlaylist!.previousVideo();
      state = state.copyWith(currentPlaylist: updatedPlaylist);

      final controller = ref.read(youtubePlayerControllerProvider);
      if (controller != null && updatedPlaylist.currentVideo != null) {
        controller.load(updatedPlaylist.currentVideo!.id);
      }
    }
  }

  void toggleShuffle() {
    final playlist = state.currentPlaylist;
    if (playlist != null) {
      final updatedPlaylist = playlist.copyWith(isShuffleEnabled: !playlist.isShuffleEnabled);
      state = state.copyWith(currentPlaylist: updatedPlaylist);
    }
  }

  void toggleRepeat() {
    final playlist = state.currentPlaylist;
    if (playlist != null) {
      final updatedPlaylist = playlist.copyWith(isRepeatEnabled: !playlist.isRepeatEnabled);
      state = state.copyWith(currentPlaylist: updatedPlaylist);
    }
  }

  void toggleFullscreen() {
    state = state.copyWith(isFullscreen: !state.isFullscreen);
  }

  void setMode(YouTubePlayerMode mode) {
    state = state.copyWith(currentMode: mode);
  }

  void updateConfig(YouTubePlayerConfig config) {
    state = state.copyWith(config: config);
  }
}
