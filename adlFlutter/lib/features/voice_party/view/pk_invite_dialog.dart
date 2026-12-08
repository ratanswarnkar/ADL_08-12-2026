import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../models/pk_state.dart';
import '../providers/room_socket_provider.dart';

/// Full-screen overlay when current user receives a 1v1 PK invite.
/// Shows both users (challenger + opponent), countdown from pk:wait_tick, and message.
/// Agree/Refuse only for invitee (userB); requester (userA) sees no buttons (already accepted).
/// On pk:timeout the dialog is removed by the provider.
class PkInviteDialog extends ConsumerWidget {
  const PkInviteDialog({super.key, this.pkState, this.onClose});

  final PkState? pkState;
  final VoidCallback? onClose;

  static const lightYellow = Color(0xfff5db95);
  static const _redBg = Color(0xff8B0000);
  static const _blueBg = Color(0xff00008B);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final state = pkState ?? roomSocketState.pkState;
    final currentUserId = roomSocketState.currentUserId;
    final isInvite = state.status == PkStatus.invited;
    final isLive = state.showPkBattle;
    final isEnded = state.status == PkStatus.ended;

    final isCurrentUserA =
        currentUserId != null && currentUserId == state.userAId;
    final isCurrentUserB =
        currentUserId != null && currentUserId == state.userBId;
    final isInitiator =
        currentUserId != null &&
        state.fromUserId != null &&
        currentUserId == state.fromUserId;

    // Show Agree/Refuse only to the other party (not the initiator). If host started PK for two others, both userA and userB see buttons.
    // Initiator (from == currentUser) who is in userA/userB: auto-accepted, no buttons. Other party: sees buttons.
    final showAgreeRefuse =
        isInvite && (isCurrentUserA || isCurrentUserB) && !isInitiator;

    String labelA() {
      if (isEnded) return isCurrentUserA ? 'You (Challenger)' : 'Challenger';
      if (!isInvite) return '';
      return isCurrentUserA ? 'You (Challenger)' : 'Challenger';
    }

    String labelB() {
      if (isEnded) return isCurrentUserB ? 'You' : 'Opponent';
      if (!isInvite) return '';
      return isCurrentUserB ? 'You' : 'Opponent';
    }

    final showScores = isLive || isEnded;
    // pk:end + pk:score already applied in provider; fallback from scores if winner omitted
    int? winnerId = state.winnerId;
    if (winnerId == null && state.scoreA != state.scoreB) {
      winnerId = state.scoreA > state.scoreB ? state.userAId : state.userBId;
    }
    final isDraw = state.scoreA == state.scoreB;
    final String labelResultA = isDraw
        ? 'Draw'
        : (winnerId == state.userAId
              ? 'WINNER'
              : (winnerId == state.userBId ? 'LOSER' : '—'));
    final String labelResultB = isDraw
        ? 'Draw'
        : (winnerId == state.userBId
              ? 'WINNER'
              : (winnerId == state.userAId ? 'LOSER' : '—'));
    String outcomeLine;
    if (isDraw) {
      outcomeLine = 'Result: Draw · ${state.scoreA} - ${state.scoreB}';
    } else if (currentUserId != null &&
        winnerId != null &&
        (currentUserId == state.userAId || currentUserId == state.userBId)) {
      outcomeLine = currentUserId == winnerId
          ? 'You won · ${state.scoreA} - ${state.scoreB}'
          : 'You lost · ${state.scoreA} - ${state.scoreB}';
    } else {
      final winName = winnerId == state.userAId
          ? (state.userAName ?? 'Challenger')
          : (state.userBName ?? 'Opponent');
      final loseName = winnerId == state.userAId
          ? (state.userBName ?? 'Opponent')
          : (state.userAName ?? 'Challenger');
      outcomeLine =
          'Winner: $winName   Loser: $loseName   (${state.scoreA} - ${state.scoreB})';
    }
    final Color resultColorA = isDraw
        ? lightYellow
        : (labelResultA == 'WINNER'
              ? const Color(0xff7CFF86)
              : const Color(0xffff8a80));
    final Color resultColorB = isDraw
        ? lightYellow
        : (labelResultB == 'WINNER'
              ? const Color(0xff7CFF86)
              : const Color(0xffff8a80));

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaY: 3, sigmaX: 3),
      child: Container(
        alignment: Alignment.center,
        color: Colors.black.withValues(alpha: .2),
        child: Container(
          alignment: Alignment.center,
          height: ScreenSize.height / 2,
          width: ScreenSize.width,
          margin: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(Assets.assets.images.voiceParty.pkImage.path),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topRight,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: ScreenSize.height / 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _userProfile(
                        context,
                        name: state.userAName ?? 'Challenger',
                        id: state.userAId,
                        avatarUrl: state.userAAvatar,
                        score: showScores ? state.scoreA : null,
                        label: labelA(),
                        backgroundColor: _redBg,
                        showWaitOverlay: false,
                      ),
                      if (showScores)
                        Image.asset(
                          Assets.assets.images.voiceParty.vsPk.path,
                          scale: 2,
                        ),
                      // : AppText(
                      //     '${state.scoreA} - ${state.scoreB}',
                      //     style: TextStyles.heading4(
                      //       context,
                      //     ).copyWith(color: lightYellow),
                      //   ),
                      _userProfile(
                        context,
                        name: state.userBName ?? 'Opponent',
                        id: state.userBId,
                        avatarUrl: state.userBAvatar,
                        score: showScores ? state.scoreB : null,
                        label: labelB(),
                        backgroundColor: _blueBg,
                        showWaitOverlay: isInvite && isCurrentUserA,
                      ),
                    ],
                  ),
                  if (isInvite && state.secondsLeft != null) ...[
                    AppSpacing.sizedBoxSm,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white60,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppText(
                        formatCountdown(state.secondsLeft!),
                        style: TextStyles.heading4(context).copyWith(
                          color: lightYellow,
                          fontFeatures: [const FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                  if (isEnded) ...[
                    AppSpacing.sizedBoxSm,
                    AppText(
                      'PK Over',
                      textAlign: TextAlign.center,
                      style: TextStyles.heading4(context).copyWith(
                        color: lightYellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    AppSpacing.sizedBoxXs,
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            labelResultA,
                            textAlign: TextAlign.center,
                            style: TextStyles.caption(context).copyWith(
                              color: resultColorA,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        SizedBox(width: AspectSize.scale(context, 40)),
                        Expanded(
                          child: AppText(
                            labelResultB,
                            textAlign: TextAlign.center,
                            style: TextStyles.caption(context).copyWith(
                              color: resultColorB,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.sizedBoxSm,
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: AppText(
                        outcomeLine,
                        textAlign: TextAlign.center,
                        style: TextStyles.body(context).copyWith(
                          color: lightYellow,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                    AppButton(
                      height: 40,
                      text: 'Close',
                      color: Colors.red,
                      isEnabled: true,
                      onPressed: () {
                        ref.read(roomSocketProvider.notifier).clearPkState();
                        if (onClose != null) onClose!();
                      },
                      width: ScreenSize.width / 3,
                    ),
                  ],
                  if (isInvite && !isEnded) ...[
                    AppSpacing.sizedBoxSm,
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: AppText(
                        isInitiator
                            ? 'Waiting for ${isCurrentUserA ? (state.userBName ?? 'Opponent') : (state.userAName ?? 'Challenger')} to accept…'
                            : '${state.userAName ?? 'Challenger'} Invite you to join PK, opponent is ${state.userBName ?? 'Opponent'}, PK time: ${state.durationMinutes ?? 5} minutes, do you agree?',
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        color: AppColor.white,

                        // style: TextStyles.caption(context).copyWith(
                        //   color: lightYellow,
                        fontWeight: FontWeight.bold,
                        // ),
                      ),
                    ),
                    if (isInitiator) ...[
                      AppSpacing.sizedBoxMd,
                      AppButton(
                        height: 40,
                        text: 'Cancel PK',
                        color: Colors.red,
                        isEnabled: true,
                        onPressed: () async {
                          final notifier = ref.read(
                            roomSocketProvider.notifier,
                          );
                          await notifier.cancelPk();
                          if (onClose != null) onClose!();
                        },
                        width: ScreenSize.width / 3,
                      ),
                    ],
                  ],
                  if (showAgreeRefuse) ...[
                    AppSpacing.sizedBoxLg,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AppButton(
                          height: 40,
                          text: 'Refuse',
                          isEnabled: true,
                          color: Colors.grey.withValues(alpha: .7),
                          onPressed: () async {
                            final notifier = ref.read(
                              roomSocketProvider.notifier,
                            );
                            final ok = await notifier.rejectPk();
                            if (!ok) notifier.clearPkInvite();
                            if (onClose != null) onClose!();
                          },
                          width: ScreenSize.width / 4,
                        ),
                        AppButton(
                          height: 40,
                          text: 'Agree',
                          isEnabled: true,
                          onPressed: () async {
                            await ref
                                .read(roomSocketProvider.notifier)
                                .acceptPk();
                            // Do not call onClose (clearPkState) – pk:start will set status to started
                            // and the battle overlay will show; calling onClose would clear that state.
                          },
                          width: ScreenSize.width / 4,
                        ),
                      ],
                    ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.center,
                    //   children: [
                    //     TextButton(
                    //       onPressed: () {
                    //         ref
                    //             .read(roomSocketProvider.notifier)
                    //             .clearPkInvite();
                    //         if (onClose != null) onClose!();
                    //       },
                    //       child: Text(
                    //         'Refuse',
                    //         style: TextStyles.body(
                    //           context,
                    //         ).copyWith(color: AppColor.white),
                    //       ),
                    //     ),
                    //     AppSpacing.sizedBoxMd,
                    //     FilledButton(
                    //       onPressed: () async {
                    //         await ref
                    //             .read(roomSocketProvider.notifier)
                    //             .acceptPk();
                    //         if (onClose != null) onClose!();
                    //       },
                    //       style: FilledButton.styleFrom(
                    //         backgroundColor: lightYellow,
                    //         foregroundColor: Colors.black87,
                    //       ),
                    //       child: const Text('Agree'),
                    //     ),
                    //   ],
                    // ),
                  ],
                ],
              ),
              Positioned(
                right: -20,
                child: IconButton(
                  onPressed: () {
                    if (isEnded) {
                      ref.read(roomSocketProvider.notifier).clearPkState();
                      if (onClose != null) onClose!();
                    } else if (onClose != null) {
                      onClose!(); // Minimize to icon; tap icon tos expand
                    } else {
                      ref.read(roomSocketProvider.notifier).clearPkInvite();
                      context.pop();
                    }
                  },
                  icon: const Icon(Icons.cancel_outlined, color: lightYellow),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _userProfile(
    BuildContext context, {
    required String name,
    int? id,
    String? avatarUrl,
    int? score,
    String label = '',
    Color backgroundColor = Colors.red,
    bool showWaitOverlay = false,
  }) {
    final avtarSize = AspectSize.scale(context, 30);
    return SizedBox(
      width: avtarSize * 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CachedCircleAvatar(
                imageUrl: avatarUrl ?? '',
                radius: avtarSize,
                backgroundColor: backgroundColor,
              ),
              if (showWaitOverlay)
                Container(
                  width: avtarSize * 2,
                  height: avtarSize * 2,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: AppText(
                    'WAIT',
                    style: TextStyles.caption2(
                      context,
                    ).copyWith(color: lightYellow, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          AppSpacing.sizedBoxXs,
          if (label.isNotEmpty)
            AppText(
              label,
              maxLines: 1,
              fontSize: AspectSize.scale(context, 9),
              color: lightYellow,
              overflow: TextOverflow.ellipsis,
            ),
          AppText(
            name,
            maxLines: 1,
            fontSize: AspectSize.scale(context, 10),
            color: Colors.white,
            overflow: TextOverflow.ellipsis,
          ),
          if (id != null)
            AppText(
              'ID: $id',
              maxLines: 1,
              fontSize: AspectSize.scale(context, 10),
              color: Colors.white70,
              overflow: TextOverflow.ellipsis,
            ),
          if (score != null)
            AppText(
              'Score: $score',
              maxLines: 1,
              fontSize: AspectSize.scale(context, 10),
              color: lightYellow,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

String formatCountdown(int secondsLeft) {
  final m = secondsLeft ~/ 60;
  final s = secondsLeft % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}
