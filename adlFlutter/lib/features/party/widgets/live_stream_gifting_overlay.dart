import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/voice_party/providers/lucky_gift_animation_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/lucky_gift_throw_animation.dart';

class LiveStreamGiftThrowOverlay extends ConsumerWidget {
  const LiveStreamGiftThrowOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(luckyGiftAnimationProvider);

    // Agar data nahi hai toh khali box return karo (Video dikhti rahegi)
    if (data == null) return const SizedBox.shrink();

    final screenSize = MediaQuery.of(context).size;
    final List<Offset> positions = [
      // Live stream ke liye center destination
      Offset(screenSize.width / 2, screenSize.height * 0.40),
    ];

    // 🔥 FIX: Positioned.fill ko hata kar SizedBox.expand lagaya
    // taaki ye Stack ke andar sahi se transparent layer bane
    return SizedBox.expand(
      child: IgnorePointer(
        child: LuckyGiftThrowAnimation(
          giftImageUrl: data.giftImageUrl,
          destinationPositions: positions,
          count: data.count,
          onComplete: () {
            ref.read(luckyGiftAnimationProvider.notifier).clear();
          },
        ),
      ),
    );
  }
}
