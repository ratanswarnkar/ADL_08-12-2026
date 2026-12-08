import 'package:flutter/material.dart';

class GradientBorderCard extends StatelessWidget {
  final Widget child;
  final double borderWidth;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const GradientBorderCard({
    super.key,
    required this.child,
    this.borderWidth = 1.5,
    this.borderRadius = 24,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientBorderPainter(
        borderWidth: borderWidth,
        borderRadius: borderRadius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF2D9A),

            Color(0xFF9B00CC),
            Color(0xFFFF6500),
            Color(0xFF5500AA),
          ],
          stops: [0.0, 0.5, 1.0, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(borderWidth),
        child: Container(
          padding:
              padding ??
              const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
          // ✅ Andar bilkul transparent — sirf border dikhega
          color: Colors.transparent,
          child: child,
        ),
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final double borderWidth;
  final double borderRadius;
  final Gradient gradient;

  const _GradientBorderPainter({
    required this.borderWidth,
    required this.borderRadius,
    required this.gradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rRect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    final paint = Paint()
      // ✅ Gradient shader sirf border stroke pe apply hoga
      ..shader = gradient.createShader(rect)
      ..strokeWidth = borderWidth
      ..style = PaintingStyle.stroke; // stroke = sirf border, fill nahi

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(_GradientBorderPainter old) =>
      old.borderWidth != borderWidth ||
      old.borderRadius != borderRadius ||
      old.gradient != gradient;
}
