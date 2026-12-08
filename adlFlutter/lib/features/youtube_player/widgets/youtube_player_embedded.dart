import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/youtube_player_config.dart';
import '../models/youtube_playlist.dart';
import '../providers/youtube_player_provider.dart';

class YouTubePlayerEmbedded extends ConsumerStatefulWidget {
  final YouTubePlaylist? playlist;
  final YouTubePlayerConfig? config;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final VoidCallback? onClose;

  const YouTubePlayerEmbedded({
    super.key,
    this.playlist,
    this.config,
    this.width,
    this.height,
    this.borderRadius,
    this.onClose,
  });

  @override
  ConsumerState<YouTubePlayerEmbedded> createState() => _YouTubePlayerEmbeddedState();
}

class _YouTubePlayerEmbeddedState extends ConsumerState<YouTubePlayerEmbedded> {
  bool _playlistLoaded = false;

  @override
  void initState() {
    super.initState();

    // Initialize player with playlist
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.playlist != null && !_playlistLoaded) {
        ref.read(youtubePlayerStateProvider.notifier).loadPlaylist(widget.playlist!);
        _playlistLoaded = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(youtubePlayerControllerProvider);

    if (controller == null) {
      return Container(
        width: widget.width ?? double.infinity,
        height: widget.height ?? 200,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 200,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
        child: Stack(
          children: [
            // YouTube Player - using built-in controls only
            YoutubePlayer(
              controller: controller,
            ),

            // Close button
            if (widget.onClose != null)
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: widget.onClose,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
// 