

import 'dart:math';
import 'package:flutter/material.dart';

class MultiWaveFrequencyLine extends StatelessWidget {
  final int segmentCount;
  final List<int> waveSegments; // e.g. [1, 3]
  final double straightThickness;
  final double waveAmplitude;
  final double waveFrequency;
  final Gradient gradient;
  final Color highlightColor;
  final bool showGlow;

  const MultiWaveFrequencyLine({
    Key? key,
    this.segmentCount = 5,
    this.waveSegments = const [1, 3], // TWO WAVES
    this.straightThickness = 1.5,
    this.waveAmplitude = 40,
    this.waveFrequency = 4,
    this.gradient = const LinearGradient(
      colors: [Colors.purpleAccent, Colors.purpleAccent],
    ),
    this.highlightColor = Colors.white,
    this.showGlow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MultiWavePainter(
        segmentCount: segmentCount,
        waveSegments: waveSegments,
        straightThickness: straightThickness,
        waveAmplitude: waveAmplitude,
        waveFrequency: waveFrequency,
        gradient: gradient,
        highlightColor: highlightColor,
        showGlow: showGlow,
      ),
    );
  }
}

class _MultiWavePainter extends CustomPainter {
  final int segmentCount;
  final List<int> waveSegments;
  final double straightThickness;
  final double waveAmplitude;
  final double waveFrequency;
  final Gradient gradient;
  final Color highlightColor;
  final bool showGlow;

  _MultiWavePainter({
    required this.segmentCount,
    required this.waveSegments,
    required this.straightThickness,
    required this.waveAmplitude,
    required this.waveFrequency,
    required this.gradient,
    required this.highlightColor,
    required this.showGlow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h / 2;
    final segW = w / segmentCount;

    final mainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = straightThickness
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, w, h));

    if (showGlow) {
      final glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = straightThickness * 3.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, straightThickness * 5)
        ..shader = gradient.createShader(Rect.fromLTWH(0, 0, w, h))
        ..blendMode = BlendMode.plus;

      _drawFull(canvas, glow, segW, cy);
    }

    _drawFull(canvas, mainPaint, segW, cy);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = straightThickness * 0.9
      ..color = highlightColor.withValues(alpha:0.7)
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(0, -straightThickness * 0.35);
    _drawFull(canvas, highlightPaint, segW, cy);
    canvas.restore();
  }

  void _drawFull(Canvas canvas, Paint paint, double segW, double cy) {
    final path = Path();
    bool hasPathStart = false;
    double x = 0;

    for (int i = 0; i < segmentCount; i++) {
      final start = x;
      final end = x + segW;

      if (waveSegments.contains(i)) {
        // WAVE SEGMENT
        final int steps = (segW / 3).round();
        for (int s = 0; s <= steps; s++) {
          final t = s / steps;
          final px = start + t * (end - start);
          final angle = t * waveFrequency * 2 * pi;
          final envelope = (0.5 - 0.5 * cos(pi * t)); // smooth edges
          final py = cy - sin(angle) * waveAmplitude * envelope;

          if (!hasPathStart) {
            path.moveTo(px, py);
            hasPathStart = true;
          } else {
            path.lineTo(px, py);
          }
        }
      } else {
        // STRAIGHT SEGMENT
        if (!hasPathStart) {
          path.moveTo(start, cy);
          hasPathStart = true;
        }
        path.lineTo(end, cy);
      }

      x += segW;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

