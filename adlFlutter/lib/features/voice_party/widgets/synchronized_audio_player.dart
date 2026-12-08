import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class SynchronizedAudioPlayer extends ConsumerWidget {
  const SynchronizedAudioPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioSharingProvider);
    final trackTitle = ref.watch(currentTrackTitleProvider);
    final audioNotifier = ref.read(audioSharingProvider.notifier);

    // Don't show player if no audio is loaded
    if (audioState.currentAudioUrl == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsetsGeometry.only(top: AppSpacing.xs),
      // margin: EdgeInsets.symmetric(
      //   horizontal: AppSpacing.md,
      //   vertical: AppSpacing.xs,
      // ),
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.9),
        // borderRadius: BorderRadius.circular(12),
        // border: Border.all(
        //   color: audioState.isAdmin
        //       ? AppColor.primary.withValues(alpha:0.4)
        //       : Colors.transparent,
        //   width: 1,
        // ),
        border: Border(
          top: BorderSide(
            color: audioState.isAdmin
                ? AppColor.primary.withValues(alpha: 0.4)
                : Colors.transparent,
            width: 1,
          ),
          bottom: BorderSide(
            color: audioState.isAdmin
                ? AppColor.primary.withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: audioState.isAdmin
              ? () => _showVolumeControl(context, ref)
              : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                // Play/Pause button with better interactivity
                Container(
                  width: AspectSize.scale(context, 40),
                  height: AspectSize.scale(context, 40),
                  decoration: BoxDecoration(
                    color: audioState.isAdmin
                        ? AppColor.primary
                        : AppColor.primary.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    boxShadow: audioState.isAdmin
                        ? [
                            BoxShadow(
                              color: AppColor.primary.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: audioState.isAdmin
                        ? () => audioState.isPlaying
                              ? audioNotifier.pause()
                              : audioNotifier.play()
                        : null,
                    icon: Icon(
                      audioState.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: AspectSize.scale(context, 30),
                    ),
                  ),
                ),

                AppSpacing.sizedBoxSm,

                // Progress bar
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Track title and artist
                      Row(
                        children: [
                          Expanded(
                            child: AppText(
                              trackTitle,
                              style: TextStyles.body(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (audioState.isAdmin) ...[
                            AppSpacing.sizedBoxXs,
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: AppText(
                                'HOST',
                                style: TextStyles.caption(context).copyWith(
                                  color: AppColor.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      SizedBox(height: 2),

                      // Progress and time
                      Row(
                        children: [
                          // Progress bar
                          Expanded(
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                color: AppColor.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor:
                                    audioState.duration != null &&
                                        audioState.duration!.inMilliseconds > 0
                                    ? audioState.position.inMilliseconds /
                                          audioState.duration!.inMilliseconds
                                    : 0.0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColor.primary,
                                    borderRadius: BorderRadius.circular(1.5),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          AppSpacing.sizedBoxXs,

                          // Time display (compact)
                          AppText(
                            _formatDuration(audioState.position),
                            style: TextStyles.caption(context).copyWith(
                              color: AppColor.white.withValues(alpha: 0.7),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Status indicators
                if (!audioState.isInSync) ...[
                  AppSpacing.sizedBoxXs,
                  Icon(Icons.sync_problem, color: Colors.orange, size: 16),
                ] else if (audioState.isAdmin) ...[
                  AppSpacing.sizedBoxXs,
                  Icon(
                    Icons.volume_up,
                    color: AppColor.white.withValues(alpha: 0.6),
                    size: 16,
                  ),
                ],
                AppSpacing.sizedBoxXs,
                if (audioState.isAdmin)
                  IconButton(
                    onPressed: () => audioNotifier.stopMedia(),
                    icon: Icon(
                      Icons.stop_circle_outlined,
                      color: AppColor.white.withValues(alpha: 0.8),
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    tooltip: 'Stop music for all',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showVolumeControl(BuildContext context, WidgetRef ref) {
    final audioNotifier = ref.read(audioSharingProvider.notifier);
    final audioState = ref.read(audioSharingProvider);
    final trackTitle = ref.read(currentTrackTitleProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.bottomNavDarkBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with track info
            Row(
              children: [
                Icon(
                  audioState.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: AppColor.primary,
                  size: AspectSize.scale(context, 30),
                ),
                AppSpacing.sizedBoxMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        trackTitle,
                        style: TextStyles.body(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (audioState.artist != null)
                        AppText(
                          audioState.artist!,
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),

            AppSpacing.sizedBoxLg,

            // Volume control
            AppText(
              'Volume Control',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: AppColor.white),
            ),
            AppSpacing.sizedBoxMd,

            Slider(
              value: audioState.volume,
              onChanged: (value) => audioNotifier.setVolume(value),
              min: 0.0,
              max: 1.0,
              divisions: 20,
              activeColor: AppColor.primary,
              inactiveColor: AppColor.white.withValues(alpha: 0.3),
            ),

            AppSpacing.sizedBoxMd,

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => audioNotifier.setVolume(0.0),
                  icon: Icon(
                    Icons.volume_off,
                    color: AppColor.white.withValues(alpha: 0.7),
                  ),
                  tooltip: 'Mute',
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColor.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: AppText(
                    '${(audioState.volume * 100).round()}%',
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => audioNotifier.setVolume(1.0),
                  icon: Icon(
                    Icons.volume_up,
                    color: AppColor.white.withValues(alpha: 0.7),
                  ),
                  tooltip: 'Max Volume',
                ),
              ],
            ),

            AppSpacing.sizedBoxMd,

            // Quick actions
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildQuickActionButton(
                  context,
                  icon: Icons.pause,
                  label: 'Pause',
                  onPressed: audioState.isPlaying
                      ? () {
                          audioNotifier.pause();
                          Navigator.pop(context);
                        }
                      : null,
                ),
                AppSpacing.sizedBoxMd,
                _buildQuickActionButton(
                  context,
                  icon: Icons.play_arrow,
                  label: 'Resume',
                  onPressed: !audioState.isPlaying
                      ? () {
                          audioNotifier.play();
                          Navigator.pop(context);
                        }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: onPressed != null
              ? AppColor.primary.withValues(alpha: 0.1)
              : AppColor.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: onPressed != null
                ? AppColor.primary.withValues(alpha: 0.3)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: onPressed != null
                  ? AppColor.primary
                  : AppColor.white.withValues(alpha: 0.3),
              size: 18,
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              label,
              style: TextStyles.caption(context).copyWith(
                color: onPressed != null
                    ? AppColor.white
                    : AppColor.white.withValues(alpha: 0.3),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
