import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youtube_player_state.dart';
import '../providers/youtube_player_provider.dart';

class YouTubePlayerControls extends ConsumerStatefulWidget {
  final VoidCallback? onClose;

  const YouTubePlayerControls({
    super.key,
    this.onClose,
  });

  @override
  ConsumerState<YouTubePlayerControls> createState() => _YouTubePlayerControlsState();
}

class _YouTubePlayerControlsState extends ConsumerState<YouTubePlayerControls>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _controlsVisible = true;
  bool _showVolumeSlider = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleControlsVisibility() {
    setState(() {
      _controlsVisible = !_controlsVisible;
      if (_controlsVisible) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(youtubePlayerStateProvider);
    final playerNotifier = ref.read(youtubePlayerStateProvider.notifier);

    return GestureDetector(
      onTap: _toggleControlsVisibility,
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            // Semi-transparent overlay
            Container(
              color: Colors.black.withValues(alpha:0.3),
            ),

            // Controls
            FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Top controls (video info)
                  if (playerState.currentPlaylist?.currentVideo != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.black.withValues(alpha:0.7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            playerState.currentPlaylist!.currentVideo!.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            playerState.currentPlaylist!.currentVideo!.channelName,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha:0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Spacer
                  const Spacer(),

                  // Progress bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: Colors.black.withValues(alpha:0.7),
                    child: Column(
                      children: [
                        // Progress slider
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                          ),
                          child: Slider(
                            value: playerState.progress,
                            onChanged: playerState.canSeek
                                ? (value) {
                                    final position = Duration(
                                      milliseconds: (value * playerState.totalDuration.inMilliseconds).toInt(),
                                    );
                                    playerNotifier.seekTo(position);
                                  }
                                : null,
                            activeColor: Colors.red,
                            inactiveColor: Colors.white.withValues(alpha:0.3),
                          ),
                        ),

                        // Time indicators
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(playerState.currentPosition),
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                            Text(
                              _formatDuration(playerState.totalDuration),
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Main controls
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.black.withValues(alpha:0.7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Previous button
                        IconButton(
                          icon: Icon(
                            Icons.skip_previous,
                            color: (playerState.currentPlaylist?.hasPrevious ?? false)
                                ? Colors.white
                                : Colors.white.withValues(alpha:0.3),
                            size: 32,
                          ),
                          onPressed: (playerState.currentPlaylist?.hasPrevious ?? false)
                              ? () => playerNotifier.previousVideo()
                              : null,
                        ),

                        const SizedBox(width: 16),

                        // Play/Pause button
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              playerState.isPlaying ? Icons.pause : Icons.play_arrow,
                              color: Colors.black,
                              size: 32,
                            ),
                            onPressed: playerState.canPlay
                                ? () => playerNotifier.play()
                                : playerState.canPause
                                    ? () => playerNotifier.pause()
                                    : null,
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Next button
                        IconButton(
                          icon: Icon(
                            Icons.skip_next,
                            color: (playerState.currentPlaylist?.hasNext ?? false)
                                ? Colors.white
                                : Colors.white.withValues(alpha:0.3),
                            size: 32,
                          ),
                          onPressed: (playerState.currentPlaylist?.hasNext ?? false)
                              ? () => playerNotifier.nextVideo()
                              : null,
                        ),
                      ],
                    ),
                  ),

                  // Secondary controls
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.black.withValues(alpha:0.7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left side controls
                        Row(
                          children: [
                            // Volume control
                            GestureDetector(
                              onTap: () => playerNotifier.toggleMute(),
                              child: Icon(
                                playerState.isMuted ? Icons.volume_off : Icons.volume_up,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 16),

                            // Volume slider (expandable)
                            SizedBox(
                              width: _showVolumeSlider ? 100 : 0,
                              child: AnimatedOpacity(
                                opacity: _showVolumeSlider ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 2,
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
                                  ),
                                  child: Slider(
                                    value: playerState.volume,
                                    onChanged: (value) => playerNotifier.setVolume(value),
                                    activeColor: Colors.white,
                                    inactiveColor: Colors.white.withValues(alpha:0.3),
                                  ),
                                ),
                              ),
                            ),

                            if (!_showVolumeSlider)
                              IconButton(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.white,
                                ),
                                onPressed: () => setState(() => _showVolumeSlider = true),
                              ),

                            if (_showVolumeSlider)
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                onPressed: () => setState(() => _showVolumeSlider = false),
                              ),
                          ],
                        ),

                        // Right side controls
                        Row(
                          children: [
                            // Shuffle
                            IconButton(
                              icon: Icon(
                                Icons.shuffle,
                                color: (playerState.currentPlaylist?.isShuffleEnabled ?? false)
                                    ? Colors.red
                                    : Colors.white,
                                size: 20,
                              ),
                              onPressed: () => playerNotifier.toggleShuffle(),
                            ),

                            // Repeat
                            IconButton(
                              icon: Icon(
                                playerState.currentPlaylist?.isRepeatEnabled ?? false
                                    ? Icons.repeat_one
                                    : Icons.repeat,
                                color: (playerState.currentPlaylist?.isRepeatEnabled ?? false)
                                    ? Colors.red
                                    : Colors.white,
                                size: 20,
                              ),
                              onPressed: () => playerNotifier.toggleRepeat(),
                            ),

                            // Playlist indicator
                            if (playerState.currentPlaylist != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha:0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${(playerState.currentPlaylist!.currentIndex + 1)}/${playerState.currentPlaylist!.videos.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
