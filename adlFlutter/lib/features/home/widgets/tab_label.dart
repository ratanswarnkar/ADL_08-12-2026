import 'package:flutter/material.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';

class LabelTab extends StatelessWidget {
  const LabelTab({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.textStyle,
    required this.color,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final TextStyle? textStyle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColor.primary;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: AppText(
              label,
              style: textStyle?.copyWith(
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                fontSize: AspectSize.scale(context, isActive ? 18 : 14),
                color: isActive ? color : color.withValues(alpha:.6),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: isActive ? 30 : 0,
            decoration: BoxDecoration(
              color: isActive ? activeColor : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
