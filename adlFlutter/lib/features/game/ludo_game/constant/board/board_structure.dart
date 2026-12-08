// ignore: unused_import
import 'package:flutter/material.dart';

import '../enum/enum.dart';
import 'board_cell.dart';
import 'board_config.dart';

/// Manages the Ludo board structure and coordinates
class BoardStructure {
  static const int boardSize = BoardConfig.boardSize;
  static const int totalCells = BoardConfig.totalCells;

  static const Map<HomeArea, int> startingPositions = {
    HomeArea.red: 202, // Start from home stop, then follow red movement track
    HomeArea.green:
        92, // Start from home stop, then follow green movement track
    HomeArea.blue: 134, // Start from home stop, then follow blue movement track
    HomeArea.yellow:
        24, // Start from home stop, then follow yellow movement track
  };
  static List<int> getHomePawnSlots(HomeArea area) {
    final areaCells = homeAreas[area]!;
    return [areaCells[5], areaCells[6], areaCells[9], areaCells[10]];
  }

  static const Map<HomeArea, Offset> startingOffsets = {
    HomeArea.red: Offset(-0.11, -0.11), // Red pawn थोड़ा दूर
    HomeArea.green: Offset(-0.10, -0.10), // Green pawn balanced
    HomeArea.blue: Offset(-0.12, -0.12), // Blue pawn थोड़ा और दूर
    HomeArea.yellow: Offset(-0.09, -0.09), // Yellow pawn पास
  };

  /// ⭐ All safe cells (star + starting stops)
  static List<int> get safeCells {
    return [...commonStops, ...homeStops.values];
  }

  /// Check if a position is safe
  static bool isSafeCell(int pos) {
    return safeCells.contains(pos);
  }

  // Home area coordinates for each player
  static const Map<HomeArea, List<int>> homeAreas = {
    HomeArea.red: [
      152,
      153,
      154,
      155,
      167,
      168,
      169,
      170,
      182,
      183,
      184,
      185,
      197,
      198,
      199,
      200,
    ],
    HomeArea.green: [
      17,
      18,
      19,
      20,
      32,
      33,
      34,
      35,
      47,
      48,
      49,
      50,
      62,
      63,
      64,
      65,
    ],
    HomeArea.blue: [
      161,
      162,
      163,
      164,
      176,
      177,
      178,
      179,
      191,
      192,
      193,
      194,
      206,
      207,
      208,
      209,
    ],
    HomeArea.yellow: [
      26,
      27,
      28,
      29,
      41,
      42,
      43,
      44,
      56,
      57,
      58,
      59,
      71,
      72,
      73,
      74,
    ],
  };
  static const Map<HomeArea, List<int>> homePaths = {
    HomeArea.red: [203, 188, 173, 158, 143],
    HomeArea.green: [107, 108, 109, 110, 111],
    HomeArea.blue: [119, 118, 117, 116, 115],
    HomeArea.yellow: [23, 38, 53, 68, 83],
  };

  // Home stop positions for each player
  static const Map<HomeArea, int> homeStops = {
    HomeArea.red: 202,
    HomeArea.green: 92,
    HomeArea.blue: 134,
    HomeArea.yellow: 24,
  };

  // Arrow points for each player - CORRECTED to match movement tracks
  static const Map<HomeArea, int> arrowPoints = {
    HomeArea.red: 202, // Same as home stop and starting position
    HomeArea.green: 92, // Same as home stop and starting position
    HomeArea.blue: 134, // Same as home stop and starting position
    HomeArea.yellow: 24, // Same as home stop and starting position
  };

  // Passing points for each player - points where pawns pass to complete the game
  static const Map<HomeArea, int> passingPoints = {
    HomeArea.red: 128, // Red passing point
    HomeArea.green: 112, // Green passing point
    HomeArea.yellow: 98, // Yellow passing point
    HomeArea.blue: 114, // Blue passing point
  };

  static bool isStartingPosition(int pos) {
    return startingPositions.values.contains(pos);
  }

  // Common stop positions - CORRECTED
  static const List<int> commonStops = [123, 37, 103, 189];

  // Movement track coordinates - CORRECTED and simplified
  static const List<int> movementTrack = [
    7,
    8,
    9,
    22,
    24,
    39,
    54,
    69,
    84,
    100,
    101,
    102,
    103,
    104,
    105,
    120,
    135,
    134,
    133,
    132,
    131,
    130,
    144,
    159,
    174,
    189,
    204,
    219,
    218,
    217,
    202,
    187,
    172,
    157,
    142,
    126,
    125,
    124,
    123,
    122,
    121,
    106,
    91,
    92,
    93,
    94,
    95,
    96,
    82,
    67,
    52,
    37,
    115,
    116,
    117,
    118,
    119,
    107,
    108,
    109,
    110,
    111,
  ];

  // CORRECTED movement tracks for each color - ensuring proper sequence and no duplicates
  static const List<int> redMovementTrack = [
    // 202, // Start from home stop
    187,
    172,
    157,
    142,
    126,
    125,
    124,
    123,
    122,
    121,
    106,
    91,
    92,
    93,
    94,
    95,
    96,
    82,
    67,
    52,
    37,
    22,
    7,
    8,
    9,
    24,
    39,
    54,
    69,
    84,
    100,
    101,
    102,
    103,
    104,
    105,
    120, 135, 134, 133, 132, 131, 130, 144, 159, 174, 189, 204, 219, 218,
    // End at 218, which connects to home path [143, 158, 173, 188, 203]
  ];

  static const List<int> greenMovementTrack = [
    // 92, // Start from home stop
    93,
    94,
    95,
    96,
    82,
    67,
    52,
    37,
    22,
    7,
    8,
    9,
    24,
    39,
    54,
    69,
    84,
    100,
    101,
    102,
    103,
    104,
    105,
    120,
    135,
    134,
    133,
    132,
    131,
    130,
    144,
    159,
    174,
    189,
    204,
    219,
    218, 217, 202, 187, 172, 157, 142, 126, 125, 124, 123, 122, 121, 106,
    // End at 106, which connects to home path [111, 110, 109, 108, 107]
  ];

  static const List<int> blueMovementTrack = [
    // 134, // Start from home stop
    133,
    132,
    131,
    130,
    144,
    159,
    174,
    189,
    204,
    219,
    218,
    217,
    202,
    187,
    172,
    157,
    142,
    126,
    125,
    124,
    123,
    122,
    121,
    106,
    91,
    92,
    93,
    94,
    95,
    96,
    82,
    67,
    52,
    37,
    22, 7, 8, 9, 24, 39, 54, 69, 84, 100, 101, 102, 103, 104, 105, 120,
    // End at 120, which connects to home path [119, 118, 117, 116, 115]
  ];

  static const List<int> yellowMovementTrack = [
    // 24, // Start from home stop
    39,
    54,
    69,
    84,
    100,
    101,
    102,
    103,
    104,
    105,
    120,
    135,
    134,
    133,
    132,
    131,
    130,
    144,
    159,
    174,
    189,
    204,
    219,
    218,
    217,
    202,
    187,
    172,
    157,
    142,
    126,
    125,
    124,
    123, 122, 121, 106, 91, 92, 93, 94, 95, 96, 82, 67, 52, 37, 22, 7, 8,
    // End at 8, which connects to home path [83, 68, 53, 38, 23]
  ];

  /// Get all board cells with their properties
  static List<BoardCell> getAllCells() {
    return List.generate(totalCells, (i) => _createCell(i + 1));
  }

  /// Create a cell at the given position
  static BoardCell _createCell(int pos) {
    for (final e in homeAreas.entries) {
      if (e.value.contains(pos)) {
        return BoardCell(
          position: pos,
          type: CellType.homeArea,
          homeArea: e.key,
        );
      }
    }

    for (final e in homePaths.entries) {
      if (e.value.contains(pos)) {
        return BoardCell(
          position: pos,
          type: CellType.homePath,
          homeArea: e.key,
        );
      }
    }

    if (homeStops.values.contains(pos)) {
      final area = homeStops.entries.firstWhere((e) => e.value == pos).key;
      return BoardCell(position: pos, type: CellType.homeStop, homeArea: area);
    }

    if (commonStops.contains(pos)) {
      return BoardCell(position: pos, type: CellType.commonStop);
    }

    if (movementTrack.contains(pos)) {
      return BoardCell(position: pos, type: CellType.movementPath);
    }

    return BoardCell(position: pos, type: CellType.empty);
  }

  /// Get home area coordinates for a specific player
  /// ---------- HELPERS (SAFE) ----------

  static List<int> getHomeArea(HomeArea area) => homeAreas[area] ?? [];

  static List<int> getMovementPath(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redMovementTrack;
      case HomeArea.green:
        return greenMovementTrack;
      case HomeArea.blue:
        return blueMovementTrack;
      case HomeArea.yellow:
        return yellowMovementTrack;
    }
  }

  static List<int> getHomePath(HomeArea area) => homePaths[area] ?? [];
  static bool isHomePathCell(HomeArea area, int pos) {
    return homePaths[area]!.contains(pos);
  }

  static int? getHomePathIndex(HomeArea area, int pos) {
    return homePaths[area]!.indexOf(pos);
  }

  static int? getStartingPosition(HomeArea area) => startingPositions[area];

  static int? getHomeStop(HomeArea area) => homeStops[area];

  static bool isInHomeArea(int pos, HomeArea area) =>
      homeAreas[area]?.contains(pos) ?? false;
}
