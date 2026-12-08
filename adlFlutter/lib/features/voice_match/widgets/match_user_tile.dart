import 'dart:ui';

import 'package:grandMastii/features/voice_match/providers/audio_player_controller.dart';
import 'package:grandMastii/features/voice_match/providers/audio_player_state.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../features/settings/providers/config_provider.dart';
import '../../../features/settings/models/profile_background.dart';
import '../models/voice_match_user.dart';
import 'dart:math' as math;

class MatchUserTile extends ConsumerWidget {
  final VoiceMatchUser user;
  final double? width;
  final Function(String)? onActionTap;
  final String? swipeDirection; // 'left' or 'right'

   MatchUserTile({
    super.key,
    required this.user,
    this.onActionTap,
    this.width,
    this.swipeDirection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioPlayerProvider);
    final profileBackgrounds = ref.watch(profileBackgroundProvider);
    final profilePic = user.avatarUrl;
    final username = user.displayName;
    final imageUrl = user.avatarUrl; // Use avatar as main image
    final age = user.age;
    final interest = user.rashi ?? 'Not specified'; // Use rashi as interest for now
    final backgroundImageUrl = profileBackgrounds[0].url;
    // _getRandomBackgroundImage(profileBackgrounds);
    return Container(
      width: ScreenSize.width / (width ?? 1),
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        top: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:.1),
            offset: const Offset(0, 0),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: ScreenSize.height / 1.6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black,
              // border: Border.all(),
              // backgroundBlendMode: BlendMode.darken,
              // image: DecorationImage(
              //   image: NetworkImage(backgroundImageUrl ?? imageUrl),
              //   fit: BoxFit.cover,
              //   // opacity: 0.5,
              // ),
            ),
            child: Stack(
              alignment: AlignmentGeometry.center,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(20),
                    child: Material(
                      color: Colors.transparent,
                      child: CachedImage(
                        imageUrl: backgroundImageUrl ?? imageUrl,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                      child: Material(color: Colors.transparent),
                    ),
                  ),
                ),
                // Swipe direction indicators
                if (swipeDirection == 'right')
                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    child: AnimatedOpacity(
                      opacity: swipeDirection == 'right' ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        padding: EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha:0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withValues(alpha:0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          CupertinoIcons.star_fill,
                          color: AppColor.white,
                          size: AspectSize.scale(context, 28),
                        ),
                      ),
                    ),
                  ),
                if (swipeDirection == 'left')
                  Positioned(
                    top: AppSpacing.md,
                    right: AppSpacing.md,
                    child: AnimatedOpacity(
                      opacity: swipeDirection == 'left' ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        padding: EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha:0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withValues(alpha:0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          CupertinoIcons.clear,
                          color: AppColor.white,
                          size: AspectSize.scale(context, 28),
                        ),
                      ),
                    ),
                  ),
                // Main content
                Column(
                  children: [
                    SizedBox(height: ScreenSize.height / 16),
                    CircleAvatar(
                      radius: AspectSize.scale(context, 50),
                      backgroundImage: NetworkImage(profilePic),
                    ),
                    AppSpacing.sizedBoxLg,
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm * 1.5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: Colors.pink,
                      ),
                      child: AppText(
                        age,
                        style: TextStyles.viewAllBtn(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                    AppText(
                      username,
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm * 1.5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColor.white),
                      ),
                      child: AppText(
                        interest,
                        style: TextStyles.viewAllBtn(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.sizedBoxLg,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              actionIcon(
                context,
                CupertinoIcons.clear,
                onTap: onActionTap != null
                    ? () => onActionTap!('reject')
                    : null,
              ),
              _buildPlayButton(
                context,
                audioState,
                ref,
                user.verifyAudioUrl ?? '',
              ),
              actionIcon(
                context,
                CupertinoIcons.star,
                iconColor: Colors.red,
                onTap: onActionTap != null ? () => onActionTap!('super') : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton(
    BuildContext context,
    AudioPlayerState audioState,
    WidgetRef ref,
    String url,
  ) {
    final isLoading = audioState.isLoading;
    final isPlaying = audioState.isPlaying;
    final isPaused = audioState.status == AudioPlayerStatus.paused;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () {
              if (isPlaying) {
                ref.read(audioPlayerProvider.notifier).pause();
              } else if (isPaused) {
                ref.read(audioPlayerProvider.notifier).resume();
              } else {
                ref.read(audioPlayerProvider.notifier).playRandomAudio(url);
              }
            },
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade200.withValues(alpha:.8),
        ),
        child: isLoading
            ? SizedBox(
                width: AspectSize.scale(context, 30),
                height: AspectSize.scale(context, 30),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary),
                ),
              )
            : Icon(
                isPlaying
                    ? CupertinoIcons.pause_fill
                    : CupertinoIcons.play_arrow_solid,
                size: AspectSize.scale(context, 30),
                color: isLoading ? Colors.grey : null,
              ),
      ),
    );
  }

  Widget actionIcon(
    BuildContext context,
    IconData icon, {
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade200.withValues(alpha:.8),
        ),
        child: Icon(
          icon,
          size: AspectSize.scale(context, 30),
          color: iconColor,
        ),
      ),
    );
  }

  int _bgIndex = 0;

  String? getNextBackgroundImage(List<ProfileBackground> backgrounds) {
    if (backgrounds.isEmpty) return null;

    final image = backgrounds[_bgIndex].url;
    _bgIndex = (_bgIndex + 1) % backgrounds.length; // loop
    return image;
  }
}
