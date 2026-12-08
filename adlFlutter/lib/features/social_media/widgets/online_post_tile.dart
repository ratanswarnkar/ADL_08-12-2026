import 'dart:async';
import 'dart:ui';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/social_media/widgets/animated_like_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../profile/widgets/moments_action_sheet.dart';

class OnlinePostTile extends StatelessWidget {
  const OnlinePostTile({
    super.key,
    required this.username,
    required this.profilePic,
    required this.isFollowed,
    required this.postTime,
    required this.text,
    required this.images,
    required this.likes,
    required this.comments,
    this.audioClips = const [],
    this.tags = const [],
    this.location,
    this.visibility,
    this.hasLiked = false,
    this.onTap,
    this.onDoubleTap,
    this.onImageTap,
    this.onLikeTap,
    this.onFollowTap,
    this.onChatTap,
    this.isCurrentUserPost = false,
    this.isUserActive = false,
    this.useLightTheme = false,
    this.userId,
    this.postId,
  });

  final String username;
  final String profilePic;
  final bool isFollowed;
  final String postTime;
  final String text;
  final List<String> images;
  final List<String> audioClips;
  final List<String> tags;
  final String? location;
  final String? visibility;
  final int likes;
  final int comments;
  final bool hasLiked;
  final void Function()? onTap;
  final void Function()? onDoubleTap;
  final void Function(int index)? onImageTap;
  final VoidCallback? onLikeTap;
  final VoidCallback? onFollowTap;
  final VoidCallback? onChatTap;
  final bool isCurrentUserPost;
  final bool isUserActive;
  final bool useLightTheme;
  final int? userId;
  final int? postId;

  @override
  Widget build(BuildContext context) {
    final trimmedText = text.trim();
    final colors = useLightTheme
        ? _OnlinePostTileColors.light()
        : _OnlinePostTileColors.dark();
    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderColor, width: 2),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(20),
          topLeft: Radius.circular(50),
          bottomRight: Radius.circular(20),
          bottomLeft: Radius.circular(15),
        ),
        color: colors.backgroundColor,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                CachedCircleAvatar(
                  imageUrl: profilePic,
                  radius: AspectSize.scale(context, 30),
                ),
                if (isUserActive)
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.activeIndicatorBorderColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.sizedBoxMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, colors),
                if (location != null && location!.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: colors.locationIconColor,
                      ),
                      SizedBox(width: AppSpacing.xs),
                      AppText(
                        location!,
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: colors.locationTextColor),
                      ),
                    ],
                  ),
                ],
                if (trimmedText.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.md),
                  AppText(
                    trimmedText,
                    style: TextStyles.body1(
                      context,
                    ).copyWith(color: colors.secondaryTextColor, height: 1.3),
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
                              color: colors.tagBackgroundColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: AppText(
                              tag.startsWith('#') ? tag : '#$tag',
                              style: TextStyles.caption(
                                context,
                              ).copyWith(color: colors.tagTextColor),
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
                        _OnlineAudioAttachmentTile(
                          url: _ensureHttps(audioClips[i]),
                          label: 'Voice message ${i + 1}',
                          useLightTheme: colors.isLight,
                        ),
                    ],
                  ),
                ],
                SizedBox(height: AppSpacing.sm),
                _buildFooter(context, colors),
              ],
            ),
          ),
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

  Widget _buildHeader(BuildContext context, _OnlinePostTileColors colors) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                child: AppText(
                  username,
                  style: TextStyles.body1(context).copyWith(
                    color: colors.primaryTextColor,
                    fontWeight: FontWeight.w600,
                    // decoration: userId != null && userId! > 0
                    //     ? TextDecoration.underline
                    //     : null,
                    // decorationColor: colors.primaryTextColor.withValues(alpha:0.5),
                  ),
                ),
              ),
              if (isCurrentUserPost &&
                  visibility != null &&
                  visibility!.isNotEmpty)
                Row(
                  children: [
                    Icon(
                      _iconForVisibility(visibility),
                      color: colors.metaTextColor,
                      size: 14,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    AppText(
                      visibility!.toUpperCase(),
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: colors.metaTextColor),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (!isCurrentUserPost) ...[
          if (!isFollowed)
            GestureDetector(
              onTap: onFollowTap,
              child: _buildStatusChip(
                context,
                label: 'Follow',
                backgroundColor: colors.followChipBackground,
                foregroundColor: colors.followChipTextColor,
                borderColor: colors.chipBorderColor,
                icon: CupertinoIcons.person_add,
              ),
            )
          else
            GestureDetector(
              onTap: onChatTap,
              child: _buildStatusChip(
                context,
                label: 'Chat',
                backgroundColor: colors.chatChipBackground,
                foregroundColor: colors.chatChipTextColor,
                borderColor: colors.chipBorderColor,
                icon: CupertinoIcons.chat_bubble_text,
              ),
            ),
        ],
        if (isCurrentUserPost && postId != null)
          IconButton(
            onPressed: () =>
                showPostOwnerActionsSheet(context, postId: postId!),
            icon: Icon(Icons.more_vert, color: colors.moreIconColor),
          ),

      ],
    );
  }

  Widget _buildStatusChip(
    BuildContext context, {
    required String label,
    required Color backgroundColor,
    required Color foregroundColor,
    required Color borderColor,
    IconData? icon,
  }) {
    return Container(
      margin: EdgeInsets.only(right: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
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

  Widget _buildFooter(BuildContext context, _OnlinePostTileColors colors) {
    return Row(
      children: [
        AppText(
          postTime,
          style: TextStyles.viewAllBtn(
            context,
          ).copyWith(color: colors.metaTextColor),
        ),
        const Spacer(),
        AnimatedLikeButton(
          hasLiked: hasLiked,
          likeCount: likes,
          onTap: onLikeTap,
          icon: CupertinoIcons.hand_thumbsup,
          likedIcon: CupertinoIcons.hand_thumbsup_fill,
          size: 20,
          color: colors.likeIconColor,
          likedColor: AppColor.primary,
          backgroundColor: colors.likeButtonBackground,
          borderRadius: BorderRadius.circular(20),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          labelStyle: TextStyles.body1(
            context,
          ).copyWith(color: colors.likeLabelColor, fontWeight: FontWeight.w600),
        ),
        SizedBox(width: AppSpacing.md),
        _buildActionStat(
          context,
          colors: colors,
          icon: Icons.comment,
          value: comments,
        ),
      ],
    );
  }

  Widget _buildActionStat(
    BuildContext context, {
    required _OnlinePostTileColors colors,
    required IconData icon,
    required int value,
  }) {
    return Row(
      children: [
        IconButton(onPressed: () {}, icon: Icon(icon), color: colors.iconColor),
        AppText(
          '$value',
          style: TextStyles.body1(context).copyWith(
            color: colors.actionTextColor,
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
          aspectRatio: 4 / 2,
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
                      color: Colors.black.withValues(alpha:.25),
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
                    color: Colors.black.withValues(alpha:isLocked ? .35 : .45),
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

class _OnlineAudioAttachmentTile extends StatefulWidget {
  const _OnlineAudioAttachmentTile({
    required this.url,
    required this.label,
    required this.useLightTheme,
  });

  final String url;
  final String label;
  final bool useLightTheme;

  @override
  State<_OnlineAudioAttachmentTile> createState() =>
      _OnlineAudioAttachmentTileState();
}

class _OnlineAudioAttachmentTileState
    extends State<_OnlineAudioAttachmentTile> {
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
    final isLight = widget.useLightTheme;
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isLight
            ? Colors.black.withValues(alpha:.05)
            : Colors.white.withValues(alpha:.08),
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
              style: TextStyles.body(context).copyWith(
                color: isLight
                    ? Colors.black87
                    : AppColor.white.withValues(alpha:.85),
              ),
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

class _OnlinePostTileColors {
  const _OnlinePostTileColors({
    required this.backgroundColor,
    required this.borderColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.metaTextColor,
    required this.tagBackgroundColor,
    required this.tagTextColor,
    required this.locationIconColor,
    required this.locationTextColor,
    required this.followChipBackground,
    required this.followChipTextColor,
    required this.chatChipBackground,
    required this.chatChipTextColor,
    required this.chipBorderColor,
    required this.moreIconColor,
    required this.iconColor,
    required this.actionTextColor,
    required this.likeButtonBackground,
    required this.likeIconColor,
    required this.likeLabelColor,
    required this.activeIndicatorBorderColor,
    required this.isLight,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color metaTextColor;
  final Color tagBackgroundColor;
  final Color tagTextColor;
  final Color locationIconColor;
  final Color locationTextColor;
  final Color followChipBackground;
  final Color followChipTextColor;
  final Color chatChipBackground;
  final Color chatChipTextColor;
  final Color chipBorderColor;
  final Color moreIconColor;
  final Color iconColor;
  final Color actionTextColor;
  final Color likeButtonBackground;
  final Color likeIconColor;
  final Color likeLabelColor;
  final Color activeIndicatorBorderColor;
  final bool isLight;

  static _OnlinePostTileColors light() {
    return _OnlinePostTileColors(
      backgroundColor: Colors.white,
      borderColor: Colors.grey.withValues(alpha:.15),
      primaryTextColor: Colors.black87,
      secondaryTextColor: Colors.black87,
      metaTextColor: Colors.black45,
      tagBackgroundColor: Colors.black.withValues(alpha:.05),
      tagTextColor: Colors.black87,
      locationIconColor: Colors.black45,
      locationTextColor: Colors.black54,
      followChipBackground: Colors.black.withValues(alpha:.05),
      followChipTextColor: Colors.black87,
      chatChipBackground: Colors.black.withValues(alpha:.04),
      chatChipTextColor: Colors.black87,
      chipBorderColor: Colors.black12,
      moreIconColor: Colors.black87,
      iconColor: Colors.black45,
      actionTextColor: Colors.black54,
      likeButtonBackground: Colors.black.withValues(alpha:.05),
      likeIconColor: Colors.black45,
      likeLabelColor: Colors.black87,
      activeIndicatorBorderColor: Colors.white,
      isLight: true,
    );
  }

  static _OnlinePostTileColors dark() {
    return _OnlinePostTileColors(
      backgroundColor: Colors.purple.withValues(alpha:.12),
      borderColor: Colors.purple.withValues(alpha:.3),
      primaryTextColor: AppColor.white.withValues(alpha:.95),
      secondaryTextColor: AppColor.white.withValues(alpha:.7),
      metaTextColor: AppColor.white.withValues(alpha:.4),
      tagBackgroundColor: Colors.white.withValues(alpha:.08),
      tagTextColor: AppColor.white,
      locationIconColor: AppColor.white.withValues(alpha:.6),
      locationTextColor: AppColor.white.withValues(alpha:.6),
      followChipBackground: CupertinoColors.systemBlue,
      followChipTextColor: AppColor.white.withValues(alpha:.85),
      chatChipBackground: Colors.transparent,
      chatChipTextColor: AppColor.white,
      chipBorderColor: Colors.grey.shade50.withValues(alpha: .2),
      moreIconColor: AppColor.white.withValues(alpha:.9),
      iconColor: AppColor.white.withValues(alpha:.5),
      actionTextColor: AppColor.white.withValues(alpha:.6),
      likeButtonBackground: Colors.white.withValues(alpha:.08),
      likeIconColor: AppColor.white.withValues(alpha:.6),
      likeLabelColor: AppColor.white.withValues(alpha:.7),
      activeIndicatorBorderColor: Colors.purple.shade100,
      isLight: false,
    );
  }
}
