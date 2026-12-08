import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/voice_party/providers/gift_effect_preference_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/speed_mode_preference_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/gift_animation_widget.dart';

class FullScreenGiftAnimation extends ConsumerWidget {
  const FullScreenGiftAnimation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    try {
      final giftEffectEnabled = ref.watch(giftEffectPreferenceProvider);
      final speedModeEnabled = ref.watch(speedModePreferenceProvider);

      if (!giftEffectEnabled || speedModeEnabled) {
        return const SizedBox.shrink();
      }

      final roomSocketState = ref.watch(roomSocketProvider);
      final comboTapCount = roomSocketState.comboTapCount;
      final activeGifts = roomSocketState.activeGifts;

      /// ✅ 1. SELF COMBO (sender side)
      if (comboTapCount != null && comboTapCount > 0) {
        final receiverIds = roomSocketState.lastComboReceiverIds ?? [];
        final costPerGift = roomSocketState.comboTapGift?.coinValue ?? 0;

        return Positioned.fill(
          child: IgnorePointer(
            child: GiftComboTapOverlay(
              key: const ValueKey('combo-tap'),
              count: comboTapCount,
              gift: roomSocketState.comboTapGift,
              receiverCount: receiverIds.length,
              costPerGift: costPerGift,
            ),
          ),
        );
      }

      /// ✅ 2. OTHER USERS GIFTS
      if (activeGifts.isNotEmpty) {
        final now = DateTime.now();
        final latest = activeGifts.last;

        /// 🔥 SAME GIFT WINDOW (5 sec)
        final sameCount = activeGifts
            .where(
              (x) =>
                  x.senderId == latest.senderId &&
                  x.gift.id == latest.gift.id &&
                  now.difference(x.timestamp).inSeconds < 5,
            )
            .length;

        final gift = latest.gift;
        final count = sameCount >= 2 ? sameCount : 1;

        // Key should change when a new gift actually arrives (timestamp),
        // while staying stable across rebuilds for the same gift instance.
        final currentKey =
            '${latest.senderId}-${gift.id}-${latest.timestamp.millisecondsSinceEpoch}';

        return Positioned.fill(
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: GiftComboTapOverlay(
                key: ValueKey(currentKey),
                count: count,
                gift: gift,
                receiverCount: 1,
                costPerGift: gift.coinValue,
              ),
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
}
