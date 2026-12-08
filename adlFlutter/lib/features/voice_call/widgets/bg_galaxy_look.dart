import 'dart:math';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

class BgGalaxyLook extends StatelessWidget {
  final Widget child;
  const BgGalaxyLook({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return  Stack(
          children: [
            /// 1. MAIN MULTI-LAYERED BACKGROUND (deep center)
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.1, -0.2), // center slightly upward
                    radius: 1.4,
                    colors: [
                      Color(0xFF08051B), // deepest center (very dark)
                      Color(0xFF120A3E),
                      Color(0xFF1D0F55),
                      Color(0xFF2E1072), // outer subtle purple
                    ],
                    stops: [0.0, 0.35, 0.75, 1.0],
                  ),
                ),
              ),
            ),

            /// 2. TOP-RIGHT PURPLE NEBULA
            Positioned(
              right: -140,
              top: -160,
              child: Container(
                height: 420,
                width: 420,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0x44B87BFF), // transparent purple cloud
                      Colors.transparent,
                    ],
                    radius: 1.0,
                  ),
                ),
              ),
            ),

            /// 3. BOTTOM-LEFT PINK GLOW (better blending)
            Positioned(
              left: -150,
              bottom: -140,
              child: Container(
                height: 500,
                width: 500,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0x33FF44CC), // very soft pink nebula
                      Colors.transparent,
                    ],
                    radius: 1.0,
                  ),
                ),
              ),
            ),

            /// 4. CENTER VIGNETTE DARKENING
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.0,
                    colors: [
                      Colors.black.withValues(alpha:0.40), // stronger dark center
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            /// 5. STAR FIELD
            Positioned.fill(
              child: CustomPaint(
                painter: StarFieldPainter(),
              ),
            ),

            /// 6. OPTIONAL GLASS OVERLAY (for subtle frosty look)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha:0.03),
                      Colors.white.withValues(alpha:0.005),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            Positioned.fill(child: child)
          ],
        );
  }
}

class StarFieldPainter extends CustomPainter {
  final int starCount = 80;
  final Random random = Random();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha:0.4);

    for (int i = 0; i < starCount; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.2;

      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
