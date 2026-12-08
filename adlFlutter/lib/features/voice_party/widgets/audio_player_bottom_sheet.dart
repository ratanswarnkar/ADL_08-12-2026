import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart' show AppText;
import '../providers/audio_sharing_provider.dart';

/// Full music player in a bottom sheet: play/pause, next/prev, progress, volume, minimize, close.
void showAudioPlayerBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (context, scrollController) => AppImageBackground(
        child: Consumer(
          builder: (context, ref, _) {
            final audioState = ref.watch(audioSharingProvider);
            // Don't show player if no audio is loaded
            if (audioState.currentAudioUrl == null) {
              return const SizedBox.shrink();
            }
            return _AudioPlayerSheetContent(scrollController: scrollController);
          },
        ),
      ),
    ),
  );
}

class _AudioPlayerSheetContent extends ConsumerWidget {
  const _AudioPlayerSheetContent({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioSharingProvider);
    final trackTitle = ref.watch(currentTrackTitleProvider);
    final audioNotifier = ref.read(audioSharingProvider.notifier);
    final isAdmin = audioState.isAdmin;

    return ListView(
      controller: scrollController,
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
      ),
      shrinkWrap: true,
      children: [
        // Handle bar
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColor.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        // Title row: Now Playing + Minimize + Close
        Row(
          children: [
            Icon(Icons.music_note, color: AppColor.primary, size: 22),
            const SizedBox(width: AppSpacing.sm),
            AppText(
              'Now Playing',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            // Minimize - close sheet, keep playing
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColor.white.withValues(alpha: 0.7),
                size: 22,
              ),
              label: AppText(
                'Minimize',
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.white.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              icon: Icon(
                Icons.close,
                color: AppColor.bottomNavDarkBg.withValues(alpha: 0.7),
                size: 22,
              ),
              tooltip: 'Close',
            ),
          ],
        ),
        AppSpacing.sizedBoxMd,
        // Track info
        Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.music_note, color: AppColor.primary, size: 36),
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
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (audioState.artist != null) ...[
                    const SizedBox(height: 2),
                    AppText(
                      audioState.artist!,
                      style: TextStyles.caption(context).copyWith(
                        color: AppColor.white.withValues(alpha: 0.7),
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (isAdmin) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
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
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        AppSpacing.sizedBoxLg,
        // Progress bar - select position to force rebuild on every position tick
        Builder(
          builder: (context) {
            final position = ref.watch(
              audioSharingProvider.select((s) => s.position),
            );
            final duration = ref.watch(
              audioSharingProvider.select((s) => s.duration),
            );
            final effectiveDuration =
                duration != null && duration.inMilliseconds > 0
                ? duration
                : const Duration(minutes: 5);
            final progress =
                (position.inMilliseconds / effectiveDuration.inMilliseconds)
                    .clamp(0.0, 1.0);

            return Row(
              children: [
                AppText(
                  duration != null ? _formatDuration(position) : '--:--',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
                AppSpacing.sizedBoxSm,
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final fill = width * progress;
                      return GestureDetector(
                        onTapDown: isAdmin
                            ? (details) {
                                if (effectiveDuration.inMilliseconds > 0) {
                                  final tapPosition = details.localPosition.dx;
                                  final progressRatio = (tapPosition / width)
                                      .clamp(0.0, 1.0);
                                  final seekPosition = Duration(
                                    milliseconds:
                                        (progressRatio *
                                                effectiveDuration
                                                    .inMilliseconds)
                                            .round(),
                                  );
                                  audioNotifier.seekTo(seekPosition);
                                }
                              }
                            : null,
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColor.bottomNavDarkBg.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: AppColor.bottomNavDarkBg.withValues(
                                alpha: 0.1,
                              ),
                              width: 1,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              Container(
                                width: width,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppColor.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              if (fill > 0)
                                Container(
                                  width: fill,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: AppColor.primary.withValues(
                                      alpha: 0.9,
                                    ),
                                    borderRadius: BorderRadius.circular(3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColor.primary.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              if (fill > 0)
                                Positioned(
                                  left: fill - 8,
                                  child: Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: AppColor.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColor.white,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColor.primary.withValues(
                                            alpha: 0.4,
                                          ),
                                          blurRadius: 6,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                AppSpacing.sizedBoxSm,
                AppText(
                  duration != null ? _formatDuration(duration) : '--:--',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            );
          },
        ),
        AppSpacing.sizedBoxLg,
        // Playback controls: Prev | Play/Pause | Next (admin only)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ControlButton(
              icon: Icons.skip_previous_rounded,
              onPressed: isAdmin ? () => _rewind(ref) : null,
              onLongPress: isAdmin ? () => _rewindLongPress(ref) : null,
            ),
            AppSpacing.sizedBoxLg,
            _ControlButton(
              icon: audioState.isPlaying
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              size: 56,
              onPressed: isAdmin
                  ? () {
                      if (audioState.isPlaying) {
                        audioNotifier.pause();
                      } else {
                        audioNotifier.play();
                      }
                    }
                  : null,
            ),
            AppSpacing.sizedBoxLg,
            _ControlButton(
              icon: Icons.skip_next_rounded,
              onPressed: isAdmin ? () => _fastForward(ref) : null,
              onLongPress: isAdmin ? () => _fastForwardLongPress(ref) : null,
            ),
          ],
        ),
        AppSpacing.sizedBoxLg,
        if (isAdmin) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await audioNotifier.stopMedia();
                if (context.mounted && Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.stop_circle_outlined, size: 20),
              label: AppText(
                'Stop music for all',
                style: TextStyles.body(context).copyWith(
                  color: AppColor.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.bottomNavDarkBg,
                side: BorderSide(
                  color: AppColor.bottomNavDarkBg.withValues(alpha: 0.4),
                ),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              ),
            ),
          ),
          AppSpacing.sizedBoxLg,
        ],
        // Volume
        Row(
          children: [
            Icon(
              Icons.volume_up_rounded,
              color: AppColor.white.withValues(alpha: 0.7),
              size: 20,
            ),
            AppSpacing.sizedBoxSm,
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColor.primary,
                  inactiveTrackColor: AppColor.white.withValues(alpha: 0.2),
                  thumbColor: AppColor.primary,
                ),
                child: Slider(
                  value: audioState.volume,
                  onChanged: isAdmin
                      ? (value) => audioNotifier.setVolume(value)
                      : null,
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                ),
              ),
            ),
            AppText(
              '${(audioState.volume * 100).round()}%',
              style: TextStyles.caption(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

// Fast forward by 10 seconds
void _fastForward(WidgetRef ref) {
  final audioState = ref.read(audioSharingProvider);
  final audioNotifier = ref.read(audioSharingProvider.notifier);

  final currentPosition = audioState.position;
  final newPosition = currentPosition + const Duration(seconds: 10);

  // If duration is available and valid, clamp to duration
  // Otherwise, allow seeking forward without limit (for streaming audio)
  final clampedPosition =
      (audioState.duration != null && audioState.duration!.inMilliseconds > 0)
      ? (newPosition > audioState.duration!
            ? audioState.duration!
            : newPosition)
      : newPosition;

  audioNotifier.seekTo(clampedPosition);
}

// Rewind by 10 seconds
void _rewind(WidgetRef ref) {
  final audioState = ref.read(audioSharingProvider);
  final audioNotifier = ref.read(audioSharingProvider.notifier);

  final currentPosition = audioState.position;
  final newPosition = currentPosition - const Duration(seconds: 10);

  // Always clamp rewind to not go below zero
  final clampedPosition = newPosition < Duration.zero
      ? Duration.zero
      : newPosition;

  audioNotifier.seekTo(clampedPosition);
}

// Long press handlers for faster seeking (30 seconds)
void _fastForwardLongPress(WidgetRef ref) {
  final audioState = ref.read(audioSharingProvider);
  final audioNotifier = ref.read(audioSharingProvider.notifier);

  final currentPosition = audioState.position;
  final newPosition = currentPosition + const Duration(seconds: 30);

  final clampedPosition =
      (audioState.duration != null && audioState.duration!.inMilliseconds > 0)
      ? (newPosition > audioState.duration!
            ? audioState.duration!
            : newPosition)
      : newPosition;

  audioNotifier.seekTo(clampedPosition);
}

void _rewindLongPress(WidgetRef ref) {
  final audioState = ref.read(audioSharingProvider);
  final audioNotifier = ref.read(audioSharingProvider.notifier);

  final currentPosition = audioState.position;
  final newPosition = currentPosition - const Duration(seconds: 30);

  final clampedPosition = newPosition < Duration.zero
      ? Duration.zero
      : newPosition;

  audioNotifier.seekTo(clampedPosition);
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    this.onPressed,
    this.onLongPress,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(size / 2),
        splashColor: AppColor.primary.withValues(alpha: 0.3),
        highlightColor: AppColor.primary.withValues(alpha: 0.1),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: (onPressed != null || onLongPress != null)
                ? AppColor.primary.withValues(alpha: 0.2)
                : AppColor.white.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: size * 0.5,
            color: (onPressed != null || onLongPress != null)
                ? AppColor.primary
                : AppColor.white.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
