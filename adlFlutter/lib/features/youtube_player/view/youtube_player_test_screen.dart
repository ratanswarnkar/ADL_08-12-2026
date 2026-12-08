import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youtube_playlist.dart';
import '../models/youtube_video.dart';
import '../models/youtube_player_config.dart';
import '../widgets/youtube_player_embedded.dart';
import '../widgets/youtube_playlist_manager.dart';
import '../providers/youtube_player_provider.dart';

class YouTubePlayerTestScreen extends ConsumerStatefulWidget {
  const YouTubePlayerTestScreen({super.key});

  @override
  ConsumerState<YouTubePlayerTestScreen> createState() => _YouTubePlayerTestScreenState();
}

class _YouTubePlayerTestScreenState extends ConsumerState<YouTubePlayerTestScreen> {
  static final YouTubePlaylist _testPlaylist = YouTubePlaylist(
    id: 'test_playlist',
    name: 'Test Videos',
    videos: [
      YouTubeVideo(
        id: 'dQw4w9WgXcQ', // Rick Roll - known working video
        title: 'Never Gonna Give You Up',
        thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
        channelName: 'Rick Astley',
        duration: const Duration(minutes: 3, seconds: 33),
      ),
      YouTubeVideo(
        id: '9bZkp7q19f0', // Gangnam Style - known working video
        title: 'PSY - GANGNAM STYLE',
        thumbnailUrl: 'https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg',
        channelName: 'officialpsy',
        duration: const Duration(minutes: 4, seconds: 13),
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

  bool _showPlayer = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('YouTube Player Test'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/youtube-iframe-test-screen'),
            child: const Text(
              'IFrame Test',
              style: TextStyle(color: Colors.white),
            ),
          ),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Simple controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() => _showPlayer = !_showPlayer);
                    if (_showPlayer) {
                      ref.read(youtubePlayerStateProvider.notifier).loadPlaylist(_testPlaylist);
                    }
                  },
                  child: Text(_showPlayer ? 'Hide Player' : 'Show Player'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Instructions
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Instructions:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('• Tap "Show Player" to load YouTube player'),
                  Text('• Use YouTube\'s built-in controls (play/pause/seek)'),
                  Text('• Tap player area to show/hide controls'),
                  Text('• Videos will autoplay when loaded'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Player area
            if (_showPlayer)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: YouTubePlayerEmbedded(
                      playlist: _testPlaylist,
                      config: const YouTubePlayerConfig(
                        autoPlay: true,
                        showControls: true,
                      ),
                      onClose: () => setState(() => _showPlayer = false),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      'Tap "Show Player" to load YouTube player',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
