import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/features/voice_party/utils/youtube_url_utils.dart';
import 'package:grandMastii/shared/widgets/app_text.dart' show AppText;
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class SynchronizedVideoPlayer extends StatefulWidget {
  const SynchronizedVideoPlayer({super.key});

  @override
  State<SynchronizedVideoPlayer> createState() =>
      _SynchronizedVideoPlayerState();
}

class _SynchronizedVideoPlayerState extends State<SynchronizedVideoPlayer> {
  // For reducing debug log spam
  String? _lastLoggedUrl;
  bool? _lastLoggedController;
  bool? _lastLoggedPlaying;
  bool? _lastControllerState;
  bool? _lastAdminState;

  // Minimize state
  bool _isMinimized = false;

  // Store controller for minimized player access
  YoutubePlayerController? _currentController;

  void _enterFullScreen(
    BuildContext context,
    YoutubePlayerController controller,
    bool isAdmin,
  ) {
    final videoId = _extractYouTubeVideoId(controller.initialVideoId);
    final currentPosition = controller.value.position;

    debugPrint(
      '🎥 Entering full screen - videoId: $videoId, position: $currentPosition',
    );

    // context.push(
    //   RoutePath.fullScreenVideo,
    //   extra: {
    //     'controller': controller,
    //     'isAdmin': isAdmin,
    //     'videoId': videoId,
    //     'startAt': currentPosition,
    //   },
    // ).then((_) {
    //   // Ensure portrait mode is restored when returning from full screen
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     SystemChrome.setPreferredOrientations([
    //       DeviceOrientation.portraitUp,
    //       DeviceOrientation.portraitDown,
    //     ]);
    //   });
    // });
  }

  @override
  void dispose() {
    // Controller is managed by the provider, don't dispose here
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    return Consumer(
      builder: (context, ref, child) {
        // Watch only fields that should remount/rebuild the player shell.
        // Watching full state (incl. position @50ms) was restarting the WebView.
        final url = ref.watch(
          audioSharingProvider.select((s) => s.currentAudioUrl),
        );
        final controller = ref.watch(
          audioSharingProvider.select((s) => s.youtubeController),
        );
        final isPlaying = ref.watch(
          audioSharingProvider.select((s) => s.isPlaying),
        );
        final isAdmin = ref.watch(
          audioSharingProvider.select((s) => s.isAdmin),
        );
        final audioNotifier = ref.read(audioSharingProvider.notifier);

        // Only log significant changes, not every rebuild
        if (_lastLoggedUrl != url ||
            _lastLoggedController != (controller != null) ||
            _lastLoggedPlaying != isPlaying) {
          debugPrint(
            '🎥 UI: Rebuilding - URL: $url, controller: ${controller != null}, isPlaying: $isPlaying',
          );
          _lastLoggedUrl = url;
          _lastLoggedController = controller != null;
          _lastLoggedPlaying = isPlaying;
        }

        // Don't show player if no video is loaded
        if (url == null) {
          if (_lastLoggedUrl != null) {
            debugPrint('🎥 UI: No video URL, hiding player');
            _lastLoggedUrl = null;
          }
          return const SizedBox.shrink();
        }

        // Extract video ID from URL
        final videoId = YoutubeUrlUtils.extractVideoId(url);
        if (videoId == null) {
          // Log once per bad URL — this widget rebuilds often.
          if (_lastLoggedUrl != url) {
            debugPrint('🎥 UI: Invalid video URL, hiding player: $url');
            _lastLoggedUrl = url;
          }
          return const SizedBox.shrink();
        }

        // Store controller for minimized player access
        _currentController = controller;

        // Only log when controller state changes
        if (_lastControllerState != (controller != null) ||
            _lastAdminState != isAdmin) {
          debugPrint(
            '🎥 UI: Controller check - controller: ${controller != null}, URL: $url, isAdmin: $isAdmin',
          );
          _lastControllerState = controller != null;
          _lastAdminState = isAdmin;
        }

        // Controller creation is handled by sync events - don't create during build

        // If still no controller, show loading
        if (controller == null) {
          debugPrint('🎥 UI: Still no controller, showing loading');
          return Container(
            height: ScreenSize.height / 4.5,
            decoration: BoxDecoration(
              color: AppColor.bottomNavDarkBg.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: AppColor.primary),
            ),
          );
        }

        // Update controller settings based on admin status
        // Note: We don't recreate the controller, just use the one from provider

        return Stack(
          children: [
            // Full video player - always rendered but hidden when minimized
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isMinimized ? 0.0 : 1.0,
              child: SizedBox(
                height: ScreenSize.height / 4.5,
                child: ClipRRect(
                  // borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      YoutubePlayer(
                        key: const ValueKey('room-youtube-player'),
                        controller: controller,
                        showVideoProgressIndicator: isAdmin,
                        progressIndicatorColor: AppColor.primary,
                        progressColors: isAdmin
                            ? ProgressBarColors(
                                playedColor: AppColor.primary,
                                handleColor: AppColor.primary.withValues(
                                  alpha: 0.8,
                                ),
                              )
                            : null,
                        onReady: () {
                          debugPrint(
                            '🎥 YouTube player ready for video: $videoId',
                          );
                          // audioNotifier.onYoutubePlayerWidgetReady();
                        },
                        onEnded: (metaData) {
                          debugPrint('🎥 YouTube video ended');
                          // Handle video end - could trigger next video in playlist
                        },
                      ),
                      // Overlay to prevent non-admin users from controlling the video
                      // if (!isAdmin)
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () {
                            if (!isAdmin) {
                              context.showIOSInfoDialog(
                                title: 'Access Denied',
                                message:
                                    'Only the host can control video playback.',
                                confirmText: 'OK',
                                onConfirm: () {
                                  context.pop();
                                },
                              );
                            } else {
                              if (isPlaying) {
                                audioNotifier.pause();
                              } else {
                                audioNotifier.play();
                              }
                            }
                          },
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                      // Control buttons (top right) - Minimize and Close - MUST BE LAST in Stack
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Minimize button
                            Material(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(20),
                              child: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _isMinimized = true;
                                  });
                                },
                                icon: Icon(
                                  Icons.minimize,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  size: 20,
                                ),
                                style: IconButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(36, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                tooltip: 'Minimize video player',
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Close/Stop button
                            Material(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(20),
                              child: IconButton(
                                onPressed: () {
                                  if (isAdmin) {
                                    // Admin can stop video for everyone
                                    audioNotifier.clearMedia();
                                  } else {
                                    // Regular users can only minimize (same as minimize button)
                                    setState(() {
                                      _isMinimized = true;
                                    });
                                  }
                                },
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  size: 20,
                                ),
                                style: IconButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(36, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                tooltip: isAdmin
                                    ? 'Stop video for all'
                                    : 'Minimize video player',
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Full screen button (bottom right corner) - only for admins
                      // if (isAdmin)
                      //   Positioned(
                      //     bottom: 8,
                      //     right: 8,
                      //     child: Container(
                      //       decoration: BoxDecoration(
                      //         color: Colors.black.withValues(alpha:0.7),
                      //         borderRadius: BorderRadius.circular(20),
                      //         border: Border.all(
                      //           color: Colors.white.withValues(alpha:0.3),
                      //           width: 1,
                      //         ),
                      //       ),
                      //       child: IconButton(
                      //         onPressed: () => _enterFullScreen(context, controller, isAdmin),
                      //         icon: Icon(
                      //           Icons.fullscreen,
                      //           color: Colors.white,
                      //           size: 20,
                      //         ),
                      //         constraints: const BoxConstraints(
                      //           minWidth: 40,
                      //           minHeight: 40,
                      //         ),
                      //         padding: EdgeInsets.zero,
                      //         tooltip: 'Enter full screen',
                      //       ),
                      //     ),
                      //   ),
                      // if (isAdmin) Container(),
                      // IconButton(
                      //   padding: EdgeInsets.zero,
                      //   onPressed: () => audioState.isPlaying
                      //       ? audioNotifier.pause()
                      //       : audioNotifier.play(),
                      //   icon: Icon(
                      //     audioState.isPlaying ? Icons.pause : Icons.play_arrow,
                      //     color: Colors.white,
                      //     size: 20,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ),

            // Minimized player overlay - only show when minimized
            if (_isMinimized) _buildMinimizedPlayer(),
          ],
        );
        //     borderRadius: BorderRadius.circular(12),
        //     border: Border.all(
        //       color: audioState.isAdmin
        //           ? AppColor.primary.withValues(alpha: 0.4)
        //           : Colors.transparent,
        //       width: 1,
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black.withValues(alpha: 0.1),
        //         blurRadius: 8,
        //         offset: const Offset(0, 2),
        //       ),
        //     ],
        //   ),
        //   child: Column(
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       // YouTube Player with optional overlay for non-admin users
        //       ClipRRect(
        //         borderRadius: BorderRadius.circular(12),
        //         child: SizedBox(
        //           height: 220, // Fixed height to prevent layout overflow
        //           width: double.infinity,
        //           child: Stack(
        //             children: [
        //               YoutubePlayer(
        //                 key: ValueKey(
        //                   controller.hashCode,
        //                 ), // Force rebuild when controller changes
        //                 controller: controller,
        //                 showVideoProgressIndicator:
        //                     isAdmin, // Only show progress for admin
        //                 progressIndicatorColor: AppColor.primary,
        //                 progressColors: isAdmin
        //                     ? ProgressBarColors(
        //                         // Only show progress colors for admin
        //                         playedColor: AppColor.primary,
        //                         handleColor: AppColor.primary.withValues(
        //                           alpha: 0.8,
        //                         ),
        //                       )
        //                     : null,
        //                 onReady: () {
        //                   // Player is ready
        //                   debugPrint(
        //                     '🎥 YouTube player ready for video: $videoId',
        //                   );
        //                 },
        //                 onEnded: (metaData) {
        //                   debugPrint('🎥 YouTube video ended');
        //                   // Handle video end - could trigger next video in playlist
        //                 },
        //               ),
        //               // Overlay to prevent non-admin users from controlling the video
        //               if (!isAdmin)
        //                 Positioned.fill(
        //                   child: GestureDetector(
        //                     onTap: () {
        //                       // Prevent any interaction
        //                     },
        //                     child: Container(color: Colors.transparent),
        //                   ),
        //                 ),
        //               if(isAdmin)
        //                 IconButton(
        //                   padding: EdgeInsets.zero,
        //                   onPressed: () => audioState.isPlaying
        //                       ? audioNotifier.pause()
        //                       : audioNotifier.play(),
        //                   icon: Icon(
        //                     audioState.isPlaying ? Icons.pause : Icons.play_arrow,
        //                     color: Colors.white,
        //                     size: 20,
        //                   ),
        //                 ),
        //             ],
        //           ),
        //         ),
        //       ),
        //
        //       // Host indicator
        //       //       horizontal: AppSpacing.sm,
        //       //       vertical: AppSpacing.xs,
        //       //     ),
        //       //     child: Row(
        //       //       children: [
        //       //         // Play/Pause button
        //       //         Container(
        //       //           width: 40,
        //       //           height: 40,
        //       //           decoration: BoxDecoration(
        //       //             color: AppColor.primary,
        //       //             shape: BoxShape.circle,
        //       //             boxShadow: [
        //       //               BoxShadow(
        //       //                 color: AppColor.primary.withValues(alpha:0.3),
        //       //                 blurRadius: 6,
        //       //                 offset: const Offset(0, 2),
        //       //               ),
        //       //             ],
        //       //           ),
        //       //           child: IconButton(
        //       //             padding: EdgeInsets.zero,
        //       //             onPressed: () => audioState.isPlaying
        //       //                 ? audioNotifier.pause()
        //       //                 : audioNotifier.play(),
        //       //             icon: Icon(
        //       //               audioState.isPlaying
        //       //                   ? Icons.pause
        //       //                   : Icons.play_arrow,
        //       //               color: Colors.white,
        //       //               size: 20,
        //       //             ),
        //       //           ),
        //       //         ),
        //
        //       //         AppSpacing.sizedBoxSm,
        //
        //       //         // Video title (commented out)
        //       //       ],
        //       //     ),
        //       //   ),
        //       // ],
        //       // Container(
        //       //   padding: EdgeInsets.symmetric(
        //       //     horizontal: AppSpacing.sm,
        //       //     vertical: AppSpacing.xs,
        //       //   ),
        //       //   child: Row(
        //       //     children: [
        //       //       // Play/Pause button
        //       //       Container(
        //       //         width: 40,
        //       //         height: 40,
        //       //         decoration: BoxDecoration(
        //       //           color: AppColor.primary,
        //       //           shape: BoxShape.circle,
        //       //           boxShadow: [
        //       //             BoxShadow(
        //       //               color: AppColor.primary.withValues(alpha: 0.3),
        //       //               blurRadius: 6,
        //       //               offset: const Offset(0, 2),
        //       //             ),
        //       //           ],
        //       //         ),
        //       //         child: IconButton(
        //       //           padding: EdgeInsets.zero,
        //       //           onPressed: () => audioState.isPlaying
        //       //               ? audioNotifier.pause()
        //       //               : audioNotifier.play(),
        //       //           icon: Icon(
        //       //             audioState.isPlaying ? Icons.pause : Icons.play_arrow,
        //       //             color: Colors.white,
        //       //             size: 20,
        //       //           ),
        //       //         ),
        //       //       ),
        //       //
        //       //       AppSpacing.sizedBoxSm,
        //       //
        //       //       // Video title
        //       //       // Expanded(
        //       //       //   child: Column(
        //       //       //     crossAxisAlignment: CrossAxisAlignment.start,
        //       //       //     mainAxisSize: MainAxisSize.min,
        //       //       //     children: [
        //       //       //       AppText(
        //       //       //         audioState.title ?? 'YouTube Video',
        //       //       //         style: TextStyles.body(context).copyWith(
        //       //       //           color: AppColor.white,
        //       //       //           fontWeight: FontWeight.w600,
        //       //       //           fontSize: 14,
        //       //       //         ),
        //       //       //         maxLines: 1,
        //       //       //         overflow: TextOverflow.ellipsis,
        //       //       //       ),
        //       //       //       SizedBox(height: 2),
        //       //       //       Row(
        //       //       //         children: [
        //       //       //           // Progress bar
        //       //       //           Expanded(
        //       //       //             child: Container(
        //       //       //               height: 3,
        //       //       //               decoration: BoxDecoration(
        //       //       //                 color: AppColor.white.withValues(alpha:0.2),
        //       //       //                 borderRadius: BorderRadius.circular(1.5),
        //       //       //               ),
        //       //       //               child: FractionallySizedBox(
        //       //       //                 alignment: Alignment.centerLeft,
        //       //       //                 widthFactor:
        //       //       //                     audioState.duration != null &&
        //       //       //                         audioState
        //       //       //                                 .duration!
        //       //       //                                 .inMilliseconds >
        //       //       //                             0
        //       //       //                     ? audioState.position.inMilliseconds /
        //       //       //                           audioState
        //       //       //                               .duration!
        //       //       //                               .inMilliseconds
        //       //       //                     : 0.0,
        //       //       //                 child: Container(
        //       //       //                   decoration: BoxDecoration(
        //       //       //                     color: AppColor.primary,
        //       //       //                     borderRadius: BorderRadius.circular(
        //       //       //                       1.5,
        //       //       //                     ),
        //       //       //                   ),
        //       //       //                 ),
        //       //       //               ),
        //       //       //             ),
        //       //       //           ),
        //       //       //           AppSpacing.sizedBoxXs,
        //       //       //           // Time display
        //       //       //           AppText(
        //       //       //             _formatDuration(audioState.position),
        //       //       //             style: TextStyles.caption(context).copyWith(
        //       //       //               color: AppColor.white.withValues(alpha:0.7),
        //       //       //               fontSize: 11,
        //       //       //             ),
        //       //       //           ),
        //       //       //         ],
        //       //       //       ),
        //       //       //     ],
        //       //       //   ),
        //       //       // ),
        //       //
        //       //       // Host indicator
        //       //       Container(
        //       //         padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        //       //         decoration: BoxDecoration(
        //       //           color: AppColor.primary.withValues(alpha: 0.2),
        //       //           borderRadius: BorderRadius.circular(8),
        //       //         ),
        //       //         child: AppText(
        //       //           'HOST',
        //       //           style: TextStyles.caption(context).copyWith(
        //       //             color: AppColor.primary,
        //       //             fontWeight: FontWeight.w600,
        //       //             fontSize: 9,
        //       //           ),
        //       //         ),
        //       //       ),
        //       //     ],
        //       //   ),
        //       // ),
        //     ],
        //   ),
        // );
      },
    );
  }

  String? _extractYouTubeVideoId(String url) {
    return YoutubeUrlUtils.extractVideoId(url);
  }

  /// Builds the minimized video player showing actual video in small size
  Widget _buildMinimizedPlayer() {
    return Positioned(
      top: 20, // Moved higher up from 70 to 20
      right: 8,
      child: Material(
        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        elevation: 4,
        child: InkWell(
          onTap: () {
            setState(() {
              _isMinimized = false;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 140,
            height: 100,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  // Show the actual video in smaller size
                  if (_currentController != null)
                    YoutubePlayer(
                      key: const ValueKey('room-youtube-player-minimized'),
                      controller: _currentController!,
                      showVideoProgressIndicator: false,
                    ),

                  // Overlay with expand indicator
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.fullscreen,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 12,
                      ),
                    ),
                  ),

                  // Tap instruction overlay
                  Positioned(
                    bottom: 4,
                    left: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: AppText(
                        'Tap to expand',
                        style: TextStyles.caption(context).copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 8,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FullScreenVideoPlayer extends StatefulWidget {
  final YoutubePlayerController controller;
  final bool isAdmin;
  final String? videoId;
  final Duration? startAt;

  const FullScreenVideoPlayer({
    super.key,
    required this.controller,
    required this.isAdmin,
    this.videoId,
    this.startAt,
  });

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  late YoutubePlayerController _fullScreenController;

  // For reducing debug log spam
  bool? _lastReady;
  bool? _lastPlaying;

  @override
  void initState() {
    super.initState();

    // Create a new controller for full screen with the same video
    final videoId =
        widget.videoId ??
        _extractYouTubeVideoId(widget.controller.initialVideoId) ??
        '';
    final startAtSeconds = widget.startAt?.inSeconds ?? 0;

    debugPrint(
      '🎥 Creating full screen controller - videoId: $videoId, startAt: ${startAtSeconds}s',
    );

    if (videoId.isEmpty) {
      debugPrint('🎥 Error: No video ID available for full screen');
      return;
    }

    _fullScreenController = YoutubePlayerController(
      initialVideoId: startAtSeconds > 0
          ? '$videoId?t=$startAtSeconds'
          : videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        showLiveFullscreenButton: false,
        enableCaption: false,
        hideControls: !widget.isAdmin,
      ),
    );

    // Enter full screen mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Dispose the full screen controller
    _fullScreenController.dispose();

    // Exit full screen mode and restore portrait-only orientation for the app
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  String? _extractYouTubeVideoId(String? videoId) {
    if (videoId == null) return null;
    // If it contains '?t=', extract just the video ID part
    if (videoId.contains('?t=')) {
      return videoId.split('?t=')[0];
    }
    return videoId;
  }

  void _exitFullScreen(BuildContext context) {
    // Ensure orientation is restored before popping
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    // Check if controller was created successfully
    if (!mounted || !_fullScreenController.initialVideoId.isNotEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'Unable to load video',
            style: TextStyles.body(context).copyWith(color: Colors.white),
          ),
        ),
      );
    }

    // Only log significant changes
    if (_lastReady != _fullScreenController.value.isReady ||
        _lastPlaying != _fullScreenController.value.isPlaying) {
      debugPrint(
        '🎥 Full screen build - controller ready: ${_fullScreenController.value.isReady}, playing: ${_fullScreenController.value.isPlaying}, position: ${_fullScreenController.value.position}',
      );
      _lastReady = _fullScreenController.value.isReady;
      _lastPlaying = _fullScreenController.value.isPlaying;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen video player
          Positioned.fill(
            child: YoutubePlayer(
              controller: _fullScreenController,
              showVideoProgressIndicator: widget.isAdmin,
              progressIndicatorColor: AppColor.primary,
              progressColors: widget.isAdmin
                  ? ProgressBarColors(
                      playedColor: AppColor.primary,
                      handleColor: AppColor.primary.withValues(alpha: 0.8),
                    )
                  : null,
              onReady: () {
                debugPrint('🎥 Full screen YouTube player ready');
                // Controller is set to autoPlay: true, so it should start automatically
              },
              onEnded: (metaData) {
                debugPrint('🎥 Full screen YouTube video ended');
              },
            ),
          ),

          // Exit full screen button (top right corner)
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: IconButton(
                onPressed: () => _exitFullScreen(context),
                icon: Icon(
                  Icons.fullscreen_exit,
                  color: Colors.white,
                  size: 24,
                ),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: EdgeInsets.zero,
                tooltip: 'Exit full screen',
              ),
            ),
          ),

          // Overlay for non-admin users (prevents interaction but allows viewing)
          if (!widget.isAdmin)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  showInfoMessage(
                    context,
                    'Only the host can control video playback',
                  );
                  // Show message that only host can control
                },
                child: Container(color: Colors.transparent),
              ),
            ),
        ],
      ),
    );
  }
}
