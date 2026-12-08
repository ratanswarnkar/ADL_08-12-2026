import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../../voice_party/widgets/gift_animation_widget.dart';

class LiveStreamFullAnimationOverlay extends ConsumerWidget {
  const LiveStreamFullAnimationOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final activeGifts = roomSocketState.activeGifts;

    if (activeGifts.isEmpty) return const SizedBox.shrink();

    final latest = activeGifts.last;

    return SizedBox.expand(
      child: IgnorePointer(
        child: GiftComboTapOverlay(
          key: ValueKey(latest.timestamp),
          count: 1,
          gift: latest.gift,
          receiverCount: 1,
          costPerGift: latest.gift.coinValue,
        ),
      ),
    );
  }
}
