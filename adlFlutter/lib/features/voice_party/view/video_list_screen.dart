import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/room_music.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_video_provider.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/loading_interaction_overlay.dart';

class VideoListScreen extends ConsumerStatefulWidget {
  final int roomId;

  const VideoListScreen({super.key, required this.roomId});

  @override
  ConsumerState<VideoListScreen> createState() => _VideoListScreenState();
}

class _VideoListScreenState extends ConsumerState<VideoListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch room videos when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(roomVideoProvider.notifier).fetchRoomVideos(widget.roomId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final videoState = ref.watch(roomVideoProvider);

    return LoadingInteractionOverlay(
      isBlocking: false,
      showIndicator: isPlaying,
      showGlassBarrier: isPlaying,
      loadingIndicatorColor: AppColor.white,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppImageBackground(
          child: SafeArea(
            top: true,
            bottom: true,
            child: Column(
            children: [
              Container(
                padding: EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    // Back button
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColor.white),
                      onPressed: () => context.pop(),
                    ),
                    // Title
                    Expanded(
                      child: Center(
                        child: AppText(
                          'Room Videos',
                          style: TextStyles.heading3(context).copyWith(color: AppColor.white),
                        ),
                      ),
                    ),
                    // Add video button
                    if (videoState.canAddMoreVideos)
                      IconButton(
                        icon: const Icon(Icons.add, color: AppColor.primary),
                        onPressed: () => _showAddVideoDialog(context, ref),
                        tooltip: 'Add Video',
                      )
                    else
                      SizedBox(width: 48), // Placeholder to balance the layout
                  ],
                ),
              ),

              // Room info header
                Container(
                  padding: EdgeInsets.all(AppSpacing.md),
                  color: AppColor.bottomNavDarkBg.withValues(alpha: 0.5),
                  child: Row(
                    children: [
                      Icon(Icons.video_library, color: AppColor.primary),
                      AppSpacing.sizedBoxMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'Room ${widget.roomId}',
                              style: TextStyles.body(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            AppText(
                              '${videoState.videoList.length}/10 videos added',
                              style: TextStyles.caption(context).copyWith(
                                color: AppColor.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Video list or empty state
                Expanded(
                  child: videoState.videoList.isEmpty
                      ? _buildEmptyState()
                      : _buildVideoList(videoState.videoList),
                ),

                // Loading overlay
                if (videoState.isLoading || videoState.isAddingVideo)
                  Container(
                    color: Colors.black.withValues(alpha: 0.5),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColor.white,
                        strokeWidth: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ),
      ),

    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 80,
            color: AppColor.white.withValues(alpha: 0.3),
          ),
          AppSpacing.sizedBoxLg,
          AppText(
            'No videos added yet',
            style: TextStyles.heading4(
              context,
            ).copyWith(color: AppColor.white.withValues(alpha: 0.7)),
          ),
          AppSpacing.sizedBoxMd,
          AppText(
            'Add YouTube videos to share with everyone in the room',
            style: TextStyles.body(
              context,
            ).copyWith(color: AppColor.white.withValues(alpha: 0.5)),
            textAlign: TextAlign.center,
          ),
          AppSpacing.sizedBoxLg,
          AppButton(
            text: 'Add video',
            borderRadius: 5,
            width: ScreenSize.width / 3,
            height: 45,
            isEnabled: true,
            onPressed: () {
              _showAddVideoDialog(context, ref);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVideoList(List<RoomMusic> videoList) {
    return ListView.builder(
      padding: EdgeInsets.all(AppSpacing.md),
      itemCount: videoList.length,
      itemBuilder: (context, index) {
        final video = videoList[index];
        return _VideoListItem(
          video: video,
          onPlay: () => _playVideo(video),
          onDelete: () {
            ref
                .read(roomVideoProvider.notifier)
                .deleteVideo(video.id)
                .then((_) {
                  if (context.mounted) {
                    showInfoMessage(context, 'Video deleted');
                  }
                })
                .catchError((e) {
                  if (context.mounted) {
                    showErrorMessage(context, 'Failed to delete video');
                  }
                });
          },
        );
      },
    );
  }

  void _showAddVideoDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.bottomNavDarkBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _AddVideoBottomSheet(roomId: widget.roomId),
    );
  }

  bool isPlaying = false;
  void _playVideo(RoomMusic video) async {
    setState(() {
      isPlaying = true;
    });
    final roomState = ref.read(roomSocketProvider);
    final audioSharingNotifier = ref.read(audioSharingProvider.notifier);

    // Check privileged roles (room owner, host, owner, admin)
    final isAdmin = roomState.roomState.canCurrentUserControlMedia();

    if (!isAdmin) {
      showInfoMessage(
        context,
        'Only room owner, host, admin, or owner role can control video playback',
      );
      setState(() {
        isPlaying = false;
      });
      return;
    }

    // Preserve current player — do not clear/reinit on every play tap.
    audioSharingNotifier.syncInitialState(
      roomState.currentRoomId,
      roomState.roomState.room?.hostId,
      roomState.roomState.currentUserId,
      roomType: roomState.roomState.room?.roomType,
      isMediaAdmin: roomState.roomState.canCurrentUserControlMedia(),
      preservePlayback: true,
    );

    try {
      final url = video.mediaUrl.trim();
      if (!url.contains('youtube') && !url.contains('youtu.be')) {
        throw Exception('Only YouTube videos can be played in video rooms');
      }

      await audioSharingNotifier.loadMedia(
        url,
        title: video.title,
        musicId: video.id,
      );

      // Start playing
      await audioSharingNotifier.play(video.id);
      if (!mounted) return;
      setState(() {
        isPlaying = false;
      });
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isPlaying = false;
      });
      showErrorMessage(context, 'Failed to play video: $e');
    }
  }
}

class _AddVideoBottomSheet extends ConsumerStatefulWidget {
  final int roomId;

  const _AddVideoBottomSheet({required this.roomId});

  @override
  ConsumerState<_AddVideoBottomSheet> createState() =>
      _AddVideoBottomSheetState();
}

class _AddVideoBottomSheetState extends ConsumerState<_AddVideoBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  bool _isAddingVideo = false;

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.95),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  AppText(
                    'Add YouTube Video',
                    style: TextStyles.heading4(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColor.white),
                  ),
                ],
              ),

              AppSpacing.sizedBoxMd,

              // Instructions
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: AppText(
                  'Enter a YouTube video URL and give it a name. The video will be added to the room for everyone to enjoy!',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.white),
                  textAlign: TextAlign.center,
                ),
              ),

              AppSpacing.sizedBoxLg,

              // Title input
              AppText(
                'Video Name',
                style: TextStyles.body(
                  context,
                ).copyWith(color: AppColor.white, fontWeight: FontWeight.w600),
              ),
              AppSpacing.sizedBoxSm,
              TextField(
                controller: _titleController,
                style: TextStyles.body(context).copyWith(color: AppColor.white),
                decoration: InputDecoration(
                  hintText: 'Enter video name',
                  hintStyle: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.white.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: AppColor.bottomNavDarkBg.withValues(alpha: 0.8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColor.primary),
                  ),
                ),
              ),

              AppSpacing.sizedBoxMd,

              // URL input
              AppText(
                'YouTube URL',
                style: TextStyles.body(
                  context,
                ).copyWith(color: AppColor.white, fontWeight: FontWeight.w600),
              ),
              AppSpacing.sizedBoxSm,
              TextField(
                controller: _urlController,
                style: TextStyles.body(context).copyWith(color: AppColor.white),
                decoration: InputDecoration(
                  hintText: 'https://www.youtube.com/watch?v=...',
                  hintStyle: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.white.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: AppColor.bottomNavDarkBg.withValues(alpha: 0.8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColor.primary),
                  ),
                ),
                keyboardType: TextInputType.url,
              ),

              AppSpacing.sizedBoxLg,

              // Add button
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Add Video',
                  isLoading: _isAddingVideo,
                  isEnabled:
                      !_isAddingVideo &&
                      _titleController.text.isNotEmpty &&
                      _urlController.text.isNotEmpty,
                  onPressed: _addVideo,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addVideo() async {
    if (_titleController.text.isEmpty || _urlController.text.isEmpty) {
      showInfoMessage(context, 'Please fill in both fields');
      return;
    }

    // Validate YouTube URL
    final videoId = _extractYouTubeVideoId(_urlController.text);
    if (videoId == null) {
      showInfoMessage(context, 'Please enter a valid YouTube URL');
      return;
    }

    setState(() {
      _isAddingVideo = true;
    });

    try {
      // Use the video provider to add the video
      await ref
          .read(roomVideoProvider.notifier)
          .addVideoFromUrl(
            _titleController.text.trim(),
            _urlController.text.trim(),
            widget.roomId,
          );

      showInfoMessage(context, 'Video added successfully!');
      Navigator.pop(context);
    } catch (e) {
      showErrorMessage(context, 'Failed to add video: $e');
    } finally {
      setState(() {
        _isAddingVideo = false;
      });
    }
  }

  String? _extractYouTubeVideoId(String url) {
    // Extract video ID from various YouTube URL formats
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    // Handle youtu.be URLs
    if (uri.host == 'youtu.be') {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }

    // Handle youtube.com URLs
    if (uri.host.contains('youtube.com')) {
      // Check for v parameter
      final videoId = uri.queryParameters['v'];
      if (videoId != null) return videoId;

      // Check for embed path
      if (uri.pathSegments.contains('embed') && uri.pathSegments.length > 1) {
        return uri.pathSegments[1];
      }
    }

    return null;
  }
}

class _VideoListItem extends StatelessWidget {
  final RoomMusic video;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  const _VideoListItem({
    required this.video,
    required this.onPlay,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.1),
        ), // Red border for video
      ),
      child: Row(
        children: [
          // Play button
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.red, // YouTube red
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onPlay,
              icon: Icon(Icons.play_arrow, color: Colors.white, size: 24),
            ),
          ),

          AppSpacing.sizedBoxMd,

          // Video info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  video.title,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'Added ${_formatDate(video.createdAt)}',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Menu button
          IconButton(
            onPressed: () {
              onDelete();
            },
            icon: Icon(
              Icons.delete,
              color: AppColor.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showVideoOptions(BuildContext context, VoidCallback onDelete) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.bottomNavDarkBg,
      builder: (context) => Container(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.share, color: AppColor.white),
              title: AppText(
                'Share',
                style: TextStyles.body(context).copyWith(color: AppColor.white),
              ),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement share functionality
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: AppText(
                'Delete',
                style: TextStyles.body(context).copyWith(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
