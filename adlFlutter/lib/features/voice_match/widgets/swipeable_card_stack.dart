import 'dart:math' as math;
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/voice_match/widgets/match_user_tile.dart';
import 'package:flutter/material.dart';

import '../models/voice_match_user.dart';

class SwipeableCardStack extends StatefulWidget {
  final List<VoiceMatchUser> users;
  final Function(String direction) onSwipe;
  final VoidCallback? onCardShown;

  const SwipeableCardStack({
    super.key,
    required this.users,
    required this.onSwipe,
    this.onCardShown,
  });

  @override
  State<SwipeableCardStack> createState() => _SwipeableCardStackState();
}

class _SwipeableCardStackState extends State<SwipeableCardStack>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  Offset _position = Offset.zero;
  double _angle = 0.0;
  String? _swipeDirection; // 'left', 'right', or null

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  VoidCallback? _angleListener;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    // Trigger callback for initial card
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onCardShown?.call();
    });
  }

  @override
  void didUpdateWidget(SwipeableCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset index if users list changed (e.g., after swipe)
    if (widget.users != oldWidget.users) {
      _currentIndex = 0;
      _position = Offset.zero;
      _angle = 0.0;
      _swipeDirection = null;
      _animationController.reset();
      // Trigger callback for new card
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onCardShown?.call();
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_currentIndex >= widget.users.length) return;

    setState(() {
      _position += details.delta;
      // Limit rotation to 80 degrees (approximately 1.4 radians)
      // Smoother rotation calculation with better responsiveness
      final maxAngle = 1.4; // 80 degrees in radians
      final rotationFactor = 0.008; // Reduced for smoother rotation
      final calculatedAngle = _position.dx * rotationFactor;
      _angle = calculatedAngle.clamp(-maxAngle, maxAngle);

      // Determine swipe direction based on horizontal position
      if (_position.dx.abs() > 20) {
        _swipeDirection = _position.dx > 0 ? 'right' : 'left';
      } else {
        _swipeDirection = null;
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_currentIndex >= widget.users.length) return;

    final screenWidth = ScreenSize.width;
    final threshold = screenWidth * 0.3; // 30% of screen width

    String? swipeDirection;

    if (_position.dx.abs() > threshold) {
      swipeDirection = _position.dx > 0 ? 'right' : 'left';
      _swipeCard(swipeDirection);
    } else if (_position.dy < -threshold) {
      // Swipe up (super like)
      swipeDirection = 'super';
      _swipeCard(swipeDirection);
    } else {
      // Return to center
      _returnToCenter();
    }
  }

  void _swipeCard(String direction) {
    // Create smooth exit animation
    _slideAnimation =
        Tween<Offset>(
          begin: _position,
          end: Offset(
            direction == 'left' ? -ScreenSize.width * 2 : ScreenSize.width * 2,
            direction == 'super' ? -ScreenSize.height * 2 : _position.dy,
          ),
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOutCubic, // Smoother curve
          ),
        );

    // Animate angle back to 0 during exit
    final angleAnimation = Tween<double>(begin: _angle, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _angleListener = () {
      setState(() {
        _angle = angleAnimation.value;
      });
    };
    _animationController.addListener(_angleListener!);

    _animationController.forward().then((_) {
      widget.onSwipe(direction);
      if (_angleListener != null) {
        _animationController.removeListener(_angleListener!);
        _angleListener = null;
      }
      setState(() {
        _currentIndex++;
        _position = Offset.zero;
        _angle = 0.0;
        _swipeDirection = null;
      });
      _animationController.reset();
      // Trigger callback for new card after swipe
      if (_currentIndex < widget.users.length) {
        widget.onCardShown?.call();
      }
    });
  }

  void _returnToCenter() {
    // Smooth return animation
    _slideAnimation = Tween<Offset>(begin: _position, end: Offset.zero).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic, // Smoother spring-like return
      ),
    );

    // Animate angle back to 0
    final angleAnimation = Tween<double>(begin: _angle, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _angleListener = () {
      setState(() {
        _angle = angleAnimation.value;
      });
    };
    _animationController.addListener(_angleListener!);

    _animationController.forward().then((_) {
      if (_angleListener != null) {
        _animationController.removeListener(_angleListener!);
        _angleListener = null;
      }
      setState(() {
        _position = Offset.zero;
        _angle = 0.0;
        _swipeDirection = null;
      });
      _animationController.reset();
    });
  }

  void _onActionButtonTap(String action) {
    if (_currentIndex >= widget.users.length) return;

    String direction;
    switch (action) {
      case 'reject':
        direction = 'left';
        break;
      case 'super':
        direction = 'super';
        break;
      case 'play':
        // Play action doesn't trigger swipe, just plays audio
        // You can add audio playback logic here
        return;
      default:
        return;
    }

    _position = Offset(
      direction == 'left' ? -100 : 100,
      direction == 'super' ? -100 : 0,
    );
    _swipeCard(direction);
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= widget.users.length) {
      return const SizedBox.shrink();
    }

    // Show up to 3 cards in stack
    final visibleCards = math.min(3, widget.users.length - _currentIndex);
    final cards = List.generate(visibleCards, (index) {
      final userIndex = _currentIndex + index;
      if (userIndex >= widget.users.length) return null;

      final user = widget.users[userIndex];
      final isTopCard = index == 0;

      return _buildCard(user: user, index: index, isTopCard: isTopCard);
    }).whereType<Widget>().toList();

    return Stack(
      alignment: Alignment.center,
      children: cards.reversed.toList(),
    );
  }

  Widget _buildCard({
    required VoiceMatchUser user,
    required int index,
    required bool isTopCard,
  }) {
    final scale = 1.0 - (index * 0.025); // Slightly smaller cards behind
    final offset = index * -16.0; // Slight vertical offset

    Widget card = MatchUserTile(
      user: user,
      onActionTap: isTopCard ? _onActionButtonTap : null,
      swipeDirection: isTopCard ? _swipeDirection : null,
    );

    if (isTopCard) {
      // Apply transform only to top card
      final currentPosition = _animationController.isAnimating
          ? _slideAnimation.value
          : _position;

      card = Transform.translate(
        offset: currentPosition,
        child: Transform.rotate(
          angle: _angle,
          alignment: Alignment.bottomCenter, // Rotate from bottom center
          child: GestureDetector(
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: card,
          ),
        ),
      );
    } else {
      // Static cards behind
      card = Transform.translate(
        offset: Offset(0, offset),
        child: Transform.scale(
          scale: scale,
          child: Opacity(opacity: 1, child: card),
        ),
      );
    }

    return Positioned.fill(child: card);
  }
}
