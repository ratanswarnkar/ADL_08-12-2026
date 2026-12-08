import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppGradientType { gold, whiteGray, whiteSoftGold }

class AppText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color? color;
  final FontWeight? fontWeight;
  final double? fontSize;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final EdgeInsetsGeometry? padding;
  final void Function()? onTap;

  const AppText(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight,
    this.fontSize,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: padding ?? EdgeInsets.all(0),
        child: Text(
          overflow: overflow,
          text,
          style:
              style?.copyWith(
                color: color ?? Colors.black,
                fontWeight: fontWeight,
                fontSize: fontSize,
              ) ??
              GoogleFonts.nunito(
                color: color ?? Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: fontWeight,
                fontSize: fontSize,
              ),
          textAlign: textAlign,
          maxLines: maxLines,
        ),
      ),
    );
  }
}

class AppGradientText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final EdgeInsetsGeometry? padding;
  final void Function()? onTap;
  final AppGradientType gradientType;

  const AppGradientText(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.padding,
    this.onTap,
    this.gradientType = AppGradientType.gold, // default
  });

  // 🔥 Gold gradient
  static const LinearGradient _goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      // Color(0xFFFFE7A3),
      // Color(0xFFFFC857),
      // Color(0xFFFFA000),
      Color(0xFFFA1D9A),
      Color(0xFFFF6D9A),
      Color(0xFFFF2D9A),
    ],
  );

  // 🤍 White / Silver gradient
  static const LinearGradient whiteGray = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF2F4F8), Color(0xFFE1E6EE)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient whiteGrayGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE7A3), Color(0xFFFFC857), Color(0xFFFFA000)],
    // colors: [
    //   Color(0xFFFFFFFF), // pure white
    //   Color(0xFFF5F6F8), // ultra light gray
    //   Color(0xFFE9EDF2), // soft gray
    // ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient whiteSoftGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF), // white highlight
      Color(0xFFFFF3D1), // very soft champagne
      Color(0xFFFFE4A8), // light golden tint
    ],
    stops: [0.0, 0.55, 1.0],
  );

  LinearGradient get _gradient {
    switch (gradientType) {
      case AppGradientType.whiteGray:
        return whiteGrayGradient;
      case AppGradientType.whiteSoftGold:
        return whiteSoftGoldGradient;
      case AppGradientType.gold:
      default:
        return _goldGradient;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: ShaderMask(
          shaderCallback: (bounds) {
            return _gradient.createShader(
              Rect.fromLTWH(0, 0, bounds.width, bounds.height),
            );
          },
          blendMode: BlendMode.srcIn,
          child: Text(
            text,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
            style: GoogleFonts.nunito(
              fontSize: fontSize ?? 14,
              fontWeight: fontWeight ?? FontWeight.w700,
              color: Colors.black, // required
              height: 1.2,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}
