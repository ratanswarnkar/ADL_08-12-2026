import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/core/utils/media_picker.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/profile/repository/profile_repository.dart';
import 'package:grandMastii/features/settings/models/tag.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/social_media/models/post_visibility.dart';
import 'package:grandMastii/features/social_media/models/recorded_audio.dart';
import 'package:grandMastii/features/social_media/providers/audio_recorder_provider.dart';
import 'package:grandMastii/features/social_media/providers/create_post_provider.dart';
import 'package:grandMastii/features/social_media/providers/create_post_state.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/app_messaging.dart';
import '../../../../shared/widgets/confirmation_dialog.dart';
import 'tags_selection_screen.dart';
import '../widgets/visibility_selection_sheet.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({
    super.key,
    this.room,
    this.hostMember,
    this.isRoomShare = false,
  });

  final Room? room;
  final RoomMember? hostMember;
  final bool isRoomShare;

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _captionController = TextEditingController();
  final MediaPickerService _mediaPicker = MediaPickerService();
  final ProfileRepository _profileRepository = ProfileRepository();

  @override
  void initState() {
    super.initState();
    _captionController.addListener(_onCaptionChanged);

    // Initialize with room sharing data if provided
    if (widget.isRoomShare && widget.room != null) {
      _initializeRoomShare();
    }
  }

  void _initializeRoomShare() {
    final room = widget.room!;
    final hostMember = widget.hostMember;

    // Generate impressive room sharing text
    final roomName = room.title.isNotEmpty ? room.title : 'Amazing Voice Party';
    final roomCode = room.roomCode;
    final hostName = hostMember?.name ?? 'Host';

    final generatedText = '''
🎉 Just discovered this incredible voice party on A-Chat!

🏠 Room: $roomName
🔑 Code: $roomCode
👑 Hosted by: $hostName

The vibes are amazing and everyone's having a blast! Join us for some epic conversations and meet awesome people from around the world.

#AChat #VoiceParty #SocialNetworking
    '''.trim();

    // Set the generated text as initial caption
    _captionController.text = generatedText;
  }

  @override
  void dispose() {
    _captionController.removeListener(_onCaptionChanged);
    _captionController.dispose();
    super.dispose();
  }

  void _onCaptionChanged() {
    setState(() {
      // Trigger rebuild to update button state
    });
  }

  bool _canPost() {
    final hasText = _captionController.text.trim().isNotEmpty;
    final createPostState = ref.read(createPostControllerProvider);
    final hasRoomImage = widget.isRoomShare && widget.hostMember?.avatarUrl != null;
    return hasText || createPostState.hasMedia || hasRoomImage;
  }

  Future<void> _handlePickImages() async {
    final state = ref.read(createPostControllerProvider);
    if (state.audioClips.isNotEmpty) {
      showErrorMessage(
        context,
        TranslationKeys.socialVoiceImageConflict.tr(ref),
      );
      return;
    }
    final remaining = state.remainingAttachmentSlots;

    if (remaining <= 0) {
      showErrorMessage(
        context,
        TranslationKeys.socialAttachmentLimit.tr(ref, args: ['0']),
      );
      return;
    }

    final picked = await _mediaPicker.pickImages(
      context: context,
      ref: ref,
      remainingSlots: remaining,
    );
    if (!mounted || picked.isEmpty) return;

    ref.read(createPostControllerProvider.notifier).addAttachments(picked);
  }

  Future<void> _handleRecordVoice() async {
    final currentState = ref.read(createPostControllerProvider);
    if (currentState.attachments.isNotEmpty) {
      showErrorMessage(
        context,
        TranslationKeys.socialVoicePhotoConflict.tr(ref),
      );
      return;
    }
    if (!currentState.canAddMoreAudio) {
      showErrorMessage(
        context,
        TranslationKeys.socialVoiceAttachmentLimit.tr(ref),
      );
      return;
    }

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _VoiceRecorderSheet(),
    );

    final attached = result == true;
    await ref.read(audioRecorderProvider.notifier).reset(deleteFile: !attached);
  }

  Future<void> _handlePost() async {
    final controller = ref.read(createPostControllerProvider.notifier);

    // For room sharing, we need to handle the room image separately
    if (widget.isRoomShare && widget.hostMember?.avatarUrl != null) {
      // Create post with room image URL
      final response = await controller.createPostWithRoomImage(
        description: _captionController.text,
        roomImageUrl: widget.hostMember!.avatarUrl!,
      );

      if (!mounted) return;

      if (response.isSuccess) {
        showSuccessMessage(context, TranslationKeys.socialPostSuccess.tr(ref));
        controller.clear();
        if (mounted) {
          context.pop();
          // For room sharing, navigate back to the voice party screen
          // context.go(
          //   RoutePath.voicePartyScreen,
          //   extra: {
          //     'roomId': widget.room?.id,
          //     'roomCode': widget.room?.roomCode,
          //   },
          // );
        }
      } else {
        final state = ref.read(createPostControllerProvider);
        showErrorMessage(
          context,
          state.errorMessage ?? TranslationKeys.socialPostFailed.tr(ref),
        );
      }
    } else {
      // Normal post creation
      final response = await controller.createPost(
        description: _captionController.text,
      );

      if (!mounted) return;

      if (response.isSuccess) {
        showSuccessMessage(context, TranslationKeys.socialPostSuccess.tr(ref));
        controller.clear();
        if (mounted) {
          context.pop();
        }
        await _refreshProfileData();
      } else {
        final state = ref.read(createPostControllerProvider);
        showErrorMessage(
          context,
          state.errorMessage ?? TranslationKeys.socialPostFailed.tr(ref),
        );
      }
    }
  }

  Future<void> _refreshProfileData() async {
    try {
      final currentUser = await ref.read(localUserProvider.future);
      if (currentUser == null) return;
      await _profileRepository.fetchAndSaveProfile(
        currentUser.id,
        currentUser.id,
      );
      ref.invalidate(localUserProvider);
    } catch (e) {
      debugPrint('[CreatePostScreen] Failed to refresh profile: $e');
    }
  }

  Future<void> _handleSelectTags() async {
    final availableTags = ref.read(tagsProvider);
    if (availableTags.isEmpty) {
      showErrorMessage(context, TranslationKeys.socialNoTags.tr(ref));
      return;
    }

    final currentState = ref.read(createPostControllerProvider);
    final result = await Navigator.of(context).push<List<Tag>>(
      MaterialPageRoute(
        builder: (_) => TagsSelectionScreen(
          availableTags: availableTags,
          selectedTags: currentState.selectedTags,
        ),
      ),
    );

    if (result != null) {
      ref.read(createPostControllerProvider.notifier).setSelectedTags(result);
    }
  }

  Future<void> _handleSelectVisibility() async {
    final currentState = ref.read(createPostControllerProvider);
    final result = await showModalBottomSheet<PostVisibility>(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (_) =>
          VisibilitySelectionSheet(selectedVisibility: currentState.visibility),
    );

    if (result != null) {
      ref.read(createPostControllerProvider.notifier).setVisibility(result);
    }
  }

  Future<bool> _onWillPop() async {
    final createPostState = ref.read(createPostControllerProvider);

    // If posting is in progress, prevent back navigation
    if (createPostState.isLoading) {
      return false;
    }

    // Check if there's any content to lose
    final hasContent =
        _captionController.text.trim().isNotEmpty ||
        createPostState.attachments.isNotEmpty ||
        createPostState.selectedTags.isNotEmpty;

    if (!hasContent) {
      return true; // Allow back navigation if no content
    }

    // Show confirmation dialog
    final shouldExit = await context.showIOSConfirmationDialog(
      title: TranslationKeys.socialDiscardTitle.tr(ref),
      message: TranslationKeys.socialDiscardMessage.tr(ref),
      confirmText: TranslationKeys.socialDiscardConfirm.tr(ref),
      cancelText: TranslationKeys.socialDiscardCancel.tr(ref),
      isDestructive: true,
    );

    return shouldExit == true;
  }

  String _getLoadingMessage(CreatePostStatus status) {
    switch (status) {
      case CreatePostStatus.uploading:
        return TranslationKeys.socialLoaderUploading.tr(ref);
      case CreatePostStatus.creating:
        return TranslationKeys.socialLoaderPublishing.tr(ref);
      default:
        return TranslationKeys.socialLoaderProcessing.tr(ref);
    }
  }

  String? _getLoadingSubtitle(CreatePostStatus status, int attachmentCount) {
    switch (status) {
      case CreatePostStatus.uploading:
        if (attachmentCount > 1) {
          return TranslationKeys.socialLoaderUploadingMultiple.tr(
            ref,
            args: ['$attachmentCount'],
          );
        } else if (attachmentCount == 1) {
          return TranslationKeys.socialLoaderUploadingSingle.tr(ref);
        }
        return null;
      case CreatePostStatus.creating:
        return TranslationKeys.socialLoaderAlmostDone.tr(ref);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(localUserProvider);
    final createPostState = ref.watch(createPostControllerProvider);
    ScreenSize.init(context);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: PopScope(
        canPop: !createPostState.isLoading,
        onPopInvoked: (didPop) async {
          if (!didPop && !createPostState.isLoading) {
            final shouldPop = await _onWillPop();
            if (shouldPop && mounted) {
              context.pop();
            }
          }
        },
        child: AbsorbPointer(
          absorbing: createPostState.isLoading,
          child: Stack(
            children: [
              Scaffold(
                extendBodyBehindAppBar: true,
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: AppBarBackButton(
                    btnColor: AppColor.white,
                    btnBgColor: AppColor.white.withValues(alpha:.07),
                  ),
                  actions: [
                    AppButton(
                      isEnabled: !createPostState.isLoading && _canPost(),
                      width: ScreenSize.width / 5,
                      height: 35,
                      text: TranslationKeys.socialPostButton.tr(ref),
                      onPressed: (createPostState.isLoading || !_canPost())
                          ? null
                          : _handlePost,
                      isLoading: createPostState.isLoading,
                    ),
                    AppSpacing.sizedBoxMd,
                  ],
                ),
                body: AppImageBackground(
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: kToolbarHeight + AppSpacing.md,
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                        bottom: AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        userAsync.maybeWhen(
                          data: (user) => user != null
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 0),
                                      child: CachedCircleAvatar(
                                        imageUrl: user.avatarUrl ?? '',
                                        radius: AspectSize.scale(context, 25),
                                      ),
                                    ),
                                    AppSpacing.sizedBoxSm,
                                    Expanded(
                                      child: TextField(
                                        controller: _captionController,
                                        style: TextStyles.body(
                                          context,
                                        ).copyWith(color: Colors.white),
                                        maxLines: 4,
                                        minLines: 4,
                                        decoration: InputDecoration(
                                          enabledBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          fillColor: Colors.transparent,
                                          filled: true,
                                          hintText: TranslationKeys
                                              .socialPostPlaceholder
                                              .tr(ref),
                                          hintStyle: TextStyles.body1(
                                            context,
                                          ).copyWith(color: Colors.white54),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                          orElse: () => const SizedBox.shrink(),
                        ),
                        AppSpacing.sizedBoxLg,
                        if (widget.isRoomShare && widget.hostMember?.avatarUrl != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Container(
                              width: ScreenSize.width / 4,
                              height: ScreenSize.width / 4,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: widget.hostMember!.avatarUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.white10,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: Colors.white10,
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (createPostState.audioClips.isEmpty && !widget.isRoomShare)
                          _AttachmentGrid(
                            attachments: createPostState.attachments,
                            onAdd: _handlePickImages,
                            onRemove: (file) {
                              ref
                                  .read(createPostControllerProvider.notifier)
                                  .removeAttachment(file);
                            },
                            canAddMore: createPostState.canAddMoreAttachments,
                          ),
                        if (createPostState.selectedTags.isNotEmpty) ...[
                          AppSpacing.sizedBoxMd,
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: createPostState.selectedTags.map((tag) {
                              return Chip(
                                label: AppText(
                                  tag.name,
                                  style: TextStyles.body(
                                    context,
                                  ).copyWith(color: AppColor.white),
                                ),
                                backgroundColor: Colors.black.withValues(alpha:0.7),
                                deleteIcon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: AppColor.white,
                                ),
                                onDeleted: () {
                                  final current = List<Tag>.from(
                                    createPostState.selectedTags,
                                  );
                                  current.remove(tag);
                                  ref
                                      .read(
                                        createPostControllerProvider.notifier,
                                      )
                                      .setSelectedTags(current);
                                },
                              );
                            }).toList(),
                          ),
                        ],
                        if (createPostState.audioClips.isNotEmpty) ...[
                          AppSpacing.sizedBoxMd,
                          _AudioAttachmentList(
                            clips: createPostState.audioClips,
                            onRemove: (clip) async {
                              ref
                                  .read(createPostControllerProvider.notifier)
                                  .removeAudioClip(clip);
                            },
                          ),
                        ],
                        const Spacer(),
                        Row(
                          children: [
                            actionButton(
                              [
                                AppColor.primary.withValues(alpha:.7),
                                Colors.purpleAccent.withValues(alpha:.7),
                              ],
                              CupertinoIcons.photo,
                              onTap: () {
                                if (createPostState.canAddMoreAttachments) {
                                  _handlePickImages();
                                } else {
                                  showErrorMessage(
                                    context,
                                    TranslationKeys.socialMaxImagesSelected.tr(
                                      ref,
                                    ),
                                  );
                                }
                              },
                            ),
                            AppSpacing.sizedBoxMd,
                            actionButton(
                              [AppColor.activeBlue, AppColor.primary],
                              CupertinoIcons.mic,
                              onTap: () {
                                if (createPostState.canAddMoreAudio) {
                                  _handleRecordVoice();
                                } else {
                                  showErrorMessage(
                                    context,
                                    TranslationKeys.socialVoiceAttachmentLimit
                                        .tr(ref),
                                  );
                                }
                              },
                            ),
                            AppSpacing.sizedBoxMd,
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                actionButton(
                                  [Colors.orangeAccent, Colors.deepOrange],
                                  Icons.tag,
                                  onTap: _handleSelectTags,
                                ),
                                if (createPostState.selectedTags.isNotEmpty)
                                  Positioned(
                                    top: -6,
                                    right: -6,
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        left: AppSpacing.xs,
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orangeAccent,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: AppText(
                                          '${createPostState.selectedTags.length}',
                                          style: TextStyles.body(context)
                                              .copyWith(
                                                color: AppColor.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            Spacer(),
                            GestureDetector(
                              onTap: _handleSelectVisibility,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(40),
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColor.white.withValues(alpha:.2),
                                      AppColor.white.withValues(alpha:.4),
                                    ],
                                  ),
                                ),
                                padding: EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Icon(
                                      createPostState.visibility.icon,
                                      color: AppColor.white,
                                    ),
                                    AppSpacing.sizedBoxSm,
                                    AppText(
                                      createPostState.visibility.displayName,
                                      style: TextStyles.body(
                                        context,
                                      ).copyWith(color: AppColor.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
              // Full screen loader overlay with blur
              if (createPostState.isLoading)
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                  child: Material(
                    color: Colors.transparent,
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: ScreenSize.width / 12,
                              height: ScreenSize.width / 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColor.white,
                                ),
                              ),
                            ),
                            AppSpacing.sizedBoxLg,
                            AppText(
                              _getLoadingMessage(createPostState.status),
                              style: TextStyles.heading4(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_getLoadingSubtitle(
                                  createPostState.status,
                                  createPostState.attachments.length,
                                ) !=
                                null)
                              Padding(
                                padding: EdgeInsets.only(top: AppSpacing.sm),
                                child: AppText(
                                  _getLoadingSubtitle(
                                    createPostState.status,
                                    createPostState.attachments.length,
                                  )!,
                                  style: TextStyles.body(context).copyWith(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget actionButton(
    List<Color> clr,
    IconData icon, {
    void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: clr),
        ),
        padding: EdgeInsets.all(12),
        child: Icon(icon, color: AppColor.white),
      ),
    );
  }
}

class _AttachmentGrid extends StatelessWidget {
  const _AttachmentGrid({
    required this.attachments,
    required this.onAdd,
    required this.onRemove,
    required this.canAddMore,
  });

  final List<XFile> attachments;
  final VoidCallback onAdd;
  final void Function(XFile file) onRemove;
  final bool canAddMore;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      ...attachments.map(
        (file) => _AttachmentTile(file: file, onRemove: () => onRemove(file)),
      ),
    ];
    if (canAddMore) {
      tiles.add(_AddTile(onTap: onAdd));
    }

    return Wrap(
      children: List.generate(tiles.length, (i) {
        return tiles[i];
      }),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({required this.file, required this.onRemove});

  final XFile file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final imageSize = ScreenSize.width / 4;
    return Padding(
      padding: const EdgeInsets.only(
        right: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: imageSize,
              height: imageSize,
              color: Colors.white10,
              child: Image.file(File(file.path), fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                ),
                child: Icon(
                  Icons.close,
                  size: AspectSize.scale(context, 15),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageSize = ScreenSize.width / 4;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: imageSize,
        height: imageSize,
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}

class _AudioAttachmentList extends ConsumerWidget {
  const _AudioAttachmentList({required this.clips, required this.onRemove});

  final List<RecordedAudio> clips;
  final ValueChanged<RecordedAudio> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (clips.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          TranslationKeys.socialVoiceAttachmentTitle.tr(ref),
          style: TextStyles.body(context).copyWith(color: Colors.white70),
        ),
        AppSpacing.sizedBoxSm,
        ...clips.map(
          (clip) =>
              _AudioAttachmentTile(clip: clip, onRemove: () => onRemove(clip)),
        ),
      ],
    );
  }
}

class _AudioAttachmentTile extends StatefulWidget {
  const _AudioAttachmentTile({required this.clip, required this.onRemove});

  final RecordedAudio clip;
  final VoidCallback onRemove;

  @override
  State<_AudioAttachmentTile> createState() => _AudioAttachmentTileState();
}

class _AudioAttachmentTileState extends State<_AudioAttachmentTile> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  StreamSubscription<PlayerState>? _playerStateSub;
  final AudioPlaybackCoordinator _playbackCoordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _init();
  }

  Future<void> _init() async {
    _playerStateSub = _player.playerStateStream.listen((playerState) {
      final playing =
          playerState.playing &&
          playerState.processingState == ProcessingState.ready;
      if (mounted) {
        setState(() => _isPlaying = playing);
      }
    });
    await _player.setFilePath(widget.clip.path);
  }

  Future<void> _togglePlayback() async {
    if (_player.playerState.playing) {
      await _player.pause();
      _playbackCoordinator.release(_player);
    } else {
      await _playbackCoordinator.activate(_player);
      await _player.seek(Duration.zero);
      await _player.play();
    }
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColor.primary.withValues(alpha:.3),
            Colors.purpleAccent.withValues(alpha:.3),
          ],
        ),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(30),
          topLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: _togglePlayback,
            icon: Icon(
              _isPlaying ? Icons.pause_circle : Icons.play_circle,
              color: AppColor.white,
              size: 32,
            ),
          ),
          _FrequencyVisualizer(isActive: _isPlaying),
          AppSpacing.sizedBoxXs,
          IconButton(
            onPressed: widget.onRemove,
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _VoiceRecorderSheet extends ConsumerWidget {
  const _VoiceRecorderSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recorderState = ref.watch(audioRecorderProvider);
    final recorder = ref.read(audioRecorderProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  TranslationKeys.socialVoiceRecorderTitle.tr(ref),
                  style: TextStyles.heading3(
                    context,
                  ).copyWith(color: Colors.white),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(false),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            AppText(
              recorderState.isRecording
                  ? TranslationKeys.socialVoiceRecorderRecording.tr(ref)
                  : TranslationKeys.socialVoiceRecorderReady.tr(ref),
              style: TextStyles.body(context).copyWith(color: Colors.white70),
            ),
            if (recorderState.status == AudioRecorderStatus.permissionDenied)
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: AppText(
                  TranslationKeys.socialVoiceRecorderPermission.tr(ref),
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.orangeAccent),
                ),
              ),
            AppSpacing.sizedBoxLg,
            Center(
              child: AppText(
                _formatDuration(recorderState.duration),
                style: TextStyles.heading2(
                  context,
                ).copyWith(color: Colors.white, letterSpacing: 1.5),
              ),
            ),
            AppSpacing.sizedBoxMd,
            Center(
              child: GestureDetector(
                onTap: () async {
                  if (recorderState.isRecording) {
                    await recorder.stopRecording();
                  } else {
                    await recorder.startRecording();
                  }
                },
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: recorderState.isRecording
                          ? [Colors.redAccent, Colors.red]
                          : [AppColor.primary, AppColor.activeBlue],
                    ),
                  ),
                  child: Icon(
                    recorderState.isRecording ? Icons.stop : CupertinoIcons.mic,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
            ),
            if (recorderState.hasRecording &&
                recorderState.filePath != null) ...[
              AppSpacing.sizedBoxLg,
              _VoicePreviewPlayer(
                path: recorderState.filePath!,
                duration: recorderState.duration,
              ),
              AppSpacing.sizedBoxSm,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      isEnabled: true,
                      text: TranslationKeys.socialVoiceRecorderAttach.tr(ref),
                      onPressed: () async {
                        await _attachRecording(context, ref, recorderState);
                      },
                    ),
                  ),
                  AppSpacing.sizedBoxSm,
                  TextButton(
                    onPressed: () async => recorder.reset(),
                    child: AppText(
                      TranslationKeys.socialVoiceRecorderRetry.tr(ref),
                      style: TextStyles.body(
                        context,
                      ).copyWith(color: AppColor.primary),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _attachRecording(
    BuildContext context,
    WidgetRef ref,
    AudioRecorderState recorderState,
  ) async {
    final path = recorderState.filePath;
    if (path == null) return;
    if (recorderState.duration < const Duration(seconds: 1)) {
      showErrorMessage(
        context,
        TranslationKeys.socialVoiceDurationShort.tr(ref),
      );
      return;
    }

    final clip = await RecordedAudio.fromFile(
      path: path,
      duration: recorderState.duration,
    );
    ref.read(createPostControllerProvider.notifier).addAudioClip(clip);
    if (context.mounted) {
      Navigator.of(context).pop(true);
    }
  }
}

class _FrequencyVisualizer extends StatefulWidget {
  const _FrequencyVisualizer({required this.isActive});

  final bool isActive;

  @override
  State<_FrequencyVisualizer> createState() => _FrequencyVisualizerState();
}

class _FrequencyVisualizerState extends State<_FrequencyVisualizer>
    with SingleTickerProviderStateMixin {
  static const _barCount = 18;
  late final AnimationController _controller;
  late List<double> _phaseOffsets;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addListener(() => setState(() {}));
    _phaseOffsets = List<double>.generate(
      _barCount,
      (_) => _random.nextDouble() * math.pi * 2,
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _FrequencyVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.isActive) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
        _controller.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 10,
      width: ScreenSize.width / 8,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_barCount, (index) {
          final phase = _phaseOffsets[index];
          final baseWave = math.sin((_controller.value * math.pi * 2) + phase);
          final normalizedWave = (baseWave + 1) / 2; // 0-1
          final activeWave = widget.isActive ? normalizedWave : 0.15;
          final height = lerpDouble(6, 26, activeWave.clamp(0.05, 1.0))!;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs / 4),
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [AppColor.primary, AppColor.activeBlue],
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _VoicePreviewPlayer extends StatefulWidget {
  const _VoicePreviewPlayer({required this.path, required this.duration});

  final String path;
  final Duration duration;

  @override
  State<_VoicePreviewPlayer> createState() => _VoicePreviewPlayerState();
}

class _VoicePreviewPlayerState extends State<_VoicePreviewPlayer> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  final AudioPlaybackCoordinator _playbackCoordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    await _player.setFilePath(widget.path);
    _playerStateSub = _player.playerStateStream.listen((playerState) {
      if (!mounted) return;
      setState(() => _isPlaying = playerState.playing);
    });
    _positionSub = _player.positionStream.listen((position) {
      if (!mounted) return;
      setState(() => _position = position);
    });
  }

  Future<void> _toggle() async {
    if (_player.playerState.playing) {
      await _player.pause();
      _playbackCoordinator.release(_player);
    } else {
      await _playbackCoordinator.activate(_player);
      await _player.seek(Duration.zero);
      await _player.play();
    }
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha:0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _toggle,
            icon: Icon(
              _isPlaying ? Icons.pause_circle : Icons.play_circle_fill,
              color: Colors.white,
              size: 32,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FrequencyVisualizer(isActive: _isPlaying),
                AppSpacing.sizedBoxXs,
                AppText(
                  '${_formatDuration(_position)} / ${_formatDuration(widget.duration)}',
                  style: TextStyles.body(context).copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
