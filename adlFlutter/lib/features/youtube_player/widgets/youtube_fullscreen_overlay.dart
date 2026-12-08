import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youtube_player_config.dart';
import '../models/youtube_player_state.dart';
import '../providers/youtube_player_provider.dart';
import '../view/youtube_player_screen.dart';

class YouTubeFullscreenOverlay extends ConsumerStatefulWidget {
  final Widget child;
  final YouTubePlayerConfig? config;

  const YouTubeFullscreenOverlay({
    super.key,
    required this.child,
    this.config,
  });

  @override
  ConsumerState<YouTubeFullscreenOverlay> createState() => _YouTubeFullscreenOverlayState();
}

class _YouTubeFullscreenOverlayState extends ConsumerState<YouTubeFullscreenOverlay> {
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();

    // Listen to fullscreen state changes
    ref.listenManual<YouTubePlayerState>(youtubePlayerStateProvider, (previous, next) {
      if (previous?.isFullscreen != next.isFullscreen) {
        setState(() {
          _isFullscreen = next.isFullscreen;
        });

        if (next.isFullscreen) {
          _enterFullscreen();
        } else {
          _exitFullscreen();
        }
      }
    });
  }

  void _enterFullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _exitFullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullscreen) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Fullscreen player
            const YouTubePlayerScreen(
              showControls: true,
            ),

            // Exit fullscreen button
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.fullscreen_exit,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () {
                  ref.read(youtubePlayerStateProvider.notifier).toggleFullscreen();
                },
              ),
            ),
          ],
        ),
      );
    }

    return widget.child;
  }

  @override
  void dispose() {
    // Reset orientations when disposing
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }
}
