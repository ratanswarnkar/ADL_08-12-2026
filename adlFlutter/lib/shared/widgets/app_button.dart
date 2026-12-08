import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:flutter/material.dart';
import '../../core/utils/app_text_styles.dart';
import 'app_text.dart';

class AppButton extends StatelessWidget {
  final Color? disableColor;
  final bool isEnabled;
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final TextStyle? textStyle;
  final bool shadowAllowed;
  final BoxBorder? border;
  final double? fSize;
  final IconData? icon;
  final String iconAlign;
  final MainAxisAlignment? mainAxisAlignment;
  final FontWeight? fontWeight;
  final List<Color>? gradientColors;

  const AppButton({
    super.key,
    this.mainAxisAlignment,
    this.disableColor,
    this.isEnabled = false,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.color,
    this.textColor,
    this.borderRadius = 50.0,
    this.padding,
    this.width,
    this.height = 55,
    this.textStyle,
    this.shadowAllowed = true,
    this.border,
    this.fSize,
    this.icon,
    this.iconAlign = 'left',
    this.fontWeight,
    this.gradientColors,

  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = !isEnabled
        ? disableColor ?? Colors.grey.shade500
        : color ?? theme.colorScheme.primary;
    final Gradient? buttonGradient =
    (isEnabled && gradientColors != null)
        ? LinearGradient(
      colors: gradientColors!,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    )
        : null;
    final txtColor = textColor ?? theme.colorScheme.onPrimary;
    Widget child = isLoading
        ? SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(txtColor),
              strokeWidth: 1.5,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment:
                mainAxisAlignment ?? MainAxisAlignment.spaceEvenly,
            children: [
              if (icon != null && iconAlign == 'left') ...[
                Icon(icon, color: txtColor, size: 20),
                const SizedBox(width: 8),
              ],
              icon != null
                  ? AppText(
                      textAlign: TextAlign.center,
                      text,
                      color: txtColor,
                      fontWeight: fontWeight ?? FontWeight.w700,
                      fontSize: AspectSize.scale(context, fSize ?? 16),
                      style: textStyle,
                    )
                  : Flexible(
                      fit: FlexFit.loose,
                      child: AppText(
                        textAlign: TextAlign.center,
                        text,
                        color: txtColor,
                        fontWeight: fontWeight ?? FontWeight.w700,
                        fontSize: AspectSize.scale(context, fSize ?? 16),
                        style: textStyle,
                      ),
                    ),
              if (icon != null && iconAlign == 'right') ...[
                Icon(
                  icon,
                  color: txtColor,
                  size: AspectSize.scale(context, fSize ?? 18),
                ),
              ],
            ],
          );
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: isLoading ? null : onPressed,
          child: Container(
            padding: padding ?? EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: buttonColor,
              gradient: buttonGradient,
              border: border,
              borderRadius: BorderRadius.circular(borderRadius),
              boxShadow: shadowAllowed
                  ? [
                      BoxShadow(
                        color: buttonColor.withValues(alpha: 0.18),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}
