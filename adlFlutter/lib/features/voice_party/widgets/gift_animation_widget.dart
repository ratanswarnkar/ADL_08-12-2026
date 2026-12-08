import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/settings/models/gift.dart';
import 'package:grandMastii/features/voice_party/models/gift_received.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

/// Combo tap overlay
class GiftComboTapOverlay extends StatelessWidget {
  final int count;
  final Gift? gift;
  final int receiverCount;
  final int costPerGift;

  const GiftComboTapOverlay({
    super.key,
    required this.count,
    this.gift,
    this.receiverCount = 1,
    this.costPerGift = 0,
  });

  @override
  Widget build(BuildContext context) {
    return _ComboTapOverlay(
      count: count,
      gift: gift,
      receiverCount: receiverCount,
      costPerGift: costPerGift,
    );
  }
}

/// Single gift - full screen animation
class GiftSingleAnimation extends StatelessWidget {
  final GiftReceived gift;

  const GiftSingleAnimation({super.key, required this.gift});

  @override
  Widget build(BuildContext context) {
    return _SingleGiftUnit(gift: gift);
  }
}

/// Multiple gifts sequence
class GiftSequenceAnimation extends StatefulWidget {
  final GiftReceived gift;
  final int count;

  const GiftSequenceAnimation({
    super.key,
    required this.gift,
    required this.count,
  });

  @override
  State<GiftSequenceAnimation> createState() => _GiftSequenceAnimationState();
}

class _GiftSequenceAnimationState extends State<GiftSequenceAnimation> {
  int _currentIndex = 0;
  Timer? _nextTimer;

  static const _gapBetweenGifts = Duration(milliseconds: 450);

  @override
  void initState() {
    super.initState();
    _showNext();
  }

  @override
  void dispose() {
    _nextTimer?.cancel();
    super.dispose();
  }

  void _showNext() {
    if (_currentIndex >= widget.count) return;
    setState(() => _currentIndex++);
    if (_currentIndex < widget.count) {
      _nextTimer = Timer(_gapBetweenGifts, () {
        if (mounted) _showNext();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex == 0) return const SizedBox.shrink();
    return GiftSingleAnimation(
      key: ValueKey('seq_${widget.gift.gift.id}_$_currentIndex'),
      gift: widget.gift,
    );
  }
}

/// Full screen single gift: scale in -> hold -> fade out.
/// Gift covers ~75% of screen. Dark overlay behind.
class _SingleGiftUnit extends StatefulWidget {
  final GiftReceived gift;

  const _SingleGiftUnit({required this.gift});

  @override
  State<_SingleGiftUnit> createState() => _SingleGiftUnitState();
}

class _SingleGiftUnitState extends State<_SingleGiftUnit>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _giftScale;
  late Animation<double> _giftOpacity;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _slide = Tween<double>(
      begin: -1.2,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _giftScale = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _giftOpacity = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final giftSize = math.min(screenSize.width, screenSize.height) * 0.75;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final xOffset = _slide.value * ScreenSize.width;

        return Align(
          alignment: const Alignment(0, 0.45),
          child: Opacity(
            opacity: _giftOpacity.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(xOffset, 0),
              child: Transform.scale(
                scale: _giftScale.value.clamp(0.8, 1.2),
                child: Container(
                  height: 50,
                  width: ScreenSize.width * 0.68,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                        Assets.assets.icons.levels.blueLevel.path,
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Opacity(
                    opacity: _giftOpacity.value.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: _giftScale.value.clamp(0.0, 2.0),
                      child: _GiftImage(gift: widget.gift, size: giftSize),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    //   AnimatedBuilder(
    //   animation: _controller,
    //   builder: (context, _) {
    //     return Stack(
    //       children: [
    //         Positioned.fill(
    //           child: ColoredBox(
    //             color: Colors.black.withValues(
    //               alpha: _bgOpacity.value.clamp(0.0, 1.0),
    //             ),
    //           ),
    //         ),
    //         Center(
    //           child: Opacity(
    //             opacity: _giftOpacity.value.clamp(0.0, 1.0),
    //             child: Transform.scale(
    //               scale: _giftScale.value.clamp(0.0, 2.0),
    //               child: _GiftImage(gift: widget.gift, size: giftSize),
    //             ),
    //           ),
    //         ),
    //       ],
    //     );
    //   },
    // );
  }
}

/// Gift image widget
class _GiftImage extends StatelessWidget {
  final GiftReceived gift;
  final double size;

  const _GiftImage({required this.gift, required this.size});

  @override
  Widget build(BuildContext context) {
    final anim = gift.gift.animation;
    final thumb = gift.gift.thumbnailImage;
    final url = (anim.isNotEmpty ? anim : thumb);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: url.isNotEmpty
                ? CachedImage(imageUrl: url, fit: BoxFit.contain)
                : Container(
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.card_giftcard,
                      size: 80,
                      color: Colors.grey,
                    ),
                  ),
          ),
          if (gift.isLucky)
            Positioned(
              top: -8,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withValues(alpha: 0.6),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Lucky Gift!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Combo tap overlay - blue_level.png background, gift image × count + real-time calc, center
class _ComboTapOverlay extends StatefulWidget {
  final int count;
  final Gift? gift;
  final int receiverCount;
  final int costPerGift;

  const _ComboTapOverlay({
    required this.count,
    this.gift,
    this.receiverCount = 1,
    this.costPerGift = 0,
  });

  @override
  State<_ComboTapOverlay> createState() => _ComboTapOverlayState();
}

class _ComboTapOverlayState extends State<_ComboTapOverlay>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _countPulseController;
  int _displayedCount = 0;
  int _targetCount = 0;
  Timer? _countTickTimer;

  static const _goldColor = Color(0xFFFFD700);
  static const _goldDark = Color(0xFFB8860B);

  @override
  void initState() {
    super.initState();
    _displayedCount = widget.count;
    _targetCount = widget.count;
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _countPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _countPulseController.value = 1.0;
    _slideController.forward();
  }

  @override
  void didUpdateWidget(_ComboTapOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count) {
      _targetCount = widget.count;
      if (widget.count > _displayedCount) {
        _startCountTickUp();
      } else {
        _countTickTimer?.cancel();
        setState(() => _displayedCount = widget.count);
      }
    }
  }

  void _startCountTickUp() {
    _countTickTimer?.cancel();
    if (_displayedCount >= _targetCount) return;

    final remaining = _targetCount - _displayedCount;
    const maxDurationMs = 1400;
    const minStepMs = 45;
    const maxStepMs = 95;
    final stepMs = (maxDurationMs / remaining)
        .clamp(minStepMs.toDouble(), maxStepMs.toDouble())
        .round();

    void tick() {
      if (!mounted) return;
      if (_displayedCount >= _targetCount) return;

      setState(() => _displayedCount++);
      _countPulseController
        ..reset()
        ..forward();

      if (_displayedCount < _targetCount) {
        _countTickTimer = Timer(Duration(milliseconds: stepMs), tick);
      }
    }

    tick();
  }

  @override
  void dispose() {
    _countTickTimer?.cancel();
    _slideController.dispose();
    _countPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countStr = '$_displayedCount';
    final screenW = MediaQuery.of(context).size.width;

    final slide = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    final opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    final scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
    );
    final countOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.25, end: 1.0),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        weight: 45,
      ),
    ]).animate(
      CurvedAnimation(parent: _countPulseController, curve: Curves.easeOut),
    );
    final countScale = Tween<double>(begin: 1.35, end: 1.0).animate(
      CurvedAnimation(parent: _countPulseController, curve: Curves.easeOutBack),
    );

    final giftImageUrl = widget.gift != null
        ? (widget.gift!.animation.isNotEmpty
              ? widget.gift!.animation
              : widget.gift!.thumbnailImage)
        : '';

    return AnimatedBuilder(
      animation: Listenable.merge([_slideController, _countPulseController]),
      builder: (context, _) {
        // Move banner fully from left (off-screen) to right (off-screen)
        final xOffset = slide.value * (screenW * 1.2);
        return Align(
          alignment: const Alignment(0, 0.45),
          child: Opacity(
            opacity: opacity.value,
            child: Transform.translate(
              offset: Offset(xOffset, 0),
              child: Transform.scale(
                scale: scale.value,
                child: Container(
                  height: 50,
                  width: ScreenSize.width * 0.68,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                        Assets.assets.icons.levels.blueLevel.path,
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (giftImageUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(right: 12, top: 0),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: CachedImage(
                              imageUrl: giftImageUrl,
                              fit: BoxFit.contain,
                              placeholder: const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Opacity(
                            opacity: countOpacity.value,
                            child: Transform.scale(
                              scale: countScale.value,
                              child: Text(
                                '× $countStr',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: _goldDark,
                                  shadows: [
                                    Shadow(
                                      color: _goldDark.withValues(alpha: 0.8),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                    Shadow(
                                      color: _goldDark.withValues(alpha: 0.5),
                                      blurRadius: 8,
                                      offset: const Offset(0, 0),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (widget.receiverCount > 1)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                '${widget.receiverCount} users',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _goldColor,
                                  shadows: [
                                    Shadow(
                                      color: _goldDark.withValues(alpha: 0.7),
                                      blurRadius: 3,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
