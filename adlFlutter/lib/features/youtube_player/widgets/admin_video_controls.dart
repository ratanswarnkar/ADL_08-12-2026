import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/video_sync_state.dart';
import '../models/youtube_playlist.dart';
import '../models/youtube_video.dart';
import '../providers/video_sync_provider.dart';

class AdminVideoControls extends ConsumerWidget {
  final YouTubePlaylist playlist;

  const AdminVideoControls({
    super.key,
    required this.playlist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(videoSyncProvider);

    if (!syncState.isAdmin) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha:0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                color: Colors.red,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Admin Controls',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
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

          const SizedBox(height: 16),

          // Current video info
          if (syncState.currentVideo != null)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      syncState.currentVideo!.thumbnailUrl,
                      width: 40,
                      height: 30,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 40,
                        height: 30,
                        color: Colors.grey,
                        child: const Icon(Icons.video_library, size: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          syncState.currentVideo!.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          syncState.currentVideo!.channelName,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha:0.7),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Previous video
              IconButton(
                onPressed: playlist.hasPrevious ? () => _previousVideo(ref) : null,
                icon: Icon(
                  Icons.skip_previous,
                  color: playlist.hasPrevious ? Colors.white : Colors.white.withValues(alpha:0.3),
                  size: 32,
                ),
              ),

              const SizedBox(width: 16),

              // Play/Pause
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () => _togglePlayPause(ref),
                  icon: Icon(
                    syncState.playerState == VideoPlayerState.playing
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Next video
              IconButton(
                onPressed: playlist.hasNext ? () => _nextVideo(ref) : null,
                icon: Icon(
                  Icons.skip_next,
                  color: playlist.hasNext ? Colors.white : Colors.white.withValues(alpha:0.3),
                  size: 32,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Seek bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Slider(
                  value: syncState.currentTime.clamp(0.0, syncState.duration),
                  min: 0.0,
                  max: syncState.duration > 0 ? syncState.duration : 1.0,
                  onChanged: (value) => _seekVideo(ref, value),
                  activeColor: Colors.red,
                  inactiveColor: Colors.white.withValues(alpha:0.3),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(syncState.currentTime),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      _formatDuration(syncState.duration),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Playlist selector
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              itemCount: playlist.videos.length,
              itemBuilder: (context, index) {
                final video = playlist.videos[index];
                final isCurrent = index == playlist.currentIndex;

                return ListTile(
                  dense: true,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      video.thumbnailUrl,
                      width: 40,
                      height: 30,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 40,
                        height: 30,
                        color: Colors.grey,
                        child: const Icon(Icons.video_library, size: 16),
                      ),
                    ),
                  ),
                  title: Text(
                    video.title,
                    style: TextStyle(
                      color: isCurrent ? Colors.red : Colors.white,
                      fontSize: 12,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    video.channelName,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha:0.7),
                      fontSize: 10,
                    ),
                  ),
                  onTap: () => _loadVideo(ref, video),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Connected users count
          Text(
            '${syncState.connectedUsers.length} users watching',
            style: TextStyle(
              color: Colors.white.withValues(alpha:0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _togglePlayPause(WidgetRef ref) {
    final syncState = ref.read(videoSyncProvider);
    if (syncState.playerState == VideoPlayerState.playing) {
      ref.read(videoSyncProvider.notifier).pauseVideo();
    } else {
      ref.read(videoSyncProvider.notifier).playVideo();
    }
  }

  void _seekVideo(WidgetRef ref, double position) {
    ref.read(videoSyncProvider.notifier).seekVideo(position);
  }

  void _nextVideo(WidgetRef ref) {
    // For now, just load the next video from playlist by index
    // TODO: Implement proper playlist navigation
    final currentIndex = 0; // Get from state
    if (currentIndex < playlist.videos.length - 1) {
      ref.read(videoSyncProvider.notifier).loadVideo(playlist.videos[currentIndex + 1]);
    }
  }

  void _previousVideo(WidgetRef ref) {
    // For now, just load the previous video from playlist by index
    // TODO: Implement proper playlist navigation
    final currentIndex = 0; // Get from state
    if (currentIndex > 0) {
      ref.read(videoSyncProvider.notifier).loadVideo(playlist.videos[currentIndex - 1]);
    }
  }

  void _loadVideo(WidgetRef ref, YouTubeVideo video) {
    ref.read(videoSyncProvider.notifier).loadVideo(video);
  }

  String _formatDuration(double seconds) {
    final duration = Duration(seconds: seconds.toInt());
    final minutes = duration.inMinutes;
    final secs = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
