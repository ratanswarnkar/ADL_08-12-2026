import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';

/// Animated like button with impressive feedback animations
class AnimatedLikeButton extends StatefulWidget {
  const AnimatedLikeButton({
    super.key,
    required this.hasLiked,
    required this.likeCount,
    this.onTap,
    this.icon,
    this.likedIcon,
    this.size = 24.0,
    this.showCount = true,
    this.color,
    this.likedColor,
    this.backgroundColor,
    this.labelStyle,
    this.padding,
    this.borderRadius,
  });

  final bool hasLiked;
  final int likeCount;
  final VoidCallback? onTap;
  final IconData? icon;
  final IconData? likedIcon;
  final double size;
  final bool showCount;
  final Color? color;
  final Color? likedColor;
  final Color? backgroundColor;
  final TextStyle? labelStyle;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;

  @override
  State<AnimatedLikeButton> createState() => _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends State<AnimatedLikeButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _particleController;
  late AnimationController _colorController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _particleAnimation;
  late Animation<Color?> _colorAnimation;

  bool _previousLikedState = false;

  @override
  void initState() {
    super.initState();
    _previousLikedState = widget.hasLiked;

    // Scale animation for tap feedback
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(
        parent: _scaleController,
        curve: Curves.elasticOut,
      ),
    );

    // Particle animation
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _particleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _particleController,
        curve: Curves.easeOut,
      ),
    );

    // Color transition animation
    _colorController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _colorAnimation = ColorTween(
      begin: widget.color ?? Colors.grey,
      end: widget.likedColor ?? AppColor.primary,
    ).animate(
      CurvedAnimation(
        parent: _colorController,
        curve: Curves.easeInOut,
      ),
    );

    // Set initial color animation state
    if (widget.hasLiked) {
      _colorController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AnimatedLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hasLiked != widget.hasLiked) {
      _handleLikeStateChange();
    }
    // Update color animation based on new liked state
    if (widget.hasLiked) {
      _colorController.forward();
    } else {
      _colorController.reverse();
    }
  }

  void _handleLikeStateChange() {
    // Only animate particles when transitioning from unliked to liked
    if (!_previousLikedState && widget.hasLiked) {
      _particleController.forward(from: 0.0).then((_) {
        _particleController.reset();
      });
    }
    _previousLikedState = widget.hasLiked;
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    // Haptic feedback
    HapticFeedback.mediumImpact();
    
    // Scale animation
    _scaleController.forward(from: 0.0).then((_) {
      _scaleController.reverse();
    });
    
    // Trigger the actual like action
    widget.onTap!();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _particleController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.hasLiked
        ? (widget.likedIcon ?? CupertinoIcons.hand_thumbsup_fill)
        : (widget.icon ?? CupertinoIcons.hand_thumbsup);
    
    final currentColor = _colorAnimation.value ?? 
        (widget.hasLiked 
            ? (widget.likedColor ?? AppColor.primary)
            : (widget.color ?? Colors.grey));

    final isInteractive = widget.onTap != null;

    return GestureDetector(
      onTap: isInteractive ? _handleTap : null,
      child: Container(
        padding: widget.padding ??
            EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? Colors.transparent,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(7),
        ),
          child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            // Main button content
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon with particles overlay
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Particles animation layer
                    if (widget.hasLiked && _particleController.isAnimating)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _particleAnimation,
                          builder: (context, child) {
                            return CustomPaint(
                              size: Size(widget.size * 2.5, widget.size * 2.5),
                              painter: _ParticlePainter(
                                progress: _particleAnimation.value,
                                color: widget.likedColor ?? AppColor.primary,
                              ),
                            );
                          },
                        ),
                      ),
                    // Icon with scale animation
                    AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Icon(
                            icon,
                            size: AspectSize.scale(context, widget.size),
                            color: currentColor,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                if (widget.showCount) ...[
                  SizedBox(width: AppSpacing.xs),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: widget.labelStyle ??
                        TextStyles.body1(context).copyWith(
                          color: currentColor,
                          fontWeight: FontWeight.w600,
                        ),
                    child: Text('${widget.likeCount}'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for particle burst effect
class _ParticlePainter extends CustomPainter {
  _ParticlePainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final particleCount = 8;
    final maxRadius = size.width * 0.6;

    for (int i = 0; i < particleCount; i++) {
      final angle = (2 * math.pi * i) / particleCount;
      final distance = maxRadius * progress * (1 - progress * 0.5);
      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance;
      
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final particleSize = 4.0 * (1 - progress);
      
      final paint = Paint()
        ..color = color.withValues(alpha:opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x, y),
        particleSize,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

