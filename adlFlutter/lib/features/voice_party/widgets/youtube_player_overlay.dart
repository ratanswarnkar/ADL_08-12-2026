import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../youtube_player/youtube_player.dart';

class YouTubePlayerOverlay extends ConsumerStatefulWidget {
  const YouTubePlayerOverlay({super.key});

  static final YouTubePlaylist _samplePlaylist = YouTubePlaylist(
    id: 'sample_playlist',
    name: 'Voice Party Videos',
    videos: [
      YouTubeVideo(
        id: 'dQw4w9WgXcQ', // Rick Roll - known working video
        title: 'Never Gonna Give You Up',
        thumbnailUrl:
            'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelName: 'Rick Astley',
        duration: const Duration(minutes: 3, seconds: 33),
      ),
      YouTubeVideo(
        id: '9bZkp7q19f0', // Gangnam Style - known working video
        title: 'PSY - GANGNAM STYLE',
        thumbnailUrl:
            'https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg',
        channelName: 'officialpsy',
        duration: const Duration(minutes: 4, seconds: 13),
      ),
      YouTubeVideo(
        id: '5jxOSWgUgX0',
        title: 'Sample Video 1',
        thumbnailUrl:
            'https://img.youtube.com/vi/5jxOSWgUgX0/maxresdefault.jpg',
        channelName: 'Unknown Channel',
        duration: const Duration(minutes: 3, seconds: 0),
      ),
      YouTubeVideo(
        id: 'dsU7suOjiTU',
        title: 'Sample Video 2',
        thumbnailUrl:
            'https://img.youtube.com/vi/dsU7suOjiTU/maxresdefault.jpg',
        channelName: 'Unknown Channel',
        duration: const Duration(minutes: 3, seconds: 0),
      ),
    ],
  );

  @override
  ConsumerState<YouTubePlayerOverlay> createState() =>
      _YouTubePlayerOverlayState();
}

class _YouTubePlayerOverlayState extends ConsumerState<YouTubePlayerOverlay> {
  bool _showPlayer = false;

  void _showYouTubePlayer() {
    setState(() {
      _showPlayer = true;
    });

    // Load sample playlist
    ref
        .read(youtubePlayerStateProvider.notifier)
        .loadPlaylist(YouTubePlayerOverlay._samplePlaylist);
  }

  void _hideYouTubePlayer() {
    setState(() {
      _showPlayer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return YouTubeFullscreenOverlay(
      config: const YouTubePlayerConfig(
        autoPlay: true,
        showControls: true,
        showFullscreenButton: true,
        initialMode: YouTubePlayerMode.portrait,
      ),
      child: Stack(
        children: [
          // Main content
          Container(), // Replace with your actual content
          // YouTube player button (floating action button style)
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              onPressed: _showYouTubePlayer,
              backgroundColor: Colors.red,
              child: const Icon(Icons.play_arrow, color: Colors.white),
            ),
          ),

          // YouTube player overlay
          if (_showPlayer)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.9),
                child: Column(
                  children: [
                    // Header with close button
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      color: Colors.black.withValues(alpha: 0.8),
                      child: Row(
                        children: [
                          const Text(
                            'YouTube Player',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: _hideYouTubePlayer,
                          ),
                        ],
                      ),
                    ),

                    // Player area
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        child: YouTubePlayerEmbedded(
                          playlist: YouTubePlayerOverlay._samplePlaylist,
                          config: const YouTubePlayerConfig(
                            autoPlay: true,
                            showControls: true,
                          ),
                          onClose: _hideYouTubePlayer,
                        ),
                      ),
                    ),

                    // Bottom controls
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.black.withValues(alpha: 0.8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildQuickAction(
                            icon: Icons.playlist_play,
                            label: 'Playlist',
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.7,
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  child: const YouTubePlaylistManager(),
                                ),
                              );
                            },
                          ),
                          _buildQuickAction(
                            icon: Icons.fullscreen,
                            label: 'Fullscreen',
                            onTap: () {
                              ref
                                  .read(youtubePlayerStateProvider.notifier)
                                  .toggleFullscreen();
                            },
                          ),
                          _buildQuickAction(
                            icon: Icons.shuffle,
                            label: 'Shuffle',
                            onTap: () {
                              ref
                                  .read(youtubePlayerStateProvider.notifier)
                                  .toggleShuffle();
                            },
                          ),
                          _buildQuickAction(
                            icon: Icons.repeat,
                            label: 'Repeat',
                            onTap: () {
                              ref
                                  .read(youtubePlayerStateProvider.notifier)
                                  .toggleRepeat();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
