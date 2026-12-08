
import 'package:flutter/material.dart';

import '../../core/utils/app_text_styles.dart';
import 'app_text.dart';

class JellyRectButton extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final String text;
  final VoidCallback? onPressed;

  const JellyRectButton({
    super.key,
    required this.width,
    required this.height,
    required this.radius,
    required this.text,
    this.onPressed,
  });

  @override
  State<JellyRectButton> createState() => _JellyRectButtonState();
}

class _JellyRectButtonState extends State<JellyRectButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 0.08,
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(curve: Curves.easeOut, parent: _ctrl));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _down(_) => _ctrl.forward();
  void _up(_) => _ctrl.reverse();
  void _cancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed ?? () {},
      onTapDown: _down,
      onTapUp: _up,
      onTapCancel: _cancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // MAIN RECT WITH GRADIENT & BORDER
            Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFF3B30), // red
                    Color(0xFFFFD60A), // yellow
                  ],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
            ),

            // INNER TOP SHADOW OVERLAY
            Container(
              width: widget.width - 6,
              height: widget.height - 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius - 3),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Colors.black.withValues(alpha:0.25),
                    Colors.black.withValues(alpha:0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // GLOSSY HIGHLIGHT (TOP-LEFT)
            // Positioned(
            //   top: widget.height * 0.12,
            //   left: widget.width * 0.12,
            //   child: Container(
            //     width: widget.width * 0.75,
            //     height: widget.height * 0.1,
            //     decoration: BoxDecoration(
            //       borderRadius: BorderRadius.circular(widget.radius * 0.4),
            //       gradient: LinearGradient(
            //         begin: Alignment.topLeft,
            //         end: Alignment.bottomRight,
            //         colors: [
            //           Colors.white.withValues(alpha:0.4),
            //           Colors.white.withValues(alpha:0.12),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),

            // CENTER TEXT
            AppText(
              widget.text,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: AspectSize.scale(context, 17),
                shadows: const [Shadow(color: Colors.black26, blurRadius: 4)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}