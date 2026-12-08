import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

/// Full-screen gift throw animation.
/// Visual throw plays once (per destination); [count] is kept for callers /
/// banners but does not spawn N chips anymore.
/// Cleans up finished chips to keep performance smooth.
class LuckyGiftThrowAnimation extends StatefulWidget {
  const LuckyGiftThrowAnimation({
    super.key,
    required this.giftImageUrl,
    required this.destinationPositions,
    required this.count,
    this.onComplete,
  });

  final String giftImageUrl;
  final List<Offset> destinationPositions;
  /// Send / combo count (shown on banners). Throw visual uses 1 animation.
  final int count;
  final VoidCallback? onComplete;

  @override
  State<LuckyGiftThrowAnimation> createState() =>
      _LuckyGiftThrowAnimationState();
}

class _LuckyGiftThrowAnimationState extends State<LuckyGiftThrowAnimation>
    with TickerProviderStateMixin {
  final List<_Chip> _chips = [];
  bool _completed = false;
  double _bgOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runAnimation();
    });
  }

  Future<void> _runAnimation() async {
    if (!mounted) return;
    final screen = MediaQuery.of(context).size;
    final dests = widget.destinationPositions;
    if (dests.isEmpty) {
      _finish();
      return;
    }

    setState(() => _bgOpacity = 0.25);

    final random = math.Random();
    final centerX = screen.width / 2;
    final centerY = screen.height * 0.6;

    // Always one throw animation (combo/send count still shown on banner).
    const chipSizeFactor = 0.28;
    const flyMs = 750;
    final chipSize = math.min(screen.width, screen.height) * chipSizeFactor;

    // One chip per seat destination (not per send count).
    for (int i = 0; i < dests.length; i++) {
      if (!mounted || _completed) break;
      _cleanupDone();

      final dest = dests[i];
      final offsetX = (random.nextDouble() - 0.5) * screen.width * 0.15;
      final offsetY = (random.nextDouble() - 0.5) * screen.height * 0.08;

      _fireChip(
        start: Offset(centerX + offsetX, centerY + offsetY),
        end: dest,
        size: chipSize,
        flyMs: flyMs,
        holdMs: 0,
        fadeMs: 180,
      );
    }

    // Wait for chips to finish flying
    await Future.delayed(const Duration(milliseconds: flyMs + 300));
    _cleanupDone();
    _finish();

    // --- Existing: N chips equal to send/combo count (kept for easy restore) ---
    // final count = widget.count.clamp(1, 1 << 30);
    // final double chipSize;
    // final int fireIntervalMs;
    // final int flyMs;
    //
    // if (count <= 10) {
    //   chipSize = math.min(screen.width, screen.height) * 0.28;
    //   fireIntervalMs = 130;
    //   flyMs = 750;
    // } else if (count <= 100) {
    //   chipSize = math.min(screen.width, screen.height) * 0.20;
    //   fireIntervalMs = 85;
    //   flyMs = 650;
    // } else {
    //   chipSize = math.min(screen.width, screen.height) * 0.18;
    //   fireIntervalMs = 60;
    //   flyMs = 600;
    // }
    //
    // final fireInterval = Duration(milliseconds: fireIntervalMs);
    //
    // for (int i = 0; i < count; i++) {
    //   if (!mounted || _completed) break;
    //
    //   // Cleanup finished chips before adding new
    //   _cleanupDone();
    //
    //   final destIdx = i % dests.length;
    //   final dest = dests[destIdx];
    //   final offsetX = (random.nextDouble() - 0.5) * screen.width * 0.15;
    //   final offsetY = (random.nextDouble() - 0.5) * screen.height * 0.08;
    //
    //   _fireChip(
    //     start: Offset(centerX + offsetX, centerY + offsetY),
    //     end: dest,
    //     size: chipSize,
    //     flyMs: flyMs,
    //     holdMs: 0,
    //     fadeMs: 180,
    //   );
    //   if (i < count - 1) {
    //     await Future.delayed(fireInterval);
    //   }
    // }
    //
    // // Wait for last chips to finish flying
    // await Future.delayed(Duration(milliseconds: flyMs + 300));
    // _cleanupDone();
    // _finish();
  }

  void _fireChip({
    required Offset start,
    required Offset end,
    required double size,
    required int flyMs,
    required int holdMs,
    required int fadeMs,
  }) {
    if (!mounted) return;
    final chip = _Chip(
      vsync: this,
      start: start,
      end: end,
      size: size,
      flyMs: flyMs,
      holdMs: holdMs,
      fadeMs: fadeMs,
    );
    setState(() => _chips.add(chip));
    chip.run();
  }

  void _cleanupDone() {
    if (!mounted) return;
    final done = _chips.where((c) => c.isDone).toList();
    if (done.isEmpty) return;
    for (final c in done) {
      c.dispose();
    }
    setState(() => _chips.removeWhere((c) => done.contains(c)));
  }

  void _finish() {
    if (_completed) return;
    _completed = true;
    _cleanupDone();
    if (mounted) setState(() => _bgOpacity = 0.0);
    Future.delayed(const Duration(milliseconds: 300), () {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    for (final c in _chips) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: _bgOpacity,
            duration: const Duration(milliseconds: 300),
            child: const ColoredBox(color: Colors.black),
          ),
        ),
        for (final chip in _chips)
          if (!chip.isDone)
            _ChipWidget(chip: chip, imageUrl: widget.giftImageUrl),
      ],
    );
  }
}

class _Chip {
  _Chip({
    required TickerProvider vsync,
    required this.start,
    required this.end,
    required this.size,
    required int flyMs,
    required int holdMs,
    required int fadeMs,
  }) {
    final totalMs = flyMs + holdMs + fadeMs;
    _ctrl = AnimationController(
      vsync: vsync,
      duration: Duration(milliseconds: totalMs),
    );

    final fw = flyMs.toDouble();
    final hw = holdMs.toDouble();
    final faw = fadeMs.toDouble();

    _pos = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: start, end: end)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: fw,
      ),
      if (hw + faw > 0)
        TweenSequenceItem(tween: ConstantTween(end), weight: hw + faw),
    ]).animate(_ctrl);

    // Same scale/fade style for single and multi throws.
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.4, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: fw,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.5), weight: faw),
    ]).animate(_ctrl);

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: fw * 0.15),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: fw * 0.85),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: faw),
    ]).animate(_ctrl);
  }

  final Offset start;
  final Offset end;
  final double size;

  late final AnimationController _ctrl;
  late final Animation<Offset> _pos;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  Animation<Offset> get pos => _pos;
  Animation<double> get scale => _scale;
  Animation<double> get opacity => _opacity;
  Listenable get listenable => _ctrl;
  bool get isDone => _ctrl.isCompleted || _ctrl.isDismissed;

  void run() => _ctrl.forward();
  void dispose() => _ctrl.dispose();
}

class _ChipWidget extends StatelessWidget {
  const _ChipWidget({required this.chip, required this.imageUrl});

  final _Chip chip;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: chip.listenable,
      builder: (context, child) {
        final p = chip.pos.value;
        final h = chip.size / 2;
        return Positioned(
          left: p.dx - h,
          top: p.dy - h,
          child: Opacity(
            opacity: chip.opacity.value.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: chip.scale.value.clamp(0.0, 2.0),
              child: child!,
            ),
          ),
        );
      },
      child: SizedBox(
        width: chip.size,
        height: chip.size,
        child: imageUrl.isNotEmpty
            ? CachedImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: const SizedBox.shrink(),
              )
            : const Icon(Icons.card_giftcard, size: 40, color: Colors.amber),
      ),
    );
  }
}
