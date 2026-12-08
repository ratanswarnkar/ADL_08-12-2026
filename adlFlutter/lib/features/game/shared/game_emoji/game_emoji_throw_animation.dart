import 'package:flutter/material.dart';

import 'game_emoji_urls.dart';
import 'game_emoji_visual.dart';

/// Fly to receiver, hold ~3.5s on their profile, then fade out.
class GameEmojiThrowAnimation extends StatefulWidget {
  const GameEmojiThrowAnimation({
    super.key,
    required this.emojiUrl,
    required this.start,
    required this.end,
    this.onComplete,
    this.holdAtReceiver = const Duration(milliseconds: 3500),
  });

  final String emojiUrl;
  final Offset start;
  final Offset end;
  final VoidCallback? onComplete;
  final Duration holdAtReceiver;

  static const Duration flyDuration = Duration(milliseconds: 900);
  static const Duration fadeOutDuration = Duration(milliseconds: 450);

  @override
  State<GameEmojiThrowAnimation> createState() => _GameEmojiThrowAnimationState();
}

class _GameEmojiThrowAnimationState extends State<GameEmojiThrowAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _position;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  late final int _totalMs;
  late final double _flyMs;
  late final double _holdMs;
  late final double _fadeMs;

  @override
  void initState() {
    super.initState();
    _flyMs = GameEmojiThrowAnimation.flyDuration.inMilliseconds.toDouble();
    _holdMs = widget.holdAtReceiver.inMilliseconds.toDouble();
    _fadeMs = GameEmojiThrowAnimation.fadeOutDuration.inMilliseconds.toDouble();
    _totalMs = (_flyMs + _holdMs + _fadeMs).round();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs),
    );

    final flyEnd = _flyMs / _totalMs;
    _position = Tween<Offset>(begin: widget.start, end: widget.end).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0, flyEnd, curve: Curves.easeInOut),
      ),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.4, end: 1.15),
        weight: _flyMs * 0.55,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.15, end: 1.0),
        weight: _flyMs * 0.45,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: _holdMs),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.85),
        weight: _fadeMs,
      ),
    ]).animate(_controller);

    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0),
        weight: _flyMs * 0.2,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: _flyMs * 0.8 + _holdMs,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0),
        weight: _fadeMs,
      ),
    ]).animate(_controller);

    _controller.forward().whenComplete(() {
      if (mounted) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 72.0;
    final mediaType = GameEmojiUrls.mediaTypeFor(widget.emojiUrl);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: _position.value.dx - size / 2,
          top: _position.value.dy - size / 2,
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipOval(
            child: GameEmojiVisual(
              url: widget.emojiUrl,
              size: size,
              animate: true,
              fit: BoxFit.cover,
              mediaType: mediaType,
            ),
          ),
        ),
      ),
    );
  }
}
