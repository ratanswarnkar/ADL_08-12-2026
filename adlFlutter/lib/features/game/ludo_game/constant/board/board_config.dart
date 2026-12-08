import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
// ignore: unused_import
import 'dart:math';

/// Configuration constants for the Ludo board
class BoardConfig {
  // Board dimensions
  static const int boardSize = 15;
  static const int totalCells = boardSize * boardSize;



  // Spacing and sizing
  static const double cellSpacing = 1.0;
  static const double boardPadding = 5.0;
  static const double boardBorderRadius = 20.0;



  // 🔥 PAWN CONFIGURATION - LUDO KING STYLE

  static const double pawnScaleFactor = 1.2; // Cell se 50% bada (adjust as needed: 1.3-1.7)
  static const double pawnBottomAnchor = 0.65; // Bottom point ka Y position (0.5 = center, 0.7 = neeche)
  static const double homePawnScale = 0.32; // Home section mein pawn size (relative to home section)
  static const double pawnStackOffset = 3.0;



  // Home section sizing ratios
  static const double homeSectionRatio = 2.52; // boardSize / homeSectionRatio
  static const double centerRectangleRatio = 6; // boardSize / centerRectangleRatio

  // Animation durations
  static const Duration boardAnimationDuration = Duration(milliseconds: 800);
  static const Duration cellAnimationDuration = Duration(milliseconds: 300);

  static const Duration pawnMoveAnimationDuration = Duration(milliseconds: 400); // Per step
  static const Duration pawnJumpAnimationDuration = Duration(milliseconds: 300);
  static const Duration pawnCaptureAnimationDuration = Duration(milliseconds: 500);

  // Board size constraints
  static const double minBoardSize = 300.0;
  static const double maxBoardSize = 600.0;
  static const double boardSizeMultiplier = 0.98; // 90% of screen dimension

  // Cell properties
  static const double cellBorderWidth = 0.2;
  static const double homeAreaOpacity = 0.3;
  static const double movementPathOpacity = 0.3;

  // Home area colors with opacity
  static const Map<String, double> homeAreaOpacities = {
    'red': 0.3,
    'green': 0.3,
    'blue': 0.3,
    'yellow': 0.3,
  };

  /// Calculate board size based on screen dimensions
  static double calculateBoardSize(double w, double h) {
    final minDimension = w < h ? w : h;
    return (minDimension * boardSizeMultiplier).clamp(minBoardSize, maxBoardSize);
  }


  /// Calculate pawn size for board cells (larger than cell)
  static double calculateBoardPawnSize(double cellSize) {
    return cellSize * pawnScaleFactor;
  }

  static Offset calculateBoardPawnOffset(double cellSize, double pawnSize) {
    // X: Center horizontally
    final xOffset = (cellSize - pawnSize) / 2;

    // Y: Position so bottom anchor is at desired point
    // pawnBottomAnchor = 0.5 means exact center
    // pawnBottomAnchor = 0.7 means bottom point is lower (more realistic)
    final yOffset = (cellSize - pawnSize) * pawnBottomAnchor;

    return Offset(xOffset, yOffset);
  }

  static Offset calculateHomePawnPosition(
      double homeSectionSize,
      Offset relativeOffset,
      double pawnSize,
      )
  {
    // Calculate base position from relative offset
    final baseX = homeSectionSize * relativeOffset.dx;
    final baseY = homeSectionSize * relativeOffset.dy;

    // Center the pawn at this position
    // Adjust by half pawn size to center anchor point
    return Offset(
      baseX - (pawnSize * 0.5),
      baseY - (pawnSize * 0.5),
    );
  }


  /// Calculate stacking offset for multiple pawns on same cell
  static Offset calculateStackOffset(int stackIndex) {
    return Offset(
      stackIndex * pawnStackOffset,
      stackIndex * pawnStackOffset,
    );
  }


  /// Calculate cell size based on board size
  static double calculateCellSize(double boardSize) {
    return (boardSize - (boardPadding * 2) - (cellSpacing * (BoardConfig.boardSize - 1))) / BoardConfig.boardSize;
  }

  /// Calculate home section size
  static double calculateHomeSectionSize(double boardSize) {
    return boardSize / homeSectionRatio;
  }

  /// Calculate center rectangle size
  static double calculateCenterRectangleSize(double boardSize) {
    return boardSize / centerRectangleRatio;
  }

  static const List<Offset> commonHomePawnOffsets = [
    Offset(0.23, 0.18), // top-left
    Offset(0.55, 0.18), // top-right
    Offset(0.23, 0.45), // bottom-left
    Offset(0.55, 0.45), // bottom-right
  ];


  static Offset getCellCenterOffset(int position, double cellSize) {
    final index = position - 1;
    final row = index ~/ boardSize;
    final col = index % boardSize;
    final step = cellSize + cellSpacing;

    return Offset(
      col * step + cellSize / 2+2,
      row * step + cellSize / 2-1,
    );
  }


///  single cell comes multiple pawn then position set
  static Offset getCellMultiPawnPositionSet({
    required int index,
    required int count,
    required double pawnSize,
  }) {
    final d = pawnSize * 0.2;

    if (count == 1) return Offset.zero;

    if (count == 2) {
      return Offset(index == 0 ? -d : d, 0);
    }

    if (count == 3) {
      if (index == 0) return Offset(-d, -d);
      if (index == 1) return Offset(d, -d);
      return Offset(0, d);
    }

    if (count == 4) {
      const grid = [
        Offset(-1, -1),
        Offset(1, -1),
        Offset(-1, 1),
        Offset(1, 1),
      ];
      final g = grid[index % 4];
      return Offset(g.dx * d, g.dy * d);
    }

    // 5–6 pawn → 2x3 grid
    if (count <= 6) {
      final cols = 3;
      final row = index ~/ cols;
      final col = index % cols;
      final dx = (col - 1) * d;
      final dy = (row - 0.5) * d;
      return Offset(dx, dy);
    }

    // 7+ pawn → compact line inside cell
    final spacing = pawnSize * 0.2;
    final start = -(spacing * (count - 1)) / 2;
    return Offset(start + (index * spacing), 0);
  }

  static Offset getPassingPawnOffset(int index, int count, double pawnSize) {
    if (count <= 1) return Offset.zero;
    // Linear arrangement for passing pawns
    const double spacing = 4.0;
    final start = -(spacing * (count - 1)) / 2;
    return Offset(start + (index * spacing), 0);
  }





  static Offset pawnFootAnchor(double pawnSize) {
    return Offset(
      pawnSize / 2,                 // X = center
      pawnSize * pawnBottomAnchor,  // Y = foot
    );
  }
  //

  static EdgeInsets getDicePadding({
    required double boardSize,
    required double shortestSide,
    required Alignment alignment,
  }) {
    double h;
    double v;

    if (shortestSide < 360) {
      h = boardSize * 0.04;
      v = boardSize * 0.2;
    } else if (shortestSide < 400) {
      h = boardSize * 0.05;
      v = boardSize * 0.27;
    } else {
      h = boardSize * 0.035;
      v = boardSize * 0.3;
    }

    if (alignment == Alignment.bottomLeft) {
      return EdgeInsets.only(left: h, bottom: v);
    } else if (alignment == Alignment.topLeft) {
      return EdgeInsets.only(left: h, top: v);
    } else if (alignment == Alignment.topRight) {
      return EdgeInsets.only(right: h, top: v);
    } else {
      return EdgeInsets.only(right: h, bottom: v);
    }
  }
}
