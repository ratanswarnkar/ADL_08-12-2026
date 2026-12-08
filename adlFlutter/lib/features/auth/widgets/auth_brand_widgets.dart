import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Brand colours used by the sign-in screens.
class AuthBrand {
  static const Color whatsappGreen = Color(0xFF25D366);
  static const Color whatsappDark = Color(0xFF128C7E);
  static const Color facebookBlue = Color(0xFF1877F2);
  static const Color gold = Color(0xFFFFD36E);
  static const Color deepPurple = Color(0xFF1A0624);
  static const Color plum = Color(0xFF3A0D4A);
}

/// WhatsApp-style glyph (green badge, white chat bubble with tail and a
/// handset) drawn in code, so no third-party logo asset is needed.
class WhatsAppGlyph extends StatelessWidget {
  const WhatsAppGlyph({super.key, this.size = 24});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WhatsAppBubblePainter(),
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(bottom: size * 0.02),
            child: Icon(Icons.call, color: Colors.white, size: size * 0.42),
          ),
        ),
      ),
    );
  }
}

class _WhatsAppBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(c, r, Paint()..color = AuthBrand.whatsappGreen);

    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final br = r * 0.62;
    // Bubble ring with a gap at the lower-left for the tail.
    final rect = Rect.fromCircle(center: c, radius: br);
    canvas.drawArc(rect, math.pi * 0.78, math.pi * 1.82, false, stroke);
    final tail = Path()
      ..moveTo(c.dx + br * math.cos(math.pi * 0.78), c.dy + br * math.sin(math.pi * 0.78))
      ..lineTo(c.dx - br * 0.95, c.dy + br * 0.98)
      ..lineTo(c.dx + br * math.cos(math.pi * 0.60), c.dy + br * math.sin(math.pi * 0.60));
    canvas.drawPath(tail, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-width pill button used for the three sign-in options.
class AuthOptionButton extends StatelessWidget {
  const AuthOptionButton({
    super.key,
    required this.label,
    required this.leading,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.loading = false,
    this.semanticsLabel,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final bool loading;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel ?? label,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(28),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: loading ? null : onPressed,
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: borderColor != null
                  ? Border.all(color: borderColor!, width: 1.2)
                  : null,
            ),
            child: Row(
              children: [
                SizedBox(width: 28, height: 28, child: Center(child: leading)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: loading
                      ? Padding(
                          padding: const EdgeInsets.all(4),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: foreground,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
