import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FriendBackground extends ConsumerWidget {
  final Widget child;

  const FriendBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: SineWaveGradientPainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class SineWaveGradientPainter extends CustomPainter {
  SineWaveGradientPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bgGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF0a1628),
        Color(0xFF001a3d),
        Color(0xFF002855),
        Color(0xFF001a3d),
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
    );

    final bgPaint = Paint()
      ..shader = bgGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      bgPaint,
    );

    _drawSineWaveLayer(canvas, size, 0, 0.2, 150, 0.003, 0);
    _drawSineWaveLayer(canvas, size, 1, 0.35, 120, 0.0025, 0.5);
    _drawSineWaveLayer(canvas, size, 2, 0.5, 180, 0.0035, 1.0);
    _drawSineWaveLayer(canvas, size, 3, 0.65, 140, 0.0028, 1.5);
    _drawSineWaveLayer(canvas, size, 4, 0.75, 160, 0.0032, 2.0);

    _addFlowingBlur(canvas, size);
  }

  void _drawSineWaveLayer(
      Canvas canvas,
      Size size,
      int layerIndex,
      double heightRatio,
      double amplitude,
      double frequency,
      double phase,
      ) {
    final path = Path();
    final centerY = size.height * heightRatio;

    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x += 0.5) {
      final y = centerY + math.sin(x * frequency + phase) * amplitude;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    final waveGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.fromRGBO(30, 80, 180, 0.15 + layerIndex * 0.05),
        Color.fromRGBO(40, 100, 220, 0.25 + layerIndex * 0.05),
        Color.fromRGBO(20, 60, 140, 0.12 + layerIndex * 0.05),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final paint = Paint()
      ..shader = waveGradient.createShader(
        Rect.fromLTWH(0, centerY - amplitude, size.width, amplitude * 3),
      )
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Color.fromRGBO(100, 150, 255, 0.2 + layerIndex * 0.03)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final highlightPath = Path();
    for (double x = 0; x <= size.width; x += 0.5) {
      final y = centerY + math.sin(x * frequency + phase) * amplitude;
      if (x == 0) {
        highlightPath.moveTo(x, y);
      } else {
        highlightPath.lineTo(x, y);
      }
    }
    canvas.drawPath(highlightPath, highlightPaint);
  }

  void _addFlowingBlur(Canvas canvas, Size size) {
    final positions = [
      {'x': 0.2, 'y': 0.3, 'radius': 300.0, 'opacity': 0.15},
      {'x': 0.7, 'y': 0.5, 'radius': 350.0, 'opacity': 0.12},
      {'x': 0.4, 'y': 0.7, 'radius': 280.0, 'opacity': 0.1},
    ];

    for (var pos in positions) {
      final gradient = RadialGradient(
        colors: [
          Color.fromRGBO(60, 120, 255, pos['opacity'] as double),
          Color.fromRGBO(40, 90, 200, (pos['opacity'] as double) * 0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(
            center: Offset(
              size.width * (pos['x'] as double),
              size.height * (pos['y'] as double),
            ),
            radius: pos['radius'] as double,
          ),
        );

      canvas.drawCircle(
        Offset(
          size.width * (pos['x'] as double),
          size.height * (pos['y'] as double),
        ),
        pos['radius'] as double,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(SineWaveGradientPainter oldDelegate) => false;
}