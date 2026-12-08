import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart' show AppText;
import '../providers/audio_sharing_provider.dart' show audioSharingProvider, currentTrackTitleProvider;
import '../providers/room_music_provider.dart';
import '../providers/room_socket_provider.dart';
import 'audio_player_bottom_sheet.dart';

/// Minimized music player bar. Tap to open full player bottom sheet. Music keeps playing when room is minimized.
class MiniAudioPlayerBar extends ConsumerWidget {
  const MiniAudioPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioSharingProvider);
    final trackTitle = ref.watch(currentTrackTitleProvider);
    final audioNotifier = ref.read(audioSharingProvider.notifier);

    if (audioState.currentAudioUrl == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: ScreenSize.width / 3.5,
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(50),
          bottomLeft: Radius.circular(50),
        ),
        border: Border.all(
          color: audioState.isAdmin
              ? AppColor.primary.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + 2,
      ),
      child: InkWell(
        onTap: () {
          final roomId = ref.read(roomSocketProvider).currentRoomId;
          if (roomId != null) {
            ref.read(roomMusicProvider.notifier).fetchRoomMusic(roomId);
          }
          showAudioPlayerBottomSheet(context);
        },
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            // Artwork placeholder
            Container(
              width: AspectSize.scale(context, 30),
              height: AspectSize.scale(context, 30),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.primary.withValues(alpha: 0.2),
              ),

              child: Icon(
                Icons.music_note_rounded,
                color: AppColor.primary,
                size: AspectSize.scale(context, 20),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // Title + status
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    trackTitle,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: audioState.isPlaying
                              ? AppColor.primary
                              : AppColor.white.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      AppText(
                        audioState.isPlaying ? 'Playing' : 'Paused',
                        style: TextStyles.caption2(context).copyWith(
                          color: AppColor.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                  // const SizedBox(height: 4),
                  // // Mini progress
                  // LayoutBuilder(
                  //   builder: (context, constraints) {
                  //     final progress =
                  //         audioState.duration != null &&
                  //             audioState.duration!.inMilliseconds > 0
                  //         ? (audioState.position.inMilliseconds /
                  //                   audioState.duration!.inMilliseconds)
                  //               .clamp(0.0, 1.0)
                  //         : 0.0;
                  //     final fillWidth = constraints.maxWidth * progress;
                  //     return Container(
                  //       height: 2,
                  //       decoration: BoxDecoration(
                  //         color: AppColor.white.withValues(alpha:0.15),
                  //         borderRadius: BorderRadius.circular(1),
                  //       ),
                  //       child: Stack(
                  //         alignment: Alignment.centerLeft,
                  //         children: [
                  //           if (fillWidth > 0)
                  //             Container(
                  //               width: fillWidth,
                  //               height: 2,
                  //               decoration: BoxDecoration(
                  //                 color: AppColor.primary.withValues(alpha:0.9),
                  //                 borderRadius: BorderRadius.circular(1),
                  //               ),
                  //             ),
                  //         ],
                  //       ),
                  //     );
                  //   },
                  // ),
                ],
              ),
            ),
            // const SizedBox(width: AppSpacing.xs),
            // Icon(
            //   Icons.keyboard_arrow_up_rounded,
            //   color: AppColor.white.withValues(alpha:0.6),
            //   size: 22,
            // ),
            // const SizedBox(width: 2),
            // IconButton(
            //   onPressed: () => audioNotifier.clearMedia(),
            //   icon: Icon(
            //     Icons.close_rounded,
            //     color: AppColor.white.withValues(alpha:0.75),
            //     size: 20,
            //   ),
            //   style: IconButton.styleFrom(
            //     padding: EdgeInsets.zero,
            //     minimumSize: const Size(36, 36),
            //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            //   ),
            //   tooltip: 'Stop',
            // ),
          ],
        ),
      ),
    );
  }
}
