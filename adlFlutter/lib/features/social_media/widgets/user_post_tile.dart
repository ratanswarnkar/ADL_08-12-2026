import 'dart:async';
import 'dart:ui';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/social_media/widgets/animated_like_button.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../profile/widgets/moments_action_sheet.dart';

class UserPostTile extends StatelessWidget {
  const UserPostTile({
    super.key,
    required this.username,
    required this.profilePic,
    required this.isFollowed,
    required this.postTime,
    required this.text,
    required this.images,
    required this.likes,
    required this.comments,
    this.onTap,
    this.onImageTap,
    this.audioClips = const [],
    this.tags = const [],
    this.location,
    this.visibility,
    this.hasLiked = false,
    this.onLikeTap,
    this.onDoubleTap,
    this.onFollowTap,
    this.onChatTap,
    this.isCurrentUserPost = false,
    this.isUserActive = false,
    this.userId,
    this.postId,
  });

  final String username;
  final String profilePic;
  final bool isFollowed;
  final String postTime;
  final String text;
  final List<String> images;
  final int likes;
  final int comments;
  final void Function()? onTap;
  final void Function()? onDoubleTap;
  final void Function(int index)? onImageTap;
  final List<String> audioClips;
  final List<String> tags;
  final String? location;
  final String? visibility;
  final bool hasLiked;
  final VoidCallback? onLikeTap;
  final VoidCallback? onFollowTap;
  final VoidCallback? onChatTap;
  final bool isCurrentUserPost;
  final bool isUserActive;
  final int? userId;
  final int? postId;

  @override
  Widget build(BuildContext context) {
    final trimmedText = text.trim();
    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          if (trimmedText.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            AppText(
              trimmedText,
              style: TextStyles.body1(context).copyWith(
                color: Colors.black.withValues(alpha: .7),
                height: 1.3,
              ),
            ),
          ],
          if (location != null && location!.trim().isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: AspectSize.scale(context, 16),
                  color: Colors.black54,
                ),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppText(
                    location!,
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.black54, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          if (tags.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: tags
                  .map(
                    (tag) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppText(
                        tag.startsWith('#') ? tag : '#$tag',
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: Colors.black54),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (images.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            GestureDetector(
              onDoubleTap: onDoubleTap,
              child: _buildMediaPreview(context),
            ),
          ],
          if (audioClips.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            Column(
              children: [
                for (int i = 0; i < audioClips.length; i++)
                  _AudioAttachmentTile(
                    url: _ensureHttps(audioClips[i]),
                    label: 'Voice message ${i + 1}',
                  ),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.md),

          _buildFooter(context),
        ],
      ),
    );

    if (onTap != null || onDoubleTap != null) {
      return GestureDetector(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        child: content,
      );
    }
    return content;
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: userId != null && userId! > 0
              ? () {
                  context.push(
                    RoutePath.userProfileVisit,
                    extra: {'userId': userId!},
                  );
                }
              : null,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CachedCircleAvatar(imageUrl: profilePic, radius: 25),
              // CircleAvatar(
              //   radius: 25,
              //   backgroundImage: profilePic.isNotEmpty
              //       ? NetworkImage(profilePic)
              //       : null,
              //   child: profilePic.isEmpty
              //       ? Icon(CupertinoIcons.person_fill, color: AppColor.white)
              //       : null,
              // ),
              // Green active indicator
              if (isUserActive)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColor.postTileBgDarkBlue,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: GestureDetector(
            onTap: userId != null && userId! > 0
                ? () {
                    context.push(
                      RoutePath.userProfileVisit,
                      extra: {'userId': userId!},
                    );
                  }
                : null,
            child: AppText(
              username,
              style: TextStyles.body1(context).copyWith(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
                decorationColor: AppColor.white.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
        // Only show visibility for current user's posts
        if (isCurrentUserPost &&
            visibility != null &&
            visibility!.isNotEmpty) ...[
          Icon(
            _iconForVisibility(visibility),
            color: Colors.black,
            size: AspectSize.scale(context, 18),
          ),
          SizedBox(width: AppSpacing.xs),
          AppText(
            visibility!.toUpperCase(),
            style: TextStyles.caption(
              context,
            ).copyWith(color: Colors.black.withValues(alpha: .6)),
          ),
          SizedBox(width: AppSpacing.sm),
        ],
        // Only show follow/chat button if it's not the current user's post
        if (!isCurrentUserPost) ...[
          if (!isFollowed)
            GestureDetector(
              onTap: onFollowTap,
              child: _buildStatusChip(
                context,
                label: 'Follow',
                backgroundColor: AppColor.activeBlue,
                img: Assets.assets.icons.addPeople.path,
                foregroundColor: AppColor.white,
              ),
            ),
          if (isFollowed)
            GestureDetector(
              onTap: onChatTap,
              child: _buildStatusChip(
                context,
                label: 'Chat',
                backgroundColor: Colors.transparent,
                icon: CupertinoIcons.chat_bubble_text,
                foregroundColor: AppColor.white,
              ),
            ),
        ],

        if (isCurrentUserPost && postId != null)
          GestureDetector(
            onTap: () => showPostOwnerActionsSheet(context, postId: postId!),
            child: Icon(Icons.more_vert, color: Colors.black),
          ),
      ],
    );
  }

  Widget _buildStatusChip(
    BuildContext context, {
    required String label,
    String? img,
    IconData? icon,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    return Container(
      margin: EdgeInsets.only(right: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: Colors.grey.shade50.withValues(alpha: .2)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          if (img != null) ...[
            ImageIcon(
              AssetImage(img),
              color: AppColor.white,
              size: AspectSize.scale(context, 18),
            ),
            AppSpacing.sizedBoxSm,
          ],
          if (icon != null) ...[
            Icon(
              icon,
              color: foregroundColor,
              size: AspectSize.scale(context, 15),
            ),
            AppSpacing.sizedBoxSm,
          ],
          AppText(
            label,
            style: TextStyles.viewAllBtn(
              context,
            ).copyWith(color: foregroundColor),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        AppText(
          postTime,
          style: TextStyles.viewAllBtn(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha: .4)),
        ),
        const Spacer(),
        AnimatedLikeButton(
          hasLiked: hasLiked,
          likeCount: likes,
          onTap: onLikeTap,
          icon: CupertinoIcons.hand_thumbsup,
          likedIcon: CupertinoIcons.hand_thumbsup_fill,
          size: 20,
          color: AppColor.bottomNavDarkBg.withValues(alpha: .6),
          likedColor: AppColor.primary,
          backgroundColor: Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(20),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          labelStyle: TextStyles.body1(context).copyWith(
            color: AppColor.bottomNavDarkBg.withValues(alpha: .7),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        _buildActionStat(context, icon: Icons.comment, value: comments),
      ],
    );
  }

  Widget _buildActionStat(
    BuildContext context, {
    required IconData icon,
    required int value,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColor.bottomNavDarkBg.withValues(alpha: .5)),
        AppSpacing.sizedBoxSm,
        AppText(
          '$value',
          style: TextStyles.body1(context).copyWith(
            color: AppColor.bottomNavDarkBg.withValues(alpha: .6),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMediaPreview(BuildContext context) {
    if (images.length == 1) {
      return _buildSingleImage(images.first);
    }
    return _buildImageGrid(context);
  }

  Widget _buildSingleImage(String imageUrl) {
    return GestureDetector(
      onTap: () => onImageTap?.call(0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 4 / 4,
          child: CachedImage(imageUrl: imageUrl, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    final displayImages = images.length > 6 ? images.sublist(0, 6) : images;
    final overflowCount = images.length - displayImages.length;
    final crossAxisCount = images.length == 2 ? 2 : 3;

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
          onTap: () => onImageTap?.call(index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isLocked)
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: CachedImage(
                      imageUrl: displayImages[index],
                      fit: BoxFit.cover,
                      color: Colors.black.withValues(alpha: .25),
                      colorBlendMode: BlendMode.darken,
                    ),
                  )
                else
                  CachedImage(
                    imageUrl: displayImages[index],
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

  IconData _iconForVisibility(String? raw) {
    final value = raw?.toLowerCase();
    switch (value) {
      case 'friends':
        return CupertinoIcons.person_2_fill;
      case 'private':
      case 'only me':
      case 'myself':
        return CupertinoIcons.lock_fill;
      default:
        return CupertinoIcons.globe;
    }
  }
}

class _AudioAttachmentTile extends StatefulWidget {
  const _AudioAttachmentTile({required this.url, required this.label});

  final String url;
  final String label;

  @override
  State<_AudioAttachmentTile> createState() => _AudioAttachmentTileState();
}

class _AudioAttachmentTileState extends State<_AudioAttachmentTile> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  StreamSubscription<PlayerState>? _subscription;
  final AudioPlaybackCoordinator _coordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _subscription = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state.playing);
    });
    _player.setUrl(widget.url);
  }

  Future<void> _toggle() async {
    if (_player.playerState.playing) {
      await _player.pause();
      _coordinator.release(_player);
    } else {
      await _coordinator.activate(_player);
      await _player.seek(Duration.zero);
      await _player.play();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _coordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _toggle,
            icon: Icon(
              _isPlaying ? Icons.pause_circle : Icons.play_circle_fill,
              color: AppColor.primary,
              size: 30,
            ),
          ),
          Expanded(
            child: AppText(
              widget.label,
              style: TextStyles.body(
                context,
              ).copyWith(color: AppColor.white.withValues(alpha: .85)),
            ),
          ),
        ],
      ),
    );
  }
}

String _ensureHttps(String url) {
  if (url.isEmpty) return url;
  if (url.startsWith('https://')) return url;
  if (url.startsWith('http://')) {
    return url.replaceFirst('http://', 'https://');
  }
  return 'https://$url';
}
