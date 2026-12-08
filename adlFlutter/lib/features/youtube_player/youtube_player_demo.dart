// YouTube Player Demo and Usage Examples
//
// This file demonstrates how to use the YouTube player components
// in your Flutter app. Copy and adapt these examples as needed.

import 'package:grandMastii/features/voice_party/widgets/youtube_player_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'youtube_player.dart';

// Example 1: Basic YouTube Player Screen
class BasicYouTubePlayerExample extends StatelessWidget {
  const BasicYouTubePlayerExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Create a simple playlist
    final playlist = YouTubePlaylist(
      id: 'demo_playlist',
      name: 'Demo Videos',
      videos: [

        YouTubeVideo(
          id: '5jxOSWgUgX0',
          title: 'Sample Video 1',
          thumbnailUrl: 'https://img.youtube.com/vi/5jxOSWgUgX0/maxresdefault.jpg',
          channelName: 'Unknown Channel',
          duration: const Duration(minutes: 3, seconds: 0),
        ),
        YouTubeVideo(
          id: 'dsU7suOjiTU',
          title: 'Sample Video 2',
          thumbnailUrl: 'https://img.youtube.com/vi/dsU7suOjiTU/maxresdefault.jpg',
          channelName: 'Unknown Channel',
          duration: const Duration(minutes: 3, seconds: 0),
        ),
      ],
    );

    return YouTubePlayerScreen(
      initialPlaylist: playlist,
      config: const YouTubePlayerConfig(
        autoPlay: true,
        showControls: true,
        showFullscreenButton: true,
      ),
      onClose: () => Navigator.of(context).pop(),
    );
  }
}

// Example 2: Embedded YouTube Player Widget
class EmbeddedYouTubePlayerExample extends StatelessWidget {
  const EmbeddedYouTubePlayerExample({super.key});

  @override
  Widget build(BuildContext context) {
    final playlist = YouTubePlaylist(
      id: 'embedded_demo',
      name: 'Embedded Demo',
      videos: [
        YouTubeVideo(
          id: 'dQw4w9WgXcQ',
          title: 'Never Gonna Give You Up',
          thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
          channelName: 'Rick Astley',
          duration: const Duration(minutes: 3, seconds: 33),
        ),
        YouTubeVideo(
          id: '5jxOSWgUgX0',
          title: 'Sample Video 1',
          thumbnailUrl: 'https://img.youtube.com/vi/5jxOSWgUgX0/maxresdefault.jpg',
          channelName: 'Unknown Channel',
          duration: const Duration(minutes: 3, seconds: 0),
        ),
        YouTubeVideo(
          id: 'dsU7suOjiTU',
          title: 'Sample Video 2',
          thumbnailUrl: 'https://img.youtube.com/vi/dsU7suOjiTU/maxresdefault.jpg',
          channelName: 'Unknown Channel',
          duration: const Duration(minutes: 3, seconds: 0),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Embedded YouTube Player')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            YouTubePlayerEmbedded(
              playlist: playlist,
              width: double.infinity,
              height: 200,
              borderRadius: BorderRadius.circular(12),
              onClose: () {
                // Handle close if needed
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'This is an embedded YouTube player that can be used within any screen.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Example 3: Full Featured YouTube Player with Custom Controls
class FullFeaturedYouTubePlayerExample extends ConsumerStatefulWidget {
  const FullFeaturedYouTubePlayerExample({super.key});

  @override
  ConsumerState<FullFeaturedYouTubePlayerExample> createState() => _FullFeaturedYouTubePlayerExampleState();
}

class _FullFeaturedYouTubePlayerExampleState extends ConsumerState<FullFeaturedYouTubePlayerExample> {
  late YouTubePlaylist _playlist;

  @override
  void initState() {
    super.initState();

    // Create a playlist with multiple videos
    _playlist = YouTubePlaylist(
      id: 'full_featured_demo',
      name: 'Music Playlist',
      videos: [
        YouTubeVideo(
          id: 'dQw4w9WgXcQ',
          title: 'Never Gonna Give You Up',
          thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
          channelName: 'Rick Astley',
          duration: const Duration(minutes: 3, seconds: 33),
        ),
        YouTubeVideo(
          id: '9bZkp7q19f0',
          title: 'PSY - GANGNAM STYLE',
          thumbnailUrl: 'https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg',
          channelName: 'officialpsy',
          duration: const Duration(minutes: 4, seconds: 13),
        ),
        YouTubeVideo(
          id: 'kJQP7kiw5Fk',
          title: 'Despacito',
          thumbnailUrl: 'https://img.youtube.com/vi/kJQP7kiw5Fk/maxresdefault.jpg',
          channelName: 'Luis Fonsi',
          duration: const Duration(minutes: 4, seconds: 42),
        ),
        YouTubeVideo(
          id: '5jxOSWgUgX0',
          title: 'Sample Video 1',
          thumbnailUrl: 'https://img.youtube.com/vi/5jxOSWgUgX0/maxresdefault.jpg',
          channelName: 'Unknown Channel',
          duration: const Duration(minutes: 3, seconds: 0),
        ),
        YouTubeVideo(
          id: 'dsU7suOjiTU',
          title: 'Sample Video 2',
          thumbnailUrl: 'https://img.youtube.com/vi/dsU7suOjiTU/maxresdefault.jpg',
          channelName: 'Unknown Channel',
          duration: const Duration(minutes: 3, seconds: 0),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(youtubePlayerStateProvider);

    return YouTubeFullscreenOverlay(
      config: const YouTubePlayerConfig(
        autoPlay: true,
        showControls: true,
        showFullscreenButton: true,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Full Featured YouTube Player'),
          actions: [
            IconButton(
              icon: const Icon(Icons.playlist_play),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => Container(
                    height: MediaQuery.of(context).size.height * 0.7,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: const YouTubePlaylistManager(),
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Player area
            Container(
              height: 250,
              margin: const EdgeInsets.all(16),
              child: YouTubePlayerEmbedded(
                playlist: _playlist,
                config: const YouTubePlayerConfig(
                  autoPlay: true,
                  showControls: true,
                ),
              ),
            ),

            // Custom controls
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Progress info
                  Text(
                    '${playerState.currentPlaylist?.currentVideo?.title ?? 'No video'}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Playing: ${playerState.isPlaying ? 'Yes' : 'No'} | '
                    'Muted: ${playerState.isMuted ? 'Yes' : 'No'} | '
                    'Shuffle: ${playerState.currentPlaylist?.isShuffleEnabled ?? false ? 'On' : 'Off'} | '
                    'Repeat: ${playerState.currentPlaylist?.isRepeatEnabled ?? false ? 'On' : 'Off'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  // Control buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: playerState.currentPlaylist?.hasPrevious ?? false
                            ? () => ref.read(youtubePlayerStateProvider.notifier).previousVideo()
                            : null,
                        icon: const Icon(Icons.skip_previous),
                        label: const Text('Previous'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: playerState.canPlay
                            ? () => ref.read(youtubePlayerStateProvider.notifier).play()
                            : playerState.canPause
                                ? () => ref.read(youtubePlayerStateProvider.notifier).pause()
                                : null,
                        icon: Icon(playerState.isPlaying ? Icons.pause : Icons.play_arrow),
                        label: Text(playerState.isPlaying ? 'Pause' : 'Play'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: playerState.currentPlaylist?.hasNext ?? false
                            ? () => ref.read(youtubePlayerStateProvider.notifier).nextVideo()
                            : null,
                        icon: const Icon(Icons.skip_next),
                        label: const Text('Next'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Additional controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => ref.read(youtubePlayerStateProvider.notifier).toggleMute(),
                        child: Text(playerState.isMuted ? 'Unmute' : 'Mute'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => ref.read(youtubePlayerStateProvider.notifier).toggleShuffle(),
                        child: Text('Shuffle ${playerState.currentPlaylist?.isShuffleEnabled ?? false ? 'Off' : 'On'}'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => ref.read(youtubePlayerStateProvider.notifier).toggleRepeat(),
                        child: Text('Repeat ${playerState.currentPlaylist?.isRepeatEnabled ?? false ? 'Off' : 'On'}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => ref.read(youtubePlayerStateProvider.notifier).toggleFullscreen(),
          child: const Icon(Icons.fullscreen),
        ),
      ),
    );
  }
}

// Example 4: How to integrate into existing screens
class IntegrationExample extends StatelessWidget {
  const IntegrationExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Integration Example')),
      body: Stack(
        children: [
          // Your existing content here
          const Center(
            child: Text('Your existing screen content'),
          ),

          // Add YouTube player overlay
          const YouTubePlayerOverlay(),
        ],
      ),
    );
  }
}
