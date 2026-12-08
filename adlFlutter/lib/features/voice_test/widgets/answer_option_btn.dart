import 'package:flutter/material.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_text.dart';

class AnswerOptionButton extends StatelessWidget {
  const AnswerOptionButton({
    required this.option,
    required this.isSelected,
    required this.isCorrectMatch,
    required this.onTap,
  });

  final String option;
  final bool isSelected;
  final bool isCorrectMatch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    Color backgroundColor;

    if (isCorrectMatch) {
      borderColor = Colors.green;
      backgroundColor = Colors.green.withValues(alpha:0.2);
    } else if (isSelected) {
      borderColor = Colors.white;
      backgroundColor = Colors.white.withValues(alpha:0.1);
    } else {
      borderColor = Colors.white.withValues(alpha:0.3);
      backgroundColor = Colors.transparent;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: AppText(
                option,
                style: TextStyles.body(context).copyWith(
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isCorrectMatch) ...[
              Icon(Icons.check_circle, color: Colors.green, size: 24),
              AppSpacing.sizedBoxSm,
              AppText(
                'Match!',
                style: TextStyles.caption(
                  context,
                ).copyWith(color: Colors.green, fontWeight: FontWeight.w600),
              ),
            ] else if (isSelected) ...[
              Icon(Icons.radio_button_checked, color: Colors.white, size: 24),
            ],
          ],
        ),
      ),
    );
  }
}