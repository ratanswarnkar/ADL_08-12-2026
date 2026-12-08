import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/assets_const.dart';

import '../../../res/const_text.dart';

/// Default Ludo entry tiers when API list is empty or partial.
const List<int> kLudoDefaultEntryAmounts = [0, 50, 100, 200, 500, 1000, 5000];

/// Short text label for stats / summaries.
String ludoPackageShortLabel(int amount) {
  if (amount <= 0) return 'FREE';
  return '$amount';
}

/// Chip label: FREE or diamond icon + amount.
class LudoPackageChipLabel extends StatelessWidget {
  const LudoPackageChipLabel({
    super.key,
    required this.amount,
    this.textColor = Colors.white70,
    this.selected = false,
    this.iconScale = 5,
    this.fontSize = 13,
  });

  final int amount;
  final Color textColor;
  final bool selected;
  final double iconScale;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (amount <= 0) {
      return ConstText(
        text: 'FREE',
        color: selected ? Colors.black : textColor,
        fontWeight: FontWeight.w700,
        fontSize: fontSize,
      );
    }

    final color = selected ? Colors.black : textColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          width: 20,
          height: 20,
          Graphics.diamondIcon,
          scale: iconScale,
          // color: selected ? Colors.black87 : null,
          // colorBlendMode: selected ? BlendMode.srcIn : null,
        ),
        const SizedBox(width: 10),
        ConstText(
          text: '$amount',
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
        ),
      ],
    );
  }
}

/// Entry row for lobby / matchmaking tables.
class LudoPackageEntryLabel extends StatelessWidget {
  const LudoPackageEntryLabel({
    super.key,
    required this.amount,
    this.fontSize = 13,
    this.color = const Color(0xFFFFD700),
  });

  final int amount;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (amount <= 0) {
      return ConstText(
        text: 'Free',
        color: color,
        fontWeight: FontWeight.w800,
        fontSize: fontSize,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(Graphics.diamondIcon, scale: 5),
        const SizedBox(width: 4),
        ConstText(
          text: '$amount',
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: fontSize,
        ),
      ],
    );
  }
}
