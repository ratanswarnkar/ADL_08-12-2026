import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Dialog showing mic options for admin users
class AdminMicOptionsDialog extends ConsumerWidget {
  const AdminMicOptionsDialog({
    super.key,
    required this.position,
  });

  final int position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomState = ref.watch(roomSocketProvider).roomState;
    final isPositionLocked = roomState.isPositionLocked(position);
    final hasMember = roomState.members.any(
      (m) => m.micPosition == position && m.leftAt == null,
    );
    final currentUserPosition = roomState.currentUserPosition;
    final isCurrentUserOnThisSeat = currentUserPosition == position;

    return Container(
      padding:  EdgeInsets.only(left: AppSpacing.md,right: AppSpacing.md,top: AppSpacing.md,bottom: AppSpacing.bottomPad(context)),
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        // mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Mic Options',
            style: TextStyles.heading4(context).copyWith(
              color: AppColor.white,
            ),
          ),
          AppSpacing.sizedBoxMd,
          // Option 1: Sit on mic or Leave mic
          _buildOption(
            context,
            icon: isCurrentUserOnThisSeat
                ? CupertinoIcons.mic_slash
                : CupertinoIcons.mic_fill,
            title: isCurrentUserOnThisSeat ? 'Leave Mic' : 'Sit on Mic',
            onTap: () {
              context.pop();
              final roomSocketController = ref.read(roomSocketProvider.notifier);
              if (isCurrentUserOnThisSeat) {
                // Leave the mic by standing up
                roomSocketController.standUp();
              } else {
                // Sit on the position
                roomSocketController.sitOnPosition(position);
              }
            },
          ),
          AppSpacing.sizedBoxSm,
          // Option 2: Lock/Unlock mic (only admin)
          _buildOption(
            context,
            icon: isPositionLocked
                ? CupertinoIcons.lock_open
                : CupertinoIcons.lock,
            title: isPositionLocked ? 'Unlock Mic' : 'Lock Mic',
            subtitle: 'Only admin can sit on locked mics',
            onTap: () {
              context.pop();
              // TODO: Implement lock/unlock mic position
              // This would need backend support
            },
          ),
          AppSpacing.sizedBoxSm,
          // Option 3: Mute sound (if someone is on the position)
          if (hasMember)
            _buildOption(
              context,
              icon: CupertinoIcons.speaker_slash,
              title: 'Mute Sound',
              subtitle: 'Mute audio for user on this position',
              onTap: () {
                context.pop();
                // TODO: Implement mute user on position
                // This would need backend support
              },
            ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.white, size: 24),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null)
                    AppText(
                      subtitle,
                      style: TextStyles.caption2(context).copyWith(
                        color: AppColor.white.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColor.white.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog showing mic options for regular users (bottom left mic button)
class UserMicOptionsDialog extends ConsumerWidget {
  const UserMicOptionsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(voicePartyCallProvider);
    final callController = ref.read(voicePartyCallProvider.notifier);
    final liveKitService = ref.read(liveKitServiceProvider);

    return Container(
      padding:  EdgeInsets.only(left: AppSpacing.md,right: AppSpacing.md,top: AppSpacing.md,bottom: AppSpacing.bottomPad(context)),

      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Mic Options',
            style: TextStyles.heading4(context).copyWith(
              color: AppColor.white,
            ),
          ),
          AppSpacing.sizedBoxMd,
          // Option 1: Mute/Unmute mic
          _buildOption(
            context,
            icon: callState.isMuted
                ? CupertinoIcons.mic_fill
                : CupertinoIcons.mic_slash,
            title: callState.isMuted ? 'Unmute Mic' : 'Mute Mic',
            onTap: () {
              Navigator.pop(context);
              callController.toggleMute();
            },
          ),
          AppSpacing.sizedBoxSm,
          // Option 2: Mute/Unmute room sound
          _buildOption(
            context,
            icon: callState.isSpeakerEnabled
                ? CupertinoIcons.speaker_slash
                : CupertinoIcons.speaker_2,
            title: callState.isSpeakerEnabled
                ? 'Mute Room Sound'
                : 'Unmute Room Sound',
            onTap: () {
              Navigator.pop(context);
              liveKitService.toggleSpeaker();
            },
          ),
          AppSpacing.sizedBoxSm,
          // Option 3: Mute both
          _buildOption(
            context,
            icon: Icons.volume_off,
            title: 'Mute Both',
            subtitle: 'Mute mic and room sound',
            onTap: () {
              Navigator.pop(context);
              if (!callState.isMuted) {
                callController.toggleMute();
              }
              if (callState.isSpeakerEnabled) {
                liveKitService.toggleSpeaker();
              }
            },
          ),
          AppSpacing.sizedBoxSm,
          // Option 4: Unmute both
          _buildOption(
            context,
            icon: Icons.volume_up,
            title: 'Unmute Both',
            subtitle: 'Unmute mic and room sound',
            onTap: () {
              Navigator.pop(context);
              if (callState.isMuted) {
                callController.toggleMute();
              }
              if (!callState.isSpeakerEnabled) {
                liveKitService.toggleSpeaker();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.white, size: 24),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null)
                    AppText(
                      subtitle,
                      style: TextStyles.caption2(context).copyWith(
                        color: AppColor.white.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColor.white.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

