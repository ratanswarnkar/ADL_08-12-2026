import 'package:flutter/material.dart';

import '../enum/enum.dart';

enum BoardThemeType { classic, modern, colorful, wooden, neon }

class AssetTheme {
  final String name;
  final String description;

  // Home assets
  final String redHome;
  final String greenHome;
  final String blueHome;
  final String yellowHome;
  final String centerRectangle;

  // Arrows
  final String redArrow;
  final String greenArrow;
  final String blueArrow;
  final String yellowArrow;

  // Paths
  final String redPath;
  final String greenPath;
  final String bluePath;
  final String yellowPath;

  // Stops
  final String commonStop;
  final String redHomeStop;
  final String greenHomeStop;
  final String blueHomeStop;
  final String yellowHomeStop;

  // 🔥 PAWNS
  final String redPawn;
  final String greenPawn;
  final String bluePawn;
  final String yellowPawn;
  // Piece
  final String pieceBackground;

  // Colors
  final Color backgroundColor;
  final Color boardBorderColor;
  final Color pathColor;
  final Color homeAreaColor;
  final Color centerColor;
  final List<Color> playerColors;

  final bool useGradients;
  final List<Color>? gradientColors;

  const AssetTheme({
    required this.name,
    required this.description,
    required this.redHome,
    required this.greenHome,
    required this.blueHome,
    required this.yellowHome,
    required this.centerRectangle,
    required this.redArrow,
    required this.greenArrow,
    required this.blueArrow,
    required this.yellowArrow,
    required this.redPath,
    required this.greenPath,
    required this.bluePath,
    required this.yellowPath,
    required this.commonStop,
    required this.redHomeStop,
    required this.greenHomeStop,
    required this.blueHomeStop,
    required this.yellowHomeStop,

    // 🔥 new
    required this.redPawn,
    required this.greenPawn,
    required this.bluePawn,
    required this.yellowPawn,
    required this.pieceBackground,
    required this.backgroundColor,
    required this.boardBorderColor,
    required this.pathColor,
    required this.homeAreaColor,
    required this.centerColor,
    required this.playerColors,
    this.useGradients = false,
    this.gradientColors,
  });

  // ---------- HELPERS ----------

  String getHomeImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redHome;
      case HomeArea.green:
        return greenHome;
      case HomeArea.blue:
        return blueHome;
      case HomeArea.yellow:
        return yellowHome;
    }
  }

  String getArrowImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redArrow;
      case HomeArea.green:
        return greenArrow;
      case HomeArea.blue:
        return blueArrow;
      case HomeArea.yellow:
        return yellowArrow;
    }
  }

  String getPathImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redPath;
      case HomeArea.green:
        return greenPath;
      case HomeArea.blue:
        return bluePath;
      case HomeArea.yellow:
        return yellowPath;
    }
  }

  String getPawnImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redPawn;
      case HomeArea.green:
        return greenPawn;
      case HomeArea.blue:
        return bluePawn;
      case HomeArea.yellow:
        return yellowPawn;
    }
  }

  String homeStop(HomeArea a) => a == HomeArea.red
      ? redHomeStop
      : a == HomeArea.green
      ? greenHomeStop
      : a == HomeArea.blue
      ? blueHomeStop
      : yellowHomeStop;
}

class AssetThemes {
  /// 🟤 CLASSIC
  static const AssetTheme classic = AssetTheme(
    name: 'Classic',
    description: 'Traditional Ludo board',

    // HOMES
    redHome: 'assets/ludo/imagess/homes/red_home.png',
    greenHome: 'assets/ludo/imagess/homes/green_home.png',
    blueHome: 'assets/ludo/imagess/homes/blue_home.png',
    yellowHome: 'assets/ludo/imagess/homes/yellow_home.png',

    // CENTER
    centerRectangle: 'assets/ludo/imagess/homes/center_rectangle.png',

    // ARROWS
    redArrow: 'assets/ludo/imagess/arrows/red.png',
    greenArrow: 'assets/ludo/imagess/arrows/green.png',
    blueArrow: 'assets/ludo/imagess/arrows/blue.png',
    yellowArrow: 'assets/ludo/imagess/arrows/yellow.png',

    // PATH
    redPath: 'assets/ludo/imagess/path/red_1.png',
    greenPath: 'assets/ludo/imagess/path/green_1.png',
    bluePath: 'assets/ludo/imagess/path/blue_1.png',
    yellowPath: 'assets/ludo/imagess/path/yellow_1.png',

    // STOPS
    commonStop: 'assets/ludo/imagess/stops/common.png',
    redHomeStop: 'assets/ludo/imagess/stops/red_home_stop_1.png',
    greenHomeStop: 'assets/ludo/imagess/stops/green_home_stop_1.png',
    blueHomeStop: 'assets/ludo/imagess/stops/blue_home_stop_1.png',
    yellowHomeStop: 'assets/ludo/imagess/stops/yellow_home_stop_1.png',

    // PAWNS
    redPawn: 'assets/ludo/imagess/pawns/red_pawn.png',
    greenPawn: 'assets/ludo/imagess/pawns/green_pawn.png',
    bluePawn: 'assets/ludo/imagess/pawns/blue_pawn.png',
    yellowPawn: 'assets/ludo/imagess/pawns/yellow_pawn.png',

    pieceBackground: 'assets/images/path/white_piece.png',

    backgroundColor: Color(0xFFF5F5DC),
    boardBorderColor: Color(0xFF8B4513),
    pathColor: Colors.white,
    homeAreaColor: Color(0xFFE6E6FA),
    centerColor: Color(0xFFDDA0DD),
    playerColors: [Colors.red, Colors.green, Colors.blue, Colors.yellow],
  );

  /// 🌈 COLORFUL
  static const AssetTheme colorful = AssetTheme(
    name: 'Colorful',
    description: 'Bright & playful board',

    redHome: 'assets/ludo/imagess/homes/red_home_1.png',
    greenHome: 'assets/ludo/imagess/homes/green_home_1.png',
    blueHome: 'assets/ludo/imagess/homes/blue_home_1.png',
    yellowHome: 'assets/ludo/imagess/homes/yellow_home_1.png',

    centerRectangle: 'assets/ludo/imagess/homes/center_rectangle.png',

    redArrow: 'assets/ludo/imagess/arrows/red_1_arr.png',
    greenArrow: 'assets/ludo/imagess/arrows/green_1_arr.png',
    blueArrow: 'assets/ludo/imagess/arrows/blue_1_arr.png',
    yellowArrow: 'assets/ludo/imagess/arrows/yellow_1_arr.png',

    redPath: 'assets/ludo/imagess/path/red_1.png',
    greenPath: 'assets/ludo/imagess/path/green_1.png',
    bluePath: 'assets/ludo/imagess/path/blue_1.png',
    yellowPath: 'assets/ludo/imagess/path/yellow_1.png',

    commonStop: 'assets/ludo/imagess/stops/common_stop_1.png',
    redHomeStop: 'assets/ludo/imagess/stops/red_home_stop_1.png',
    greenHomeStop: 'assets/ludo/imagess/stops/green_home_stop_1.png',
    blueHomeStop: 'assets/ludo/imagess/stops/blue_home_stop_1.png',
    yellowHomeStop: 'assets/ludo/imagess/stops/yellow_home_stop_1.png',

    redPawn: 'assets/ludo/imagess/pawns/pawn_red.png',
    greenPawn: 'assets/ludo/imagess/pawns/pawn_green.png',
    bluePawn: 'assets/ludo/imagess/pawns/pawn_blue.png',
    yellowPawn: 'assets/ludo/imagess/pawns/pawn_yellow.png',

    pieceBackground: 'assets/ludo/imagess/path/white_piece_1.png',

    backgroundColor: Color(0xFFFFF8DC),
    boardBorderColor: Colors.pink,
    pathColor: Colors.white,
    homeAreaColor: Colors.cyanAccent,
    centerColor: Colors.pinkAccent,
    playerColors: [
      Colors.pink,
      Colors.greenAccent,
      Colors.blueAccent,
      Colors.amber,
    ],
  );

  /// 🪵 WOODEN
  /// 🪵 WOODEN
  static const AssetTheme wooden = AssetTheme(
    name: 'Wooden',
    description: 'Premium wooden style',

    redHome: 'assets/ludo/imagess/homes/red_home.png',
    greenHome: 'assets/ludo/imagess/homes/green_home.png',
    blueHome: 'assets/ludo/imagess/homes/blue_home.png',
    yellowHome: 'assets/ludo/imagess/homes/yellow_home.png',

    centerRectangle: 'assets/ludo/imagess/boards/classic_board.jpg',

    redArrow: 'assets/ludo/imagess/arrows/red.png',
    greenArrow: 'assets/ludo/imagess/arrows/green.png',
    blueArrow: 'assets/ludo/imagess/arrows/blue.png',
    yellowArrow: 'assets/ludo/imagess/arrows/yellow.png',

    redPath: 'assets/ludo/imagess/path/red_1.png',
    greenPath: 'assets/ludo/imagess/path/green_1.png',
    bluePath: 'assets/ludo/imagess/path/blue_1.png',
    yellowPath: 'assets/ludo/imagess/path/yellow_1.png',

    commonStop: 'assets/ludo/imagess/stops/common.png',
    redHomeStop: 'assets/ludo/imagess/stops/red_home_stop_1.png',
    greenHomeStop: 'assets/ludo/imagess/stops/green_home_stop_1.png',
    blueHomeStop: 'assets/ludo/imagess/stops/blue_home_stop_1.png',
    yellowHomeStop: 'assets/ludo/imagess/stops/yellow_home_stop_1.png',

    redPawn: 'assets/ludo/imagess/pawns/pawn_red.png',
    greenPawn: 'assets/ludo/imagess/pawns/pawn_green.png',
    bluePawn: 'assets/ludo/imagess/pawns/pawn_blue.png',
    yellowPawn: 'assets/ludo/imagess/pawns/pawn_yellow.png',

    pieceBackground: 'assets/images/path/white_piece.png',

    backgroundColor: Color(0xFFDEB887),
    boardBorderColor: Color(0xFF8B4513),
    pathColor: Color(0xFFF5DEB3),
    homeAreaColor: Color(0xFFD2B48C),
    centerColor: Color(0xFFCD853F),
    playerColors: [
      Color(0xFFCD5C5C),
      Color(0xFF6B8E23),
      Color(0xFF4682B4),
      Color(0xFFDAA520),
    ],
  );
  static List<AssetTheme> all() => [classic, colorful, wooden];
}
