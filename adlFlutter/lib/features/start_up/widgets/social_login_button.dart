import 'package:flutter/material.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_text.dart';

class SocialLoginButton extends StatelessWidget {
  final String label;
  final String icon;
  final double? width;
  final void Function()? onTap;

  const SocialLoginButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasIcon = icon.isNotEmpty;
    final double iconSize = ScreenSize.width / 13;
    final double buttonWidth = width != null
        ? ScreenSize.width / width!
        : double.infinity;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
        width: buttonWidth,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),

          // ── Exact gradient from image ──────────────────────────────
          // Orange (left) ──────────────────────> Hot Pink (right)
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFFF6500), // deep orange  (left edge)
              Color(0xFFFF2D78),
              // Color(0xFF9B00CC), // hot pink     (right edge)
            ],
          ),

          // ── Pink glow shadow (same as image) ──────────────────────
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF2D78).withValues(alpha: 0.50),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Glossy top-shine overlay (3D feel like image) ────────
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: 27, // top half only
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.18),
                          Colors.white.withOpacity(0.00),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Icon (left side) ──────────────────────────────────────
            if (hasIcon)
              Positioned(
                left: AppSpacing.md,
                child: Container(
                  height: iconSize,
                  width: iconSize,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: icon.contains('facebook')
                      ? Image.asset(
                          icon,
                          height: iconSize * 0.6,
                          width: iconSize * 0.6,
                          color: const Color(0xFF4B72B3),
                        )
                      : Image.asset(
                          icon,
                          height: iconSize * 0.6,
                          width: iconSize * 0.6,
                          fit: BoxFit.contain,
                        ),
                ),
              ),

            if (!hasIcon)
              Positioned(
                left: AppSpacing.md,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Icon(
                    Icons.phone_android,
                    color: const Color(0xFF4B72B3),
                    size: iconSize * 0.65,
                  ),
                ),
              ),

            // ── Label (center) ────────────────────────────────────────
            AppText(
              label,
              style: TextStyles.body(context).copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
