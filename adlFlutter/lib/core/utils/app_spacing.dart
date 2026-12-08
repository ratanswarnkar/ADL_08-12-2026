import 'package:flutter/material.dart';

import 'app_sizing.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  static SizedBox get sizedBoxXs => const SizedBox(height: xs, width: xs);
  static SizedBox get sizedBoxSm => const SizedBox(height: sm, width: sm);
  static SizedBox get sizedBoxMd => const SizedBox(height: md, width: md);
  static SizedBox get sizedBoxLg => const SizedBox(height: lg, width: lg);
  static SizedBox get sizedBoxXl => const SizedBox(height: xl, width: xl);
  static SizedBox get bottomNavSpace =>
      SizedBox(height: ScreenSize.height / 12, width: xl);
  static double bottomPad(BuildContext context) {
    return MediaQuery.of(context).padding.bottom+5;
  }

  static double topPad(BuildContext context) {
    return MediaQuery.of(context).padding.top + 2;
  }
}
