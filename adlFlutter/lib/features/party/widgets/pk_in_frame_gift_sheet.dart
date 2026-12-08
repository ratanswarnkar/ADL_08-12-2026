import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

import '../../room_gifts/models/room_gift.dart';
import '../../room_gifts/models/room_gift_state.dart';
import '../../room_gifts/providers/room_gift_provider.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../settings/providers/wallet_provider.dart';
import '../../settings/providers/wallet_state.dart';
import '../../voice_party/providers/lucky_gift_animation_provider.dart';
import '../providers/live_pk_provider.dart';

/// PK-only gifting: [pk:gift_live] — not live room gift / not chat. Used from red/blue frame buttons.
class PkInFrameGiftSheet extends ConsumerStatefulWidget {
  const PkInFrameGiftSheet({
    super.key,
    required this.liveId,
    required this.team,
    this.subtitle,
  });

  final int liveId;
  final String team;
  final String? subtitle;

  @override
  ConsumerState<PkInFrameGiftSheet> createState() => _PkInFrameGiftSheetState();
}

class _PkInFrameGiftSheetState extends ConsumerState<PkInFrameGiftSheet> {
  RoomGift? _selected;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(roomGiftControllerProvider.notifier).loadRoomGiftData();
    });
  }

  Future<void> _send() async {
    if (_selected == null || _sending) return;
    if (!ref.read(livePkProvider).canSendPkGifts) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Wait for the PK invite/accept to finish, then try again.',
            ),
          ),
        );
      }
      return;
    }
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to send a gift.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Same as [LiveGiftSheet._sendGift]: load wallet, then balance vs cost.
    var walletState = ref.read(walletControllerProvider);
    if (walletState.status == WalletStatus.initial ||
        walletState.wallet == null) {
      await ref.read(walletControllerProvider.notifier).refreshFromLocal(user.id);
      walletState = ref.read(walletControllerProvider);
    }
    if (walletState.status == WalletStatus.error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              walletState.errorMessage ?? 'Could not load wallet. Try again.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final wallet = ref.read(walletProvider);
    final int currentGold = wallet?.gold ?? 0;
    final int totalCost = _selected!.coinValue;
    if (currentGold < totalCost) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Insufficient balance! You need $totalCost coins.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _sending = true);
    try {
      final okDeduct = await ref
          .read(walletControllerProvider.notifier)
          .deductGold(user.id, totalCost);
      if (!okDeduct) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Coins deduct nahi hue. Try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      if (!mounted) return;
      final okPk = await ref
          .read(livePkProvider.notifier)
          .sendPkGiftToTeam(
            team: widget.team,
            giftValue: _selected!.coinValue,
            giftCatalogId: _selected!.id,
          );
      if (mounted) {
        if (okPk) {
          final g = _selected!;
          final url = g.animation.isNotEmpty ? g.animation : g.thumbnailImage;
          if (url.isNotEmpty) {
            final vfx = ref.read(luckyGiftAnimationProvider.notifier);
            vfx.clearAll();
            Future.delayed(const Duration(milliseconds: 100), () {
              vfx.setAnimation(
                LuckyGiftAnimationData(
                  giftImageUrl: url,
                  receiverIds: const [],
                  count: 1,
                  toRoomCenter: true,
                ),
              );
            });
          }
          Navigator.of(context).pop();
        } else {
          await ref
              .read(walletControllerProvider.notifier)
              .addGold(user.id, totalCost);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PK gift could not be sent. Gold was returned.'),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(roomGiftControllerProvider);
    final pk = ref.watch(livePkProvider);
    final user = ref.watch(localUserProvider).value;
    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(walletControllerProvider.notifier).refreshFromLocal(user.id);
      });
    }
    final int displayGold = ref.watch(walletProvider)?.gold ?? 0;
    // Enable Send when a gift is tapped — use canSendPkGifts, not isRunning, so wait+battle work.
    final canSendPk = pk.canSendPkGifts && _selected != null && !_sending;
    final String sendLabel = _selected == null
        ? 'Choose a gift'
        : 'Send PK gift';
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.48,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.sports_martial_arts, color: AppColor.primary),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  'PK — Team ${widget.team}',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Image.asset(
                Assets.assets.icons.profile.goldCoin.path,
                height: 18,
              ),
              const SizedBox(width: 4),
              AppText(
                '$displayGold',
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: _sending ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white70),
              ),
            ],
          ),
          if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            AppText(widget.subtitle!, color: Colors.white60, fontSize: 12),
          ],
          if (st.status == RoomGiftStatus.loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Expanded(
              child: AbsorbPointer(
                absorbing: _sending,
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: st.gifts.length,
                  itemBuilder: (context, i) {
                    final g = st.gifts[i];
                    final sel = _selected?.id == g.id;
                    return GestureDetector(
                      onTap: () => setState(() => _selected = g),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: sel ? AppColor.primary : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: sel
                              ? AppColor.primary.withValues(alpha: 0.1)
                              : Colors.white10,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CachedImage(imageUrl: g.thumbnailImage, height: 40),
                            const SizedBox(height: 2),
                            AppText(
                              g.name,
                              fontSize: 9,
                              color: Colors.white,
                              maxLines: 1,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  Assets.assets.icons.profile.goldCoin.path,
                                  height: 10,
                                ),
                                AppText(
                                  '${g.coinValue}',
                                  fontSize: 9,
                                  color: Colors.amber,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              4,
              12,
              MediaQuery.paddingOf(context).bottom + 10,
            ),
            child: _sending
                ? const SizedBox(
                    height: 44,
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : AppButton(
                    width: double.infinity,
                    height: 44,
                    text: sendLabel,
                    color: AppColor.primary,
                    isEnabled: canSendPk,
                    onPressed: canSendPk ? _send : null,
                  ),
          ),
        ],
      ),
    );
  }
}
