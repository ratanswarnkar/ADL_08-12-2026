import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 3D Flip Playing Card Widget for Teen Patti Lucky 3
/// Smoothly animates card opening (face-up reveal) and closing (face-down hide)
/// with realistic 3D perspective rotation around the Y-axis and dynamic lift.
class PlayingCardWidget extends StatefulWidget {
  final String? cardCode; // e.g. "SA", "HK", "D10", "C7"
  final bool isFaceDown;
  final double width;
  final double height;
  final Duration duration;
  final Duration flipDelay;
  final VoidCallback? onTap;

  const PlayingCardWidget({
    super.key,
    this.cardCode,
    this.isFaceDown = false,
    this.width = 38,
    this.height = 54,
    this.duration = const Duration(milliseconds: 450),
    this.flipDelay = Duration.zero,
    this.onTap,
  });

  @override
  State<PlayingCardWidget> createState() => _PlayingCardWidgetState();
}

class _PlayingCardWidgetState extends State<PlayingCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  Timer? _delayTimer;
  String? _lastKnownCardCode;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _lastKnownCardCode = widget.cardCode;

    // Determine initial state: 1.0 (face up) or 0.0 (face down)
    final shouldBeFaceUp = !widget.isFaceDown &&
        widget.cardCode != null &&
        widget.cardCode!.trim().isNotEmpty;
    _controller.value = shouldBeFaceUp ? 1.0 : 0.0;
  }

  @override
  void didUpdateWidget(covariant PlayingCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.cardCode != null && widget.cardCode!.trim().isNotEmpty) {
      _lastKnownCardCode = widget.cardCode;
    }

    final wasFaceUp = !oldWidget.isFaceDown &&
        (oldWidget.cardCode != null && oldWidget.cardCode!.trim().isNotEmpty);
    final isFaceUp = !widget.isFaceDown &&
        ((widget.cardCode != null && widget.cardCode!.trim().isNotEmpty) ||
            (_lastKnownCardCode != null && !widget.isFaceDown));

    if (wasFaceUp != isFaceUp) {
      _delayTimer?.cancel();
      if (widget.flipDelay > Duration.zero) {
        _delayTimer = Timer(widget.flipDelay, () {
          if (mounted) {
            _animateTo(isFaceUp);
          }
        });
      } else {
        _animateTo(isFaceUp);
      }
    } else if (isFaceUp &&
        oldWidget.cardCode != widget.cardCode &&
        widget.cardCode != null &&
        widget.cardCode!.trim().isNotEmpty) {
      // If card content changed while face-up, do a quick flip-to-close and flip-to-reopen
      _delayTimer?.cancel();
      _flipReopen();
    }
  }

  void _animateTo(bool toFaceUp) {
    if (!mounted) return;
    if (toFaceUp) {
      if (_controller.value < 1.0 &&
          _controller.status != AnimationStatus.forward) {
        _controller.forward();
      }
    } else {
      if (_controller.value > 0.0 &&
          _controller.status != AnimationStatus.reverse) {
        _controller.reverse();
      }
    }
  }

  Future<void> _flipReopen() async {
    try {
      await _controller.reverse();
      if (mounted && !widget.isFaceDown) {
        setState(() {
          _lastKnownCardCode = widget.cardCode;
        });
        _controller.forward();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final val = _animation.value;
          final isFront = val >= 0.5;
          final angle = val * math.pi;
          // Un-mirror front face when angle passes pi/2
          final currentAngle = isFront ? (angle - math.pi) : angle;
          // Dynamic 3D lift scale (card lifts up into the air during the flip)
          final lift = 1.0 + 0.10 * math.sin(val * math.pi);

          final cardFace = isFront
              ? _buildFaceUpCard(_lastKnownCardCode ?? widget.cardCode)
              : _buildFaceDownCard();

          return Transform.scale(
            scale: lift,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0018) // 3D Perspective
                ..rotateY(currentAngle),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  cardFace,
                  // Specular sheen light glint during the mid-flip rotation
                  if (val > 0.1 && val < 0.9)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(
                                  alpha: 0.25 * math.sin(val * math.pi),
                                ),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                              stops: const [0.2, 0.5, 0.8],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFaceDownCard() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color(0xFF90A4AE).withValues(alpha: 0.4),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.5),
        child: Image.asset(
          'assets/game/three_color/card_bg.png',
          fit: BoxFit.cover,
          width: widget.width,
          height: widget.height,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/home_section/card_back_ornate.jpg',
            fit: BoxFit.cover,
            width: widget.width,
            height: widget.height,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFF1E293B),
              child: const Center(
                child: Icon(
                  Icons.shield_rounded,
                  color: Color(0xFFFFD700),
                  size: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaceUpCard([String? code]) {
    final raw = (code ?? widget.cardCode ?? '').trim();
    if (raw.isEmpty) return _buildFaceDownCard();

    String rank = '';
    String suitChar = '';

    final lastChar = raw[raw.length - 1].toLowerCase();
    final firstChar = raw[0].toLowerCase();

    // Check if last char is suit: 'c', 'd', 'h', 's' (e.g. Ac, 2h, Ts, Kd)
    if (['c', 'd', 'h', 's'].contains(lastChar) && raw.length >= 2) {
      suitChar = lastChar;
      rank = raw.substring(0, raw.length - 1).toUpperCase();
      if (rank == 'T') rank = '10';
    } else if (['c', 'd', 'h', 's'].contains(firstChar) && raw.length >= 2) {
      suitChar = firstChar;
      rank = raw.substring(1).toUpperCase();
      if (rank == 'T') rank = '10';
    } else {
      rank = raw.toUpperCase();
      suitChar = 's';
    }

    String suitIcon;
    Color suitColor;

    switch (suitChar) {
      case 'h':
        suitIcon = '♥';
        suitColor = const Color(0xFFE53935);
        break;
      case 'd':
        suitIcon = '♦';
        suitColor = const Color(0xFFE53935);
        break;
      case 'c':
        suitIcon = '♣';
        suitColor = const Color(0xFF212121);
        break;
      case 's':
      default:
        suitIcon = '♠';
        suitColor = const Color(0xFF212121);
        break;
    }

    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade400, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rank,
                style: TextStyle(
                  color: suitColor,
                  fontWeight: FontWeight.w900,
                  fontSize: widget.width * 0.32,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 1),
              Text(
                suitIcon,
                style: TextStyle(
                  color: suitColor,
                  fontSize: widget.width * 0.28,
                  height: 1.0,
                ),
              ),
            ],
          ),
          Center(
            child: Text(
              suitIcon,
              style: TextStyle(
                color: suitColor,
                fontSize: widget.width * 0.42,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 1),
        ],
      ),
    );
  }
}
