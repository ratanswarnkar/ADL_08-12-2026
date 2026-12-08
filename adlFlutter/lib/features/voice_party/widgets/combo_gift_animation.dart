import 'dart:async';
import 'package:flutter/material.dart';
import '../models/gift_received.dart';
import '../services/combo_gift_service.dart';

/// Combo gift animation widget that shows multiple gifts in sequence
class ComboGiftAnimation extends StatefulWidget {
  final List<GiftReceived> comboGifts;
  final VoidCallback? onComplete;

  const ComboGiftAnimation({
    super.key,
    required this.comboGifts,
    this.onComplete,
  });

  @override
  State<ComboGiftAnimation> createState() => _ComboGiftAnimationState();
}

class _ComboGiftAnimationState extends State<ComboGiftAnimation>
    with TickerProviderStateMixin {
  final ComboGiftService _comboService = ComboGiftService();
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late AnimationController _fadeController;

  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  int _currentGiftIndex = 0;
  Timer? _sequenceTimer;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // Setup animations
    _slideAnimation =
        Tween<Offset>(
          begin: const Offset(0, 1), // Start from bottom
          end: Offset.zero, // End at center
        ).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );

    _scaleAnimation =
        Tween<double>(
          begin: 0.3,
          end: 1.2, // Slight overshoot for bounce effect
        ).animate(
          CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
        );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    // Start the combo animation sequence
    _startComboSequence();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _scaleController.dispose();
    _fadeController.dispose();
    _sequenceTimer?.cancel();
    super.dispose();
  }

  void _startComboSequence() {
    if (widget.comboGifts.isEmpty) {
      widget.onComplete?.call();
      return;
    }

    _currentGiftIndex = 0;
    _showNextGift();

    // Schedule subsequent gifts
    if (widget.comboGifts.length > 1) {
      _sequenceTimer = Timer.periodic(_comboService.giftDelay, (timer) {
        _currentGiftIndex++;
        if (_currentGiftIndex < widget.comboGifts.length) {
          _showNextGift();
        } else {
          _completeCombo();
        }
      });
    }
  }

  void _showNextGift() {
    if (_currentGiftIndex >= widget.comboGifts.length) return;

    setState(() {
      _isAnimating = true;
    });

    // Reset controllers
    _slideController.reset();
    _scaleController.reset();
    _fadeController.reset();

    // Start animations in sequence
    _slideController.forward().then((_) {
      _scaleController.forward();
      _fadeController.forward().then((_) {
        // Hold for a moment then fade out
        Future.delayed(const Duration(milliseconds: 800), () {
          _fadeOutCurrentGift();
        });
      });
    });
  }

  void _fadeOutCurrentGift() {
    _fadeController.reverse().then((_) {
      setState(() {
        _isAnimating = false;
      });
    });
  }

  void _completeCombo() {
    _sequenceTimer?.cancel();
    widget.onComplete?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAnimating || _currentGiftIndex >= widget.comboGifts.length) {
      return const SizedBox.shrink();
    }

    final currentGift = widget.comboGifts[_currentGiftIndex];

    return Positioned.fill(
      child: Stack(
        children: [
          // Background overlay
          Container(color: Colors.black.withValues(alpha: 0.1)),

          // Combo counter
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Combo x${_currentGiftIndex + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // Main gift animation
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _slideAnimation,
                _scaleAnimation,
                _fadeAnimation,
              ]),
              builder: (context, child) {
                return Transform.translate(
                  offset: _slideAnimation.value * 100, // Convert to pixels
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Opacity(
                      opacity: _fadeAnimation.value,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: currentGift.gift.animation.isNotEmpty
                              ? Image.network(
                                  currentGift.gift.animation,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.purple.withValues(
                                        alpha: 0.8,
                                      ),
                                      child: const Icon(
                                        Icons.card_giftcard,
                                        color: Colors.white,
                                        size: 80,
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  color: Colors.purple.withValues(alpha: 0.8),
                                  child: const Icon(
                                    Icons.card_giftcard,
                                    color: Colors.white,
                                    size: 80,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Gift info overlay
          Positioned(
            bottom: 150,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currentGift.gift.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 4,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.diamond,
                              color: Colors.cyan,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${currentGift.diamonds}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
