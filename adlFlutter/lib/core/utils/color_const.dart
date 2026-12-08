// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// class AppColor {
//   static const Color white = Colors.white;
//   static const Color primary = Color(0xffec297b);
//   static const Color activeBlue = CupertinoColors.activeBlue;
//   static final  tealColor = Colors.tealAccent.withValues(alpha:.7);
//   static const Color bottomNavDarkBg= Color.fromRGBO(23, 22, 38, 1);
//   static const Color postTileBgDarkBlue= Color.fromRGBO(46, 46, 72, 1);
// }

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppColor {
  // ---------- Solid Colors ----------
  static const Color white = Colors.white;
  static const Color primary = Color(0xFFFF2D9A);
  static const Color activeBlue = CupertinoColors.activeBlue;
  static const Color bottomNavDarkBg = Color.fromRGBO(23, 22, 38, 1);
  static const Color postTileBgDarkBlue = Color.fromRGBO(46, 46, 72, 1);
  static const Color gold = Color(0xFFD4AF37);
  static const Color textOnWhite = Color(0xFF333333);

  static final Color tealColor = Color(0xFF209a8d);

  // ---------- Gradients ----------

  static const LinearGradient whiteGrayGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF), // pure white
      Color(0xFFF5F6F8), // ultra light gray
      Color(0xFFE9EDF2), // soft gray
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient whiteSoftGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF), // white highlight
      Color(0xFFFFF3D1), // soft champagne
      Color(0xFFFFE4A8), // light gold
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE7A3), Color(0xFFFFC857), Color(0xFFFFA000)],
    stops: [0.0, 0.5, 1.0],
  );
}
