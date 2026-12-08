import 'package:flutter/material.dart';

/// Animated emoji reaction widget that shows emoji above user profile
/// Animates with scale, fade, and upward movement
class AnimatedEmojiReaction extends StatefulWidget {
  final String emoji;
  final Duration duration;
  final double size; // Size of the emoji (font size)

  const AnimatedEmojiReaction({
    super.key,
    required this.emoji,
    this.duration = const Duration(seconds: 5),
    this.size = 48.0, // Default size
  });

  @override
  State<AnimatedEmojiReaction> createState() => _AnimatedEmojiReactionState();
}

class _AnimatedEmojiReactionState extends State<AnimatedEmojiReaction>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _positionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // Scale: 0 -> 1.5 -> 1.2 -> 0.5 (pop out, hold, then shrink while fading)
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.5).chain(
          CurveTween(curve: Curves.elasticOut),
        ),
        weight: 0.15, // Quick pop out
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.5, end: 1.2).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 0.1, // Settle
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.2, end: 1.2).chain(
          CurveTween(curve: Curves.linear),
        ),
        weight: 0.3, // Hold visible
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.2, end: 0.5).chain(
          CurveTween(curve: Curves.easeIn),
        ),
        weight: 0.45, // Shrink while fading
      ),
    ]).animate(_controller);

    // Opacity: 0 -> 1 -> 1 -> 0 (fade in, hold, fade out)
    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 0.15, // Quick fade in
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.0).chain(
          CurveTween(curve: Curves.linear),
        ),
        weight: 0.3, // Hold fully visible
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0).chain(
          CurveTween(curve: Curves.easeIn),
        ),
        weight: 0.55, // Fade out while moving up
      ),
    ]).animate(_controller);

    // Position: start from center (0, 0), move up significantly
    _positionAnimation = Tween<Offset>(
      begin: const Offset(0, 0), // Start at center
      end: const Offset(0, -1.2), // Move up (120% of widget height)
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SlideTransition(
          position: _positionAnimation,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Text(
                widget.emoji,
                style: TextStyle(fontSize: widget.size),
              ),
            ),
          ),
        );
      },
    );
  }
}

