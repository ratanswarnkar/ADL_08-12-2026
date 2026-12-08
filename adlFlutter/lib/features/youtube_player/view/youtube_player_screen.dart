import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/youtube_player_config.dart';
import '../models/youtube_playlist.dart';
import '../providers/youtube_player_provider.dart';
import '../widgets/youtube_player_controls.dart';

class YouTubePlayerScreen extends ConsumerStatefulWidget {
  final YouTubePlaylist? initialPlaylist;
  final YouTubePlayerConfig? config;
  final bool showControls;
  final VoidCallback? onClose;

  const YouTubePlayerScreen({
    super.key,
    this.initialPlaylist,
    this.config,
    this.showControls = true,
    this.onClose,
  });

  @override
  ConsumerState<YouTubePlayerScreen> createState() => _YouTubePlayerScreenState();
}

class _YouTubePlayerScreenState extends ConsumerState<YouTubePlayerScreen> {

  @override
  void initState() {
    super.initState();

    // Initialize with the first video if playlist provided
    final videoId = widget.initialPlaylist?.currentVideo?.id ?? 'dQw4w9WgXcQ'; // Default video
    final config = widget.config ?? const YouTubePlayerConfig();

    // Initialize the controller through the provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(youtubePlayerControllerProvider.notifier).initialize(videoId, config: config);

      if (widget.initialPlaylist != null) {
        ref.read(youtubePlayerStateProvider.notifier).loadPlaylist(widget.initialPlaylist!);
      }
    });

    // Set preferred orientations based on config
    _setOrientations(config.initialMode);
  }

  void _setOrientations(YouTubePlayerMode mode) {
    switch (mode) {
      case YouTubePlayerMode.portrait:
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
        break;
      case YouTubePlayerMode.landscape:
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        break;
      case YouTubePlayerMode.fullscreen:
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        break;
    }
  }

  @override
  void dispose() {
    // Reset orientations when leaving
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(youtubePlayerControllerProvider);
    final playerState = ref.watch(youtubePlayerStateProvider);

    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // YouTube Player
          YoutubePlayer(
            controller: controller,
            showVideoProgressIndicator: playerState.config.showVideoProgressIndicator,
            progressIndicatorColor: playerState.config.progressBarColor ?? Colors.red,
            progressColors: ProgressBarColors(
              playedColor: playerState.config.progressBarColor ?? Colors.red,
              handleColor: Colors.redAccent,
            ),
            onReady: () {
              // Player is ready
            },
            onEnded: (metaData) {
              // Handle video end - auto-play next if available
              if (playerState.currentPlaylist?.hasNext ?? false) {
                ref.read(youtubePlayerStateProvider.notifier).nextVideo();
              }
            },
          ),

          // Custom Controls Overlay
          if (widget.showControls)
            YouTubePlayerControls(
              onClose: widget.onClose,
            ),

          // Fullscreen toggle button
          if (playerState.config.showFullscreenButton && !playerState.isFullscreen)
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: Icon(
                  playerState.isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  ref.read(youtubePlayerStateProvider.notifier).toggleFullscreen();
                  _setOrientations(
                    playerState.isFullscreen ? YouTubePlayerMode.portrait : YouTubePlayerMode.fullscreen,
                  );
                },
              ),
            ),

          // Close button for embedded player
          if (widget.onClose != null)
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: widget.onClose,
              ),
            ),
        ],
      ),
    );
  }
}
