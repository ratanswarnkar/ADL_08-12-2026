import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youtube_playlist.dart';
import '../models/youtube_video.dart';
import '../providers/youtube_player_provider.dart';

class YouTubePlaylistManager extends ConsumerWidget {
  const YouTubePlaylistManager({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(youtubePlayerStateProvider);
    final playlist = playerState.currentPlaylist;

    if (playlist == null || playlist.videos.isEmpty) {
      return const Center(
        child: Text(
          'No playlist loaded',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return Container(
      color: Colors.black.withValues(alpha:0.9),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white24, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    playlist.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // Playlist items
          Expanded(
            child: ListView.builder(
              itemCount: playlist.videos.length,
              itemBuilder: (context, index) {
                final video = playlist.videos[index];
                final isCurrentVideo = index == playlist.currentIndex;

                return ListTile(
                  leading: Container(
                    width: 80,
                    height: 45,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      image: DecorationImage(
                        image: NetworkImage(video.thumbnailUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: isCurrentVideo
                        ? Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha:0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    video.title,
                    style: TextStyle(
                      color: isCurrentVideo ? Colors.red : Colors.white,
                      fontWeight: isCurrentVideo ? FontWeight.bold : FontWeight.normal,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    video.channelName,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha:0.7),
                    ),
                  ),
                  trailing: Text(
                    _formatDuration(video.duration),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha:0.7),
                    ),
                  ),
                  onTap: () {
                    // Create new playlist with updated index
                    final updatedPlaylist = playlist.copyWith(currentIndex: index);
                    ref.read(youtubePlayerStateProvider.notifier).loadPlaylist(updatedPlaylist);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),

          // Footer with playlist controls
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white24, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  icon: playlist.isShuffleEnabled ? Icons.shuffle : Icons.shuffle_outlined,
                  label: 'Shuffle',
                  isActive: playlist.isShuffleEnabled,
                  onPressed: () {
                    ref.read(youtubePlayerStateProvider.notifier).toggleShuffle();
                  },
                ),
                _buildControlButton(
                  icon: playlist.isRepeatEnabled ? Icons.repeat_one : Icons.repeat,
                  label: 'Repeat',
                  isActive: playlist.isRepeatEnabled,
                  onPressed: () {
                    ref.read(youtubePlayerStateProvider.notifier).toggleRepeat();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.red : Colors.white,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.red : Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}
