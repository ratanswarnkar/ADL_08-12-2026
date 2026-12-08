import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/features/voice_party/models/room_music.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_music_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/services/device_audio_service.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MusicListScreen extends ConsumerStatefulWidget {
  final int roomId;

  const MusicListScreen({super.key, required this.roomId});

  @override
  ConsumerState<MusicListScreen> createState() => _MusicListScreenState();
}

class _MusicListScreenState extends ConsumerState<MusicListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch room music when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(roomMusicProvider.notifier).fetchRoomMusic(widget.roomId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final musicState = ref.watch(roomMusicProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: AppText(
          'Room Music',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: AppColor.bottomNavDarkBg),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.bottomNavDarkBg),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Add music button
          // if (musicState.canAddMoreMusic)
          IconButton(
            icon: const Icon(Icons.add, color: AppColor.primary),
            onPressed: () => _showAddMusicDialog(context, ref),
            tooltip: 'Add Music',
          ),
        ],
      ),
      body: AppImageBackground(
        child: SafeArea(
          top: false,
          bottom: true,
          child: Stack(
            children: [
              Column(
                children: [
                  // Room info header
                  Container(
                    padding: EdgeInsets.all(AppSpacing.md),
                    color: AppColor.primary.withValues(alpha: 0.2),
                    child: Row(
                      children: [
                        Icon(Icons.music_note, color: AppColor.primary),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                'Room ${widget.roomId}',
                                color: AppColor.bottomNavDarkBg,
                                fontWeight: FontWeight.w600,
                              ),
                              AppText(
                                '${musicState.musicList.length}/10 songs added',
                                color: AppColor.bottomNavDarkBg.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Music list or empty state
                  Expanded(
                    child: musicState.musicList.isEmpty
                        ? _buildEmptyState()
                        : _buildMusicList(
                            musicState.musicList
                                .where((e) => e.mediaType == 'audio')
                                .toList(),
                          ),
                  ),
                ],
              ),

              if (musicState.isLoading || musicState.isAddingMusic)
                Positioned.fill(
                  child: _buildUploadOverlay(context, musicState),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadOverlay(BuildContext context, RoomMusicState musicState) {
    final isUploading = musicState.isAddingMusic;
    final progress = musicState.musicUploadProgress;
    final percent = (progress * 100).round().clamp(0, 100);
    final stage = musicState.musicUploadStage;

    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  color: AppColor.primary,
                  strokeWidth: 3,
                  value: isUploading && progress > 0 ? progress : null,
                ),
              ),
              AppSpacing.sizedBoxMd,
              if (isUploading) ...[
                AppText(
                  '$percent%',
                  style: TextStyles.heading3(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (stage != null && stage.isNotEmpty) ...[
                  AppSpacing.sizedBoxSm,
                  AppText(
                    stage,
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white.withValues(alpha: 0.85),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ] else
                AppText(
                  'Loading...',
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.85),
                  ),
                ),
            ],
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
            Icons.music_off,
            size: 80,
            color: AppColor.bottomNavDarkBg.withValues(alpha: 0.3),
          ),
          AppSpacing.sizedBoxLg,
          AppText(
            'No music added yet',
            style: TextStyles.heading4(
              context,
            ).copyWith(color: AppColor.bottomNavDarkBg.withValues(alpha: 0.7)),
          ),
          AppSpacing.sizedBoxMd,
          AppText(
            'Add music to share with everyone in the room',
            style: TextStyles.body(
              context,
            ).copyWith(color: AppColor.bottomNavDarkBg.withValues(alpha: 0.5)),
            textAlign: TextAlign.center,
          ),
          AppSpacing.sizedBoxLg,
          AppButton(
            text: 'Add music',
            borderRadius: 5,
            width: ScreenSize.width / 3,
            height: 45,
            isEnabled: true,
            onPressed: () {
              _showAddMusicDialog(context, ref);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMusicList(List<RoomMusic> musicList) {
    return ListView.builder(
      padding: EdgeInsets.all(AppSpacing.md),
      itemCount: musicList.length,
      itemBuilder: (context, index) {
        final music = musicList[index];
        return _MusicListItem(
          music: music,
          onPlay: () => _playMusic(music),
          onDelete: () {
            ref
                .read(roomMusicProvider.notifier)
                .deleteMusic(music.id)
                .then((_) {
                  if (context.mounted) {
                    showInfoMessage(context, 'Music deleted');
                  }
                })
                .catchError((e) {
                  if (context.mounted) {
                    showErrorMessage(context, 'Failed to delete music');
                  }
                });
          },
        );
      },
    );
  }

  void _showAddMusicDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _AddMusicBottomSheet(roomId: widget.roomId),
    );
  }

  void _playMusic(RoomMusic music) async {
    final roomState = ref.read(roomSocketProvider);
    final audioSharingNotifier = ref.read(audioSharingProvider.notifier);
    final audioState = ref.read(audioSharingProvider);

    // Check privileged roles (room owner, host, owner, admin)
    final isAdmin = roomState.roomState.canCurrentUserControlMedia();

    if (!isAdmin) {
      showInfoMessage(
        context,
        'Only room owner, host, admin, or owner role can control music playback',
      );

      return;
    }

    // If same music is playing, pause it
    if (audioState.currentMusicId == music.id && audioState.isPlaying) {
      try {
        await audioSharingNotifier.pause();
      } catch (e) {
        showErrorMessage(context, 'Failed to pause music: $e');
      }
      return;
    }

    try {
      // Load the music into the audio sharing system
      await audioSharingNotifier.loadAudio(
        music.mediaUrl,
        title: music.title,
        musicId: music.id,
      );

      // Start playing with music ID (required by backend)
      await audioSharingNotifier.play(music.id);

      // Navigate back after starting playback
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      showErrorMessage(context, 'Failed to play music: $e');
    }
  }
}

class _MusicListItem extends ConsumerWidget {
  final RoomMusic music;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  const _MusicListItem({
    required this.music,
    required this.onPlay,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioSharingProvider);
    final isCurrentlyPlaying =
        audioState.currentMusicId == music.id && audioState.isPlaying;

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          // Play/Pause button
          IconButton(
            onPressed: onPlay,
            icon: Icon(
              isCurrentlyPlaying
                  ? Icons.pause_circle_outlined
                  : Icons.play_circle_fill,
              color: AppColor.primary,
              size: 48,
            ),
          ),

          AppSpacing.sizedBoxMd,

          // Music info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  music.title,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'Added ${_formatDate(music.createdAt)}',
                  color: AppColor.bottomNavDarkBg.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ],
            ),
          ),

          // Menu button
          IconButton(
            onPressed: () => _showMusicOptions(context, onDelete),
            icon: Icon(
              Icons.more_vert,
              color: AppColor.bottomNavDarkBg.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showMusicOptions(BuildContext context, VoidCallback onDelete) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => AppImageBackground(
        child: Container(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.share, color: AppColor.bottomNavDarkBg),
                title: AppText(
                  'Share',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.white),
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

class _AddMusicBottomSheet extends ConsumerStatefulWidget {
  final int roomId;

  const _AddMusicBottomSheet({required this.roomId});

  @override
  ConsumerState<_AddMusicBottomSheet> createState() =>
      _AddMusicBottomSheetState();
}

class _AddMusicBottomSheetState extends ConsumerState<_AddMusicBottomSheet> {
  bool _wasAddingMusic = false;

  @override
  void initState() {
    super.initState();
    // Scan device for audio files when bottom sheet opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(roomMusicProvider.notifier).scanDeviceAudioFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final musicState = ref.watch(roomMusicProvider);

    // Listen for when music is successfully added
    ref.listen<RoomMusicState>(roomMusicProvider, (previous, next) {
      // If was adding music and now it's done (no error), close the sheet
      if (_wasAddingMusic && !next.isAddingMusic && next.errorMessage == null) {
        if (mounted) {
          Navigator.pop(context);
          showInfoMessage(context, 'Music added successfully');
        }
        _wasAddingMusic = false;
      }
    });

    return AppImageBackground(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                AppText(
                  'Add Music',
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

            // Info note about music-only policy
            Container(
              padding: EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 16),
                  AppSpacing.sizedBoxSm,
                  Expanded(
                    child: AppText(
                      'Only music files are allowed. Call recordings and voice messages are automatically filtered out.',
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: AppColor.white.withValues(alpha: 0.9)),
                    ),
                  ),
                ],
              ),
            ),

            AppSpacing.sizedBoxMd,

            if (musicState.isAddingMusic)
              _buildUploadProgressBanner(context, musicState),

            // Progress indicator for scanning
            if (musicState.isScanningDevice)
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const CircularProgressIndicator(
                      color: AppColor.white,
                      strokeWidth: 1.5,
                    ),
                    AppSpacing.sizedBoxMd,
                    Expanded(
                      child: AppText(
                        'Scanning device for audio files...',
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: AppColor.white),
                      ),
                    ),
                  ],
                ),
              )
            else if (musicState.deviceAudioFiles.isEmpty)
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange),
                    AppSpacing.sizedBoxMd,
                    Expanded(
                      child: AppText(
                        'No music files found on device. Only music files are allowed - call recordings are automatically filtered out.',
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: AppColor.white),
                      ),
                    ),
                  ],
                ),
              )
            else
              AppText(
                'Found ${musicState.deviceAudioFiles.length} music files (call recordings filtered out)',
                style: TextStyles.body(context).copyWith(color: AppColor.white),
              ),

            AppSpacing.sizedBoxMd,

            // Audio files list
            Expanded(
              child: ListView.builder(
                itemCount: musicState.deviceAudioFiles.length,
                itemBuilder: (context, index) {
                  final audioFile = musicState.deviceAudioFiles[index];
                  return _DeviceAudioItem(
                    audioFile: audioFile,
                    onAdd: () => _addMusic(audioFile, index),
                    isAdding: musicState.isAddingMusic,
                    isAddingIndex: addingIndex == index,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadProgressBanner(
    BuildContext context,
    RoomMusicState musicState,
  ) {
    final percent = (musicState.musicUploadProgress * 100).round().clamp(0, 100);
    final stage = musicState.musicUploadStage ?? 'Uploading music...';

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: AppColor.primary,
                  strokeWidth: 2,
                  value: musicState.musicUploadProgress > 0
                      ? musicState.musicUploadProgress
                      : null,
                ),
              ),
              AppSpacing.sizedBoxMd,
              Expanded(
                child: AppText(
                  stage,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AppText(
                '$percent%',
                style: TextStyles.body(context).copyWith(
                  color: AppColor.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxSm,
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: musicState.musicUploadProgress > 0
                  ? musicState.musicUploadProgress
                  : null,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              color: AppColor.primary,
            ),
          ),
        ],
      ),
    );
  }

  int addingIndex = -1;
  Future<void> _addMusic(DeviceAudioFile audioFile, int index) async {
    try {
      setState(() {
        addingIndex = index;
        _wasAddingMusic = true;
      });

      await ref
          .read(roomMusicProvider.notifier)
          .addMusicFromDevice(audioFile, widget.roomId);

      // Check for errors after completion
      final currentState = ref.read(roomMusicProvider);
      if (currentState.errorMessage != null && mounted) {
        showErrorMessage(
          context,
          currentState.errorMessage ?? 'Failed to add music',
        );
        setState(() {
          addingIndex = -1;
          _wasAddingMusic = false;
        });
      }
    } catch (e) {
      print("errorrrrrrrr $e");
      if (mounted) {
        showErrorMessage(context, 'Failed to add music: $e');
        setState(() {
          addingIndex = -1;
          _wasAddingMusic = false;
        });
      }
    }
  }
}

class _DeviceAudioItem extends StatelessWidget {
  final DeviceAudioFile audioFile;
  final VoidCallback onAdd;
  final bool isAdding;
  final bool isAddingIndex;

  const _DeviceAudioItem({
    required this.audioFile,
    required this.onAdd,
    required this.isAdding,
    required this.isAddingIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Music icon
          Icon(
            Icons.music_note,
            color: AppColor.primary,
            size: AspectSize.scale(context, 30),
          ),

          AppSpacing.sizedBoxMd,

          // File info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  audioFile.displayTitle,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  '${audioFile.formattedSize} ',
                  // '• ${audioFile.formattedDuration}',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          AppButton(
            height: 30,
            width: ScreenSize.width / 6,
            text: 'Add',
            onPressed: onAdd,
            isLoading: isAdding && isAddingIndex,
            isEnabled: !isAdding,
          ),
          // Add button
          // ElevatedButton(
          //   onPressed: isAdding ? null : onAdd,
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: AppColor.primary,
          //     foregroundColor: Colors.white,
          //     padding: EdgeInsets.symmetric(
          //       horizontal: AppSpacing.md,
          //       vertical: AppSpacing.sm,
          //     ),
          //   ),
          //   child: isAdding
          //       ? const SizedBox(
          //           width: 20,
          //           height: 20,
          //           child: CircularProgressIndicator(
          //             strokeWidth: 2,
          //             color: Colors.white,
          //           ),
          //         )
          //       : const AppText('Add'),
          // ),
        ],
      ),
    );
  }
}
