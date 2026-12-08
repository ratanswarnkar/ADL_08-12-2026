import 'package:flutter/material.dart';

class GameCountdownTimer extends StatefulWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isBettingAllowed;
  final double size;

  const GameCountdownTimer({
    super.key,
    required this.remainingSeconds,
    this.totalSeconds = 32,
    this.isBettingAllowed = true,
    this.size = 56,
  });

  @override
  State<GameCountdownTimer> createState() => _GameCountdownTimerState();
}

class _GameCountdownTimerState extends State<GameCountdownTimer>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getTimerColor(int seconds) {
    if (seconds > 10) {
      return const Color(0xFF00E676); // Vibrant Green
    } else if (seconds > 5) {
      return const Color(0xFFFFD600); // Amber Yellow
    } else {
      return const Color(0xFFFF1744); // Urgent Red
    }
  }

  @override
  Widget build(BuildContext context) {
    final seconds = widget.remainingSeconds;
    final isUrgent = seconds <= 5 && seconds > 0;
    final color = _getTimerColor(seconds);
    final progress = widget.totalSeconds > 0
        ? (seconds / widget.totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    Widget timerCore = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0B0A1E),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isUrgent ? 0.6 : 0.25),
            blurRadius: isUrgent ? 16 : 8,
            spreadRadius: isUrgent ? 2 : 0,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: widget.size - 6,
            height: widget.size - 6,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 3.5,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (seconds > 0 && widget.isBettingAllowed) ...[
                Text(
                  '$seconds',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: widget.size * 0.34,
                    height: 1.0,
                  ),
                ),
                Text(
                  'SEC',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                    fontSize: widget.size * 0.15,
                    height: 1.0,
                  ),
                ),
              ] else ...[
                Text(
                  'STOP',
                  style: TextStyle(
                    color: const Color(0xFFFF1744),
                    fontWeight: FontWeight.w900,
                    fontSize: widget.size * 0.22,
                    height: 1.0,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    if (isUrgent) {
      return AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final scale = 1.0 + (_pulseController.value * 0.08);
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: timerCore,
      );
    }

    return timerCore;
  }
}
