import 'dart:math';

import 'package:flutter/material.dart';

import '../game_helper/game_helper.dart';
import '../model/piece.dart';

class PawnWidget extends StatefulWidget {
  final double pawnSize;
  final Piece piece;
  final bool isActive;
  final VoidCallback? onTap;
  final String pawnImagePath;
  final double? counterRotation;

  const PawnWidget({
    super.key,
    required this.pawnSize,
    required this.piece,
    required this.pawnImagePath, // ← Caller dega
    this.isActive = false,
    this.onTap,
    this.counterRotation = 0.0,
  });

  @override
  State<PawnWidget> createState() => _PawnWidgetState();
}

class _PawnWidgetState extends State<PawnWidget> with TickerProviderStateMixin {
  late AnimationController _moveController;
  late Animation<double> _jump;
  late Animation<double> _scale;
  // late AnimationController _pulse;

  late AnimationController _borderRotation;

  //
  // late AnimationController _killController;
  // late Animation<double> _killProgress;

  int _lastPosition = -1;

  @override
  void initState() {
    super.initState();

    /// 🔥 MOVE CONTROLLER
    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _jump = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -(widget.pawnSize * 0.6)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -(widget.pawnSize * 0.6), end: 0.0),
        weight: 40,
      ),
    ]).animate(_moveController);

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.6,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.6,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
    ]).animate(_moveController);

    _borderRotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    if (widget.isActive) {}

    _lastPosition = widget.piece.position;
  }

  @override
  void didUpdateWidget(covariant PawnWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final positionChanged = widget.piece.position != _lastPosition;
    if (widget.piece.isBeingKilled) {
      _moveController.stop();
      _moveController.reset();
      return;
    }
    if (positionChanged) {
      _lastPosition = widget.piece.position;

      if (!widget.piece.isBeingKilled) {
        _moveController.forward(from: 0);
      } else {
        _moveController.stop();
        _moveController.reset();
      }
    }

    if (widget.isActive) {
      if (!_borderRotation.isAnimating) {
        _borderRotation.repeat();
      }
    } else {
      _borderRotation.stop();
    }
  }

  @override
  void dispose() {
    _moveController.dispose();
    // _pulse.dispose();
    _borderRotation.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final game = context.read<OfflineGameProvider>();
    // final theme = context.read<AssetThemeService>().theme;
    final baseSize = widget.pawnSize * 0.6;

    return IgnorePointer(
      ignoring: !widget.isActive,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.isActive ? () => widget.onTap?.call() : null,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _moveController,
            // _pulse,
          ]),
          builder: (context, child) {
            // final double currentJump = isKilled ? 0.0 : _jump.value;
            // final double currentScale = isKilled
            //     ? 1.0
            //     : _scale.value * (widget.isActive ? _pulse.value : 1.0);

            /// 🔥 KILL MODE
            if (widget.piece.isBeingKilled) {
              return _buildPawn(baseSize);
            }
            double highlightScale = widget.isActive ? 1.1 : 1.0;

            /// 🔥 NORMAL MOVE
            return Transform.translate(
              offset: Offset(0, _jump.value),
              child: Transform.scale(
                scale: _scale.value * highlightScale,
                // (widget.isActive ? _pulse.value : 1.0),
                child: _buildPawn(baseSize),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPawn(double baseSize) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (widget.isActive)
          Positioned(
            bottom: -widget.pawnSize * 0.15,
            child: RotationTransition(
              turns: _borderRotation,
              child: CustomPaint(
                size: Size(baseSize * 1.2, baseSize * 1.2),
                painter: DottedCirclePainter(
                  color: GameHelper.uiColorFromPlayerColor(widget.piece.color),
                  strokeWidth: 4,
                  dashCount: 15,
                ),
              ),
            ),
          ),
        Positioned(
          bottom: -widget.pawnSize * 0.10,
          child: Container(
            width: baseSize,
            height: baseSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.isActive
                    ? GameHelper.uiColorFromPlayerColor(widget.piece.color)
                    : Colors.black87,
                width: 2,
              ),
            ),
          ),
        ),

        Transform.rotate(
          angle: widget.counterRotation ?? 0.0,
          child: Image.asset(
            widget.pawnImagePath,
            width: widget.pawnSize,
            height: widget.pawnSize,
            filterQuality: FilterQuality.high,
          ),
        ),
      ],
    );
  }
}

class DottedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashCount;

  DottedCirclePainter({
    required this.color,
    this.strokeWidth = 2,
    this.dashCount = 20,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final dashAngle = (2 * pi) / dashCount;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(radius, radius), radius: radius),
        startAngle,
        dashAngle * 0.4,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
