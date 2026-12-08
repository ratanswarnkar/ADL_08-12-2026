import 'package:flutter/material.dart';

/// Animated Casino Countdown Timer for Three Colour (Teen Patti)
/// Supports:
/// - Celestial Animated Star GIF background (`star_white.gif`)
/// - Punchy bounce-pop scale animation on every second tick
/// - Urgent heartbeat pulsing scale + neon crimson flame aura when <= 5s
/// - Dual drop shadows ensuring high contrast against the star
/// - Sleek locked state when betting period ends
class CasinoCountdownTimer extends StatefulWidget {
  final int remainingSec;
  final bool isBettingOpen;
  final int totalSec;
  final bool useStarGif;

  const CasinoCountdownTimer({
    super.key,
    required this.remainingSec,
    required this.isBettingOpen,
    this.totalSec = 30,
    this.useStarGif = true,
  });

  @override
  State<CasinoCountdownTimer> createState() => _CasinoCountdownTimerState();
}

class _CasinoCountdownTimerState extends State<CasinoCountdownTimer>
    with TickerProviderStateMixin {
  late AnimationController _urgentPulseController;
  late Animation<double> _pulseScaleAnimation;

  @override
  void initState() {
    super.initState();

    // Urgent heartbeat pulse when remainingSec <= 5
    _urgentPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    _pulseScaleAnimation = Tween<double>(begin: 0.94, end: 1.12).animate(
      CurvedAnimation(
        parent: _urgentPulseController,
        curve: Curves.easeInOut,
      ),
    );

    _updateUrgentState();
  }

  @override
  void didUpdateWidget(covariant CasinoCountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.remainingSec != widget.remainingSec ||
        oldWidget.isBettingOpen != widget.isBettingOpen) {
      _updateUrgentState();
    }
  }

  void _updateUrgentState() {
    final isUrgent = widget.isBettingOpen &&
        widget.remainingSec > 0 &&
        widget.remainingSec <= 5;
    if (isUrgent) {
      if (!_urgentPulseController.isAnimating) {
        _urgentPulseController.repeat(reverse: true);
      }
    } else {
      if (_urgentPulseController.isAnimating) {
        _urgentPulseController.stop();
        _urgentPulseController.value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _urgentPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = widget.isBettingOpen &&
        widget.remainingSec > 0 &&
        widget.remainingSec <= 5;
    final isOpen = widget.isBettingOpen && widget.remainingSec > 0;

    // Number text color & glow
    final Color textColor = isUrgent
        ? const Color(0xFFFF1744) // Urgent Crimson Red
        : (isOpen
            ? const Color(0xFFFFD700) // Golden Yellow
            : Colors.white70); // Locked White

    final Color shadowColor = isUrgent
        ? const Color(0xFFFF1744).withValues(alpha: 0.9)
        : (isOpen
            ? const Color(0xFFFF9800).withValues(alpha: 0.8)
            : Colors.black);

    // Glowing Star Timer Container
    Widget starTimer = SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 1. Outer Neon Aura (Golden when calm, Crimson when urgent)
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: isUrgent
                      ? const Color(0xFFFF1744).withValues(alpha: 0.75)
                      : (isOpen
                          ? const Color(0xFFFFD700).withValues(alpha: 0.35)
                          : Colors.black45),
                  blurRadius: isUrgent ? 16 : 8,
                  spreadRadius: isUrgent ? 3 : 1,
                ),
              ],
            ),
          ),

          // 2. Animated Rotating Celestial Star GIF
          Positioned.fill(
            child: Image.asset(
              'assets/game/three_color/star_white.gif',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD700),
                size: 40,
              ),
            ),
          ),

          // 3. Animated Seconds Number with bounce-pop scale animation
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: Tween<double>(begin: 1.35, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: Text(
                isOpen ? '${widget.remainingSec}' : '0',
                key: ValueKey<int>(isOpen ? widget.remainingSec : -1),
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 5,
                      offset: const Offset(1, 1),
                    ),
                    Shadow(
                      color: Colors.black,
                      blurRadius: 6,
                      offset: const Offset(-1, -1),
                    ),
                    Shadow(
                      color: shadowColor,
                      blurRadius: isUrgent ? 10 : 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // Apply urgent scale pulse when countdown <= 5s
    if (isUrgent) {
      return AnimatedBuilder(
        animation: _pulseScaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _pulseScaleAnimation.value,
          child: child,
        ),
        child: starTimer,
      );
    }

    return starTimer;
  }
}
