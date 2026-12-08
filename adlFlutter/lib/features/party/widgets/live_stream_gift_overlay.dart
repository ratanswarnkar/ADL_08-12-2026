import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../generated/assets.dart' show Assets;
import '../../voice_party/providers/room_socket_provider.dart';

class LiveStreamGiftOverlay extends ConsumerWidget {
  const LiveStreamGiftOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);

    final lastGift = roomSocketState.activeGifts;

    // if (lastGift == null) {
    //   return const SizedBox.shrink();
    // }

    return TopToBottomGiftAnimation(key: ValueKey(lastGift.hashCode));
  }
}

class TopToBottomGiftAnimation extends StatefulWidget {
  const TopToBottomGiftAnimation({super.key});

  @override
  State<TopToBottomGiftAnimation> createState() =>
      _TopToBottomGiftAnimationState();
}

class _TopToBottomGiftAnimationState extends State<TopToBottomGiftAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _offset = Tween<Offset>(
      begin: const Offset(0, -2.0),
      end: const Offset(0, 0.4),
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.bounceOut));

    _ctrl.forward();

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _ctrl.reverse();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        // Taaki animation ke upar touch karne par camera/buttons kaam karte rahein
        child: SlideTransition(
          position: _offset,
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.black.withValues(alpha: 0.4),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.amber.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    Assets.assets.icons.profile.giftBox.path,
                    height: 80,
                    width: 80,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "GIFT RECEIVED!",
                    style: TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
