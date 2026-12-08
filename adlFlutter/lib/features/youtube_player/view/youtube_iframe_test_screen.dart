import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youtube_playlist.dart';
import '../models/youtube_video.dart';
import '../models/video_sync_state.dart';
import '../providers/video_sync_provider.dart';
import '../widgets/youtube_iframe_player.dart';
import '../widgets/admin_video_controls.dart';

class YouTubeIFrameTestScreen extends ConsumerStatefulWidget {
  const YouTubeIFrameTestScreen({super.key});

  @override
  ConsumerState<YouTubeIFrameTestScreen> createState() => _YouTubeIFrameTestScreenState();
}

class _YouTubeIFrameTestScreenState extends ConsumerState<YouTubeIFrameTestScreen> {
  static final YouTubePlaylist _testPlaylist = YouTubePlaylist(
    id: 'iframe_test_playlist',
    name: 'IFrame Test Videos',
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

  bool _showPlayer = false;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    // Set admin status for testing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(videoSyncProvider.notifier).setAdmin(_isAdmin);
    });
  }

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(videoSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('YouTube IFrame Test'),
        actions: [
          // Admin toggle
          Switch(
            value: _isAdmin,
            onChanged: (value) {
              setState(() => _isAdmin = value);
              ref.read(videoSyncProvider.notifier).setAdmin(value);
            },
            activeColor: Colors.red,
          ),
          const Text('Admin', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Role: ${_isAdmin ? 'ADMIN' : 'USER'}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isAdmin ? Colors.red : Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: syncState.isInSync ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          syncState.isInSync ? 'SYNCED' : 'OUT OF SYNC',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Player State: ${syncState.playerState.name.toUpperCase()}'),
                  Text('Current Time: ${syncState.currentTime.toStringAsFixed(1)}s'),
                  Text('Duration: ${syncState.duration.toStringAsFixed(1)}s'),
                  if (syncState.currentVideo != null)
                    Text('Current Video: ${syncState.currentVideo!.title}'),
                  Text('Last Action: ${syncState.lastActionByName}'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Control buttons
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() => _showPlayer = !_showPlayer);
                    if (_showPlayer && syncState.currentVideo == null) {
                      // Load first video if none loaded
                      ref.read(videoSyncProvider.notifier).loadVideo(_testPlaylist.videos[0]);
                    }
                  },
                  child: Text(_showPlayer ? 'Hide Player' : 'Show Player'),
                ),
                const SizedBox(width: 16),
                if (_isAdmin) ...[
                  ElevatedButton(
                    onPressed: syncState.playerState == VideoPlayerState.playing
                        ? () => ref.read(videoSyncProvider.notifier).pauseVideo()
                        : () => ref.read(videoSyncProvider.notifier).playVideo(),
                    child: Text(syncState.playerState == VideoPlayerState.playing ? 'Pause' : 'Play'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => _forceResync(),
                    child: const Text('Force Resync'),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            // Instructions
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Testing Instructions:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Toggle Admin switch to test admin controls'),
                  const Text('• Admin can control playback and see admin panel'),
                  const Text('• Users see synced playback without controls'),
                  const Text('• Test different videos from playlist'),
                  const Text('• Observe sync status and player state'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Player area
            if (_showPlayer)
              Expanded(
                child: Column(
                  children: [
                    // IFrame Player
                    YouTubeIFramePlayer(
                      video: syncState.currentVideo ?? _testPlaylist.videos[0],
                      autoPlay: false,
                      onPlayerEvent: (event, data) {
                        ref.read(videoSyncProvider.notifier).updatePlayerState(event, data);
                      },
                      onClose: () => setState(() => _showPlayer = false),
                    ),

                    // Admin controls (only shown to admin)
                    if (_isAdmin && syncState.currentVideo != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: AdminVideoControls(playlist: _testPlaylist),
                      ),
                  ],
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
                      'Tap "Show Player" to test YouTube IFrame player',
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

  void _forceResync() {
    // Force reload current video
    final currentVideo = ref.read(videoSyncProvider).currentVideo;
    if (currentVideo != null) {
      ref.read(videoSyncProvider.notifier).loadVideo(currentVideo);
    }
  }
}
