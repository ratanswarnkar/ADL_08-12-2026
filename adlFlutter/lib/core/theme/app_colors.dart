import 'package:flutter/material.dart';

enum AppColorOption { aurora, lagoon, sunset }

extension AppColorOptionX on AppColorOption {
  String get label {
    switch (this) {
      case AppColorOption.aurora:
        return 'Aurora Violet';
      case AppColorOption.lagoon:
        return 'Lagoon Teal';
      case AppColorOption.sunset:
        return 'Sunset Coral';
    }
  }

  Color get seedColor {
    switch (this) {
      case AppColorOption.aurora:
        return const Color(0xFF5A4AE3);
      case AppColorOption.lagoon:
        return const Color(0xFF0F9A8B);
      case AppColorOption.sunset:
        return const Color(0xFFE4572E);
    }
  }

  Color get accentColor {
    switch (this) {
      case AppColorOption.aurora:
        return const Color(0xFFE56399);
      case AppColorOption.lagoon:
        return const Color(0xFFF4C095);
      case AppColorOption.sunset:
        return const Color(0xFF2E86AB);
    }
  }
}

class AppColors {
  const AppColors._();

  static const neutral100 = Color(0xFFFFFFFF);
  static const neutral950 = Color(0xFF0F1115);

  static const positive = Color(0xFF2EBD85);
  static const warning = Color(0xFFFFB74D);
  static const critical = Color(0xFFF65164);

  static const textPrimary = Color(0xFF111518);
  static const textSecondary = Color(0xFF4B5563);
  static const textDisabled = Color(0xFF94A3B8);

  static const surface = Color(0xFFF8FAFC);
  static const surfaceVariant = Color(0xFFE2E8F0);
  static const surfaceEmphasis = Color(0xFFD0D7E2);

  static const primary = Color(0xFF7C3AED);
  static const secondary = Color(0xFFEF4444);
  static const gold = Color(0xFFFFD700);
  static const silver = Color(0xFFC0C0C0);
  static const bronze = Color(0xFFCD7F32);
  static const cardDark = Color(0xFF1E1535);
  static const cardBorder = Color(0xFF2D2050);
  static const textSecondaryy = Color(0xFFB0A8CC);
  static const ludo = Color(0xFF10B981);
  static const chess = Color(0xFF3B82F6);
}
