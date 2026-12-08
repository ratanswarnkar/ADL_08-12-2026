import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../models/gift_received.dart';
import '../models/pk_state.dart';
import '../providers/room_socket_provider.dart';
import '../view/pk_invite_dialog.dart';
import 'gift_sheet.dart';

/// Inline PK battle view (not a dialog): two avatars, VS, timer, score bar.
/// Shown in the main screen when [pkState].showPkBattle is true.
class PkBattleSection extends ConsumerWidget {
  const PkBattleSection({super.key, required this.pkState, this.onMinimize});

  final PkState pkState;
  final VoidCallback? onMinimize;

  static const lightYellow = Color(0xfff5db95);
  static const _red = Color(0xffc62828);
  static const _blue = Color(0xff0520a6);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scoreA = pkState.scoreA;
    final scoreB = pkState.scoreB;
    final roomSocketState = ref.watch(roomSocketProvider);
    final isHostOrAdmin = roomSocketState.roomState.isCurrentUserHostOrAdmin();

    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: AlignmentGeometry.bottomCenter,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              bgCont(
                icon: Icons.navigate_next,
                color: [Color(0xff7a0801), _red],
                context,
                gradientColors: [
                  _red.withValues(alpha: .01),
                  _red.withValues(alpha: .3),
                  _red.withValues(alpha: .6),
                  _red.withValues(alpha: .8),
                ],
                name: pkState.userAName ?? 'User A',
                avtar: pkState.userAAvatar,
                score: scoreA,
                recentGiftSenders: pkState.recentGiftSendersA,
              ),
              bgCont(
                isLeft: false,
                icon: Icons.navigate_before,
                color: [_blue, Color(0xff011266)],
                context,
                gradientColors: [
                  _blue.withValues(alpha: .01),
                  _blue.withValues(alpha: .3),
                  _blue.withValues(alpha: .6),
                  _blue.withValues(alpha: .8),
                ],
                name: pkState.userBName ?? 'User B',
                avtar: pkState.userBAvatar,
                score: scoreB,
                recentGiftSenders: pkState.recentGiftSendersB,
              ),
            ],
          ),

          Positioned(
            bottom: ScreenSize.height / 35,
            child: Column(
              children: [
                Container(
                  width: ScreenSize.width,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      _buildGiftButton(context, receiverId: pkState.userAId),
                      Spacer(),
                      _buildGiftButton(context, receiverId: pkState.userBId),
                    ],
                  ),
                ),
                timeViewWidget(context),
              ],
            ),
          ),
          Positioned(
            top: -10,
            child: Image.asset(
              Assets.assets.images.voiceParty.vsPk.path,
              scale: 2.5,
            ),
          ),
          if (isHostOrAdmin)
            Positioned(
              // top: 10,
              // right: 10,
              child: AppButton(
                height: 24,
                text: 'Cancel',
                color: Colors.red,
                isEnabled: true,
                onPressed: () async {
                  await ref.read(roomSocketProvider.notifier).cancelPk();
                },
                width: 80,
              ),
            ),
        ],
      ),
    );
  }

  Widget timeViewWidget(BuildContext context) {
    return pkState.secondsLeft != null
        ? Container(
            width: ScreenSize.width / 4,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: lightYellow),
                left: BorderSide(color: lightYellow),
                right: BorderSide(color: lightYellow),
              ),
              gradient: LinearGradient(colors: [Colors.red, Colors.blueAccent]),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            alignment: Alignment.center,
            child: AppText(
              formatCountdown(pkState.secondsLeft!),
              style: TextStyles.body(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFeatures: [const FontFeature.tabularFigures()],
              ),
            ),
          )
        : const SizedBox.shrink();
  }

  Widget _buildAvatar(
    BuildContext context, {
    required String name,
    String? avatarUrl,
    required int score,
    required Color color,
  }) {
    final size = AspectSize.scale(context, 30);
    return SizedBox(
      width: size * 2.2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CachedCircleAvatar(
            imageUrl: avatarUrl ?? '',
            radius: size,
            backgroundColor: color,
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyles.body1(
              context,
            ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget bgCont(
    BuildContext context, {
    required List<Color> gradientColors,
    required String name,
    avtar,
    score,
    required List<Color> color,
    required IconData icon,
    isLeft = true,
    List<GiftSenderData> recentGiftSenders = const [],
  }) {
    return Expanded(
      child: Container(
        height: ScreenSize.height / 5,
        decoration: BoxDecoration(
          // color: Colors.pink,
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildAvatar(
              context,
              name: name,
              avatarUrl: avtar,
              score: score,
              color: gradientColors.last,
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              '$score',
              style: TextStyles.viewAllBtn(
                context,
              ).copyWith(color: lightYellow, fontWeight: FontWeight.bold),
            ),
            Spacer(),
            Container(
              height: ScreenSize.height / 35,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: color,
                  begin: AlignmentGeometry.centerLeft,
                  end: AlignmentGeometry.centerRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: isLeft
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.end,
                children: recentGiftSenders.isNotEmpty
                    ? recentGiftSenders.take(3).map((sender) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: CachedCircleAvatar(
                            imageUrl: sender.avatarUrl ?? '',
                            radius: AspectSize.scale(context, 8),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        );
                      }).toList()
                    : List.generate(3, (i) {
                        return Icon(
                          icon,
                          color: Colors.white.withValues(alpha: .4),
                        );
                      }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGiftButton(BuildContext context, {int? receiverId}) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          constraints: BoxConstraints(maxHeight: ScreenSize.height / 1.8),
          builder: (_) {
            return GiftSheet(receiverId: receiverId);
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.grey.shade300,
              Colors.grey.shade900,
              // Colors.amber.withValues(alpha: 0.9),
              // Colors.orange.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _red.withValues(alpha: 0.4),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: _blue.withValues(alpha: 0.4),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          CupertinoIcons.gift,
          size: AspectSize.scale(context, 20),
          color: Colors.white,
        ),
      ),
    );
  }
}
