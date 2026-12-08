import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/color_const.dart';

class OnboardingProgressBar extends StatelessWidget {
  const OnboardingProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.activeColor,
    this.inactiveColor,
    this.height = 4,
    this.spacing = 6,
  }) : assert(
         currentStep >= 0 && totalSteps > 0,
         'currentStep must be >= 0 and totalSteps must be > 0',
       );

  final int currentStep;
  final int totalSteps;
  final Color? activeColor;
  final Color? inactiveColor;
  final double height;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color resolvedActive = activeColor ?? AppColor.primary;
    final Color resolvedInactive =
        inactiveColor ?? AppColor.primary.withValues(alpha: 0.3);

    return Row(
      children: List.generate(totalSteps, (index) {
        final bool isActive = index < currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: EdgeInsets.only(
              right: index == totalSteps - 1 ? 0 : spacing,
            ),
            height: height,
            decoration: BoxDecoration(
              color: isActive ? resolvedActive : resolvedInactive,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        );
      }),
    );
  }
}
