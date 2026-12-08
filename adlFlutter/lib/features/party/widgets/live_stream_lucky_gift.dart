import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/voice_party/widgets/lucky_glow_overlay.dart';

class LiveStreamLuckyGlowOverlay extends ConsumerWidget {
  const LiveStreamLuckyGlowOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(luckyGlowProvider);

    if (data == null) return const SizedBox.shrink();

    return SizedBox.expand(
      child: IgnorePointer(
        child: LiveLuckyGlowAnimation(
          // Apni animation class ka naam check karein
          glowColor: data.glowColor,
          luckyBonus: data.luckyBonus,
          onComplete: () => ref.read(luckyGlowProvider.notifier).clear(),
        ),
      ),
    );
  }
}

// --- Animation Logic (Copy from original to avoid private class error) ---

class LiveLuckyGlowAnimation extends StatefulWidget {
  final Color glowColor;
  final String luckyBonus;
  final String? senderAvatarUrl;
  final String? senderName;
  final int count;
  final VoidCallback onComplete;

  const LiveLuckyGlowAnimation({
    super.key,
    required this.glowColor,
    required this.luckyBonus,
    this.senderAvatarUrl,
    this.senderName,
    this.count = 1,
    required this.onComplete,
  });

  @override
  State<LiveLuckyGlowAnimation> createState() => _LiveLuckyGlowAnimationState();
}

class _LiveLuckyGlowAnimationState extends State<LiveLuckyGlowAnimation>
    with TickerProviderStateMixin {
  late AnimationController _main;
  late AnimationController _pulse;
  late Animation<double> _move;
  late Animation<double> _expand;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _main = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _move = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0, 0.2, curve: Curves.easeOut),
      ),
    );
    _expand = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0.15, 0.3, curve: Curves.elasticOut),
      ),
    );
    _fade = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0.85, 1, curve: Curves.easeIn),
      ),
    );

    _main.forward();
    _main.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _main.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_main, _pulse]),
      builder: (_, __) {
        final size = MediaQuery.of(context).size;
        final startY = size.height - 100;
        final endY = size.height * 0.35;
        final y = startY + (endY - startY) * _move.value;
        final cx = size.width / 2;
        final r = size.width * 0.22 * _expand.value;
        final op = _fade.value.clamp(0.0, 1.0);

        return Stack(
          children: [
            Positioned(
              left: cx - r,
              top: y - r,
              child: Opacity(
                opacity: op,
                child: Container(
                  width: r * 2,
                  height: r * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.glowColor.withOpacity(0.6),
                        blurRadius: 20 * _pulse.value,
                        spreadRadius: 10 * _pulse.value,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: r * 0.4,
                        backgroundImage: (widget.senderAvatarUrl != null)
                            ? NetworkImage(widget.senderAvatarUrl!)
                            : null,
                      ),
                      Text(
                        '+${widget.luckyBonus}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
