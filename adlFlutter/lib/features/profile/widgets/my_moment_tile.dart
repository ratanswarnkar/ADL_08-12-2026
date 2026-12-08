import 'dart:async';
import 'dart:ui';

import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/profile/models/user_moment.dart';
import 'package:grandMastii/features/social_media/providers/post_interaction_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_state_cache_provider.dart';
import 'package:grandMastii/features/social_media/widgets/animated_like_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'moments_action_sheet.dart';

class MyMomentTile extends ConsumerStatefulWidget {
  const MyMomentTile({
    super.key,
    required this.user,
    required this.post,
    this.onTap,
    this.onImageTap,
  });

  final UserData user;
  final UserMoment post;
  final void Function()? onTap;
  final void Function(int index)? onImageTap;

  @override
  ConsumerState<MyMomentTile> createState() => _MyMomentTileState();
}

class _MyMomentTileState extends ConsumerState<MyMomentTile> {
  late bool _hasLiked;
  bool _isLiking = false;
  late int _likeCount;

  String get _username => widget.user.name ?? widget.user.username ?? 'User';
  String get _profilePic => widget.user.avatarUrl ?? '';
  String get _postText => widget.post.description;
  List<UserMomentMedia> get _images => widget.post.imageMedia;
  List<UserMomentMedia> get _audioClips => widget.post.audioMedia;
  List<String> get _tags => widget.post.tags;
  String get _postTime =>
      _formatPostTime(widget.post.createdAt ?? widget.post.updatedAt);
  String get _visibilityLabel => _formatVisibilityLabel(widget.post.visibility);
  IconData get _visibilityIcon => _iconForVisibility(widget.post.visibility);

  @override
  void initState() {
    super.initState();
    _hasLiked = widget.post.isLiked;
    _likeCount = widget.post.likeCount;

    // Initialize cache with post state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(postStateCacheProvider.notifier)
          .updatePostState(
            postId: widget.post.id,
            isLiked: widget.post.isLiked,
            likeCount: widget.post.likeCount,
            commentCount: widget.post.commentCount,
            isOptimistic: false,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch cached state for real-time updates
    final cachedState = ref.watch(postStateProvider(widget.post.id));
    final currentLiked = cachedState?.isLiked ?? _hasLiked;
    final currentLikeCount = cachedState?.likeCount ?? _likeCount;
    final currentCommentCount =
        cachedState?.commentCount ?? widget.post.commentCount;

    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        color: AppColor.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSpacing.sizedBoxSm,
          _buildHeader(context),
          if (_postText.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            AppText(
              _postText,
              style: TextStyles.body1(context).copyWith(
                color: Colors.black.withValues(alpha: .7),
                height: 1.3,
              ),
            ),
          ],

          if (_images.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            _buildMediaPreview(context),
          ],
          if (_audioClips.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            _MomentVoiceList(clips: _audioClips),
          ],
          if (_tags.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: _tags
                  .map(
                    (tag) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppText(
                        '$tag',
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: AppColor.postTileBgDarkBlue),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          SizedBox(height: AppSpacing.sm),
          _buildFooter(
            context,
            currentLiked,
            currentLikeCount,
            currentCommentCount,
          ),
        ],
      ),
    );

    if (widget.onTap != null) {
      return GestureDetector(onTap: widget.onTap, child: content);
    }
    return content;
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: _profilePic.isNotEmpty
              ? NetworkImage(_profilePic)
              : null,
          child: _profilePic.isEmpty
              ? Icon(CupertinoIcons.person_fill, color: Colors.white)
              : null,
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppText(
            _username,
            style: TextStyles.body1(
              context,
            ).copyWith(color: Colors.black, fontWeight: FontWeight.w600),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_visibilityIcon, color: Colors.grey),
            AppSpacing.sizedBoxXs,
            AppText(_visibilityLabel, style: TextStyles.body(context)),
          ],
        ),
        GestureDetector(
          onTap: () =>
              showPostOwnerActionsSheet(context, postId: widget.post.id),
          child: Container(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.sm,
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Icon(Icons.more_vert, color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    bool hasLiked,
    int likeCount,
    int commentCount,
  ) {
    return Row(
      children: [
        AppText(
          _postTime,
          style: TextStyles.viewAllBtn(
            context,
          ).copyWith(color: Colors.black.withValues(alpha: .5)),
        ),
        const Spacer(),
        AnimatedLikeButton(
          hasLiked: hasLiked,
          likeCount: likeCount,
          onTap: _handleLike,
          icon: CupertinoIcons.hand_thumbsup,
          likedIcon: CupertinoIcons.hand_thumbsup_fill,
          size: 22,
          color: Colors.grey,
          likedColor: AppColor.primary,
          showCount: true,
          labelStyle: TextStyles.body1(
            context,
          ).copyWith(color: Colors.grey, fontWeight: FontWeight.w600),
        ),
        SizedBox(width: AppSpacing.md),
        if (widget.post.isCommentEnabled)
          _buildActionStat(
            context,
            icon: Icons.comment_outlined,
            value: commentCount,
          ),
      ],
    );
  }

  Widget _buildActionStat(
    BuildContext context, {
    required IconData icon,
    required int value,
    bool hasLiked = false,
    VoidCallback? onTap,
  }) {
    return Row(
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon),
          color: onTap != null
              ? (hasLiked ? AppColor.primary : Colors.grey)
              : Colors.grey,
        ),
        AppText(
          '$value',
          style: TextStyles.body1(
            context,
          ).copyWith(color: Colors.grey, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildMediaPreview(BuildContext context) {
    if (_images.length == 1) {
      return _buildSingleImage(_images.first.url);
    }
    return _buildImageGrid(context);
  }

  Widget _buildSingleImage(String imageUrl) {
    return GestureDetector(
      onTap: () => widget.onImageTap?.call(0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 4 / 2,
          child: CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    final displayImages = _images.length > 6 ? _images.sublist(0, 6) : _images;
    final overflowCount = _images.length - displayImages.length;
    final crossAxisCount = _images.length == 2 ? 2 : 3;

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: displayImages.length,
      itemBuilder: (context, index) {
        final showOverlay =
            overflowCount > 0 && index == displayImages.length - 1;
        final isLocked = index >= 2;

        return GestureDetector(
          onTap: () => widget.onImageTap?.call(index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isLocked)
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: CachedNetworkImage(
                      imageUrl: displayImages[index].url,
                      fit: BoxFit.cover,
                      color: Colors.black.withValues(alpha: .25),
                      colorBlendMode: BlendMode.darken,
                    ),
                  )
                else
                  CachedNetworkImage(
                    imageUrl: displayImages[index].url,
                    fit: BoxFit.cover,
                  ),
                if (isLocked || showOverlay)
                  Container(
                    color: Colors.black.withValues(alpha: isLocked ? .35 : .45),
                    alignment: Alignment.center,
                    child: showOverlay
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock, color: AppColor.white, size: 24),
                              SizedBox(height: AppSpacing.xs),
                              AppText(
                                '+$overflowCount',
                                style: TextStyles.heading3(
                                  context,
                                ).copyWith(color: AppColor.white),
                              ),
                            ],
                          )
                        : Icon(Icons.lock, color: AppColor.white, size: 24),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLike() async {
    if (_isLiking || widget.post.id == 0) return;

    final interactionState = ref.read(postInteractionProvider);
    if (interactionState.isProcessing)
      return; // Prevent multiple simultaneous requests

    setState(() => _isLiking = true);

    // The toggleLike method in postInteractionProvider handles:
    // 1. Optimistic cache update (immediate UI update)
    // 2. API call
    // 3. Cache update with server response or revert on error
    // The cached state will trigger UI rebuild automatically via ref.watch(postStateProvider)
    final liked = await ref
        .read(postInteractionProvider.notifier)
        .toggleLike(widget.post.id);

    if (!mounted) return;

    if (liked == null) {
      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Unable to update like';
      showErrorMessage(context, error);
    }
    // Cache automatically triggers UI rebuild - no manual state updates needed

    setState(() => _isLiking = false);
  }
}

class _MomentVoiceList extends ConsumerWidget {
  const _MomentVoiceList({required this.clips});

  final List<UserMomentMedia> clips;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = TranslationKeys.socialVoiceAttachmentTitle.tr(ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: clips
          .map((clip) => _MomentVoiceTile(url: clip.url, label: label))
          .toList(),
    );
  }
}

class _MomentVoiceTile extends StatefulWidget {
  const _MomentVoiceTile({required this.url, required this.label});

  final String url;
  final String label;

  @override
  State<_MomentVoiceTile> createState() => _MomentVoiceTileState();
}

class _MomentVoiceTileState extends State<_MomentVoiceTile> {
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
      if (!mounted) return;
      setState(() => _isPlaying = playerState.playing);
    });
    await _player.setUrl(_ensureHttps(widget.url));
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
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _toggle,
            icon: Icon(
              _isPlaying ? Icons.pause_circle : Icons.play_circle_fill,
              color: AppColor.postTileBgDarkBlue,
              size: 30,
            ),
          ),
          Expanded(
            child: AppText(
              widget.label,
              style: TextStyles.body(context).copyWith(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatPostTime(DateTime? timestamp) {
  if (timestamp == null) return '';
  final parsed = timestamp.toLocal();
  final now = DateTime.now();
  final diff = now.difference(parsed);
  final seconds = diff.inSeconds.abs();
  if (seconds < 60) return '${seconds}s ago';
  final minutes = diff.inMinutes.abs();
  if (minutes < 60) return '${minutes}m ago';
  final hours = diff.inHours.abs();
  if (hours < 24) return '${hours}h ago';
  final days = diff.inDays.abs();
  if (days < 7) return '${days}d ago';

  return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
}

String _formatVisibilityLabel(dynamic raw) {
  final value = (raw as String?)?.toLowerCase();
  switch (value) {
    case 'friends':
      return 'Friends';
    case 'myself':
    case 'only me':
      return 'Only me';
    default:
      return 'Public';
  }
}

IconData _iconForVisibility(dynamic raw) {
  final value = (raw as String?)?.toLowerCase();
  switch (value) {
    case 'friends':
      return CupertinoIcons.person_2_fill;
    case 'myself':
    case 'only me':
      return CupertinoIcons.lock_fill;
    default:
      return CupertinoIcons.globe;
  }
}

Map<String, dynamic> buildMomentDetailPayload(
  UserData user,
  UserMoment post,
  WidgetRef ref, {
  int? index,
}) {
  // Use cached state if available, otherwise fallback to post state
  final cachedState = ref.read(postStateProvider(post.id));
  final isLiked = cachedState?.isLiked ?? post.isLiked;
  final likeCount = cachedState?.likeCount ?? post.likeCount;
  final commentCount = cachedState?.commentCount ?? post.commentCount;

  return {
    'postId': post.id,
    'username': user.name ?? user.username ?? 'User',
    'profilePic': user.avatarUrl ?? '',
    'isFollowed': false,
    'hasLiked': isLiked,
    'postTime': _formatPostTime(post.createdAt ?? post.updatedAt),
    'text': post.description,
    'images': post.imageMedia.map((media) => _ensureHttps(media.url)).toList(),
    'audio': post.audioMedia.map((media) => _ensureHttps(media.url)).toList(),
    'likes': likeCount,
    'comments': commentCount,
    'tags': post.tags,
  };
}

String _ensureHttps(String url) {
  if (url.isEmpty) return url;
  if (url.startsWith('https://')) return url;
  if (url.startsWith('http://')) {
    return url.replaceFirst('http://', 'https://');
  }
  return 'https://$url';
}
