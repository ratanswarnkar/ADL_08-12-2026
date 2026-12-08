import 'package:flutter/material.dart';

import 'game_emoji_throw_animation.dart';
import 'game_emoji_urls.dart';
import 'game_emoji_visual.dart';

/// Shows emoji on one profile spot (sender == receiver): pop, hold, fade.
class GameEmojiPopOnSpot extends StatefulWidget {
  const GameEmojiPopOnSpot({
    super.key,
    required this.emojiUrl,
    required this.center,
    this.onComplete,
    this.holdDuration = const Duration(milliseconds: 3500),
  });

  final String emojiUrl;
  final Offset center;
  final VoidCallback? onComplete;
  final Duration holdDuration;

  @override
  State<GameEmojiPopOnSpot> createState() => _GameEmojiPopOnSpotState();
}

class _GameEmojiPopOnSpotState extends State<GameEmojiPopOnSpot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  late final double _popMs;
  late final double _holdMs;
  late final double _fadeMs;
  late final int _totalMs;

  @override
  void initState() {
    super.initState();
    _popMs = 400;
    _holdMs = widget.holdDuration.inMilliseconds.toDouble();
    _fadeMs = GameEmojiThrowAnimation.fadeOutDuration.inMilliseconds.toDouble();
    _totalMs = (_popMs + _holdMs + _fadeMs).round();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs),
    );
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.2, end: 1.15),
        weight: _popMs * 0.7,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.15, end: 1.0),
        weight: _popMs * 0.3,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: _holdMs),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0),
        weight: _fadeMs,
      ),
    ]).animate(curve);

    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0),
        weight: _popMs,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: _holdMs,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0),
        weight: _fadeMs,
      ),
    ]).animate(curve);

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
          left: widget.center.dx - size / 2,
          top: widget.center.dy - size / 2,
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
        );
      },
      child: ClipOval(
        child: GameEmojiVisual(
          url: widget.emojiUrl,
          size: size,
          animate: true,
          fit: BoxFit.cover,
          mediaType: mediaType,
        ),
      ),
    );
  }
}
