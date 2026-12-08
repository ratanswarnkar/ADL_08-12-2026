import 'package:flutter/material.dart';

/// Calculates approximate seat positions for the voice party layout.
/// Matches LevelOneUserPlacement: host seats at top, then grid.
class SeatPositionCalculator {
  SeatPositionCalculator({
    required this.screenSize,
    required this.maxSeats,
  });

  final Size screenSize;
  final int maxSeats;

  int get _hostSeats {
    switch (maxSeats) {
      case 9:
        return 1;
      case 13:
        return 1;
      case 18:
      case 23:
        return 3;
      default:
        return 1;
    }
  }

  int get _gridColumns {
    switch (maxSeats) {
      case 9:
        return 4;
      case 13:
        return 4;
      case 18:
      case 23:
        return 5;
      default:
        return 5;
    }
  }

  /// Get center offset for a seat (1-indexed position).
  /// Returns Offset in screen coordinates.
  Offset getPositionForSeat(int seatPosition) {
    if (seatPosition < 1 || seatPosition > maxSeats) {
      return Offset(screenSize.width / 2, screenSize.height / 2);
    }
    final index = seatPosition - 1;
    final hostSeats = _hostSeats;
    final gridColumns = _gridColumns;

    const horizontalPadding = 16.0;
    const topPadding = 140.0; // Account for top bar + SafeArea
    const hostBottomPadding = 8.0;
    const cellSpacing = 4.0;

    final availableWidth = screenSize.width - horizontalPadding * 2;
    final cellWidth = (availableWidth - (gridColumns - 1) * cellSpacing) / gridColumns;
    final cellHeight = cellWidth / 0.8; // aspect ratio 0.8

    if (index < hostSeats) {
      // Host row - centered
      final hostRowWidth = hostSeats * (cellWidth * 0.85) + (hostSeats - 1) * 5;
      final startX = (screenSize.width - hostRowWidth) / 2 + (cellWidth * 0.85) / 2 + index * ((cellWidth * 0.85) + 5);
      final y = topPadding + (cellHeight * 0.85) / 2;
      return Offset(startX, y);
    }

    // Grid
    final gridIndex = index - hostSeats;
    final row = gridIndex ~/ gridColumns;
    final col = gridIndex % gridColumns;
    final x = horizontalPadding + col * (cellWidth + cellSpacing) + cellWidth / 2;
    final hostSectionHeight = hostSeats > 0 ? (cellHeight * 0.85) + hostBottomPadding : 0;
    final y = topPadding + hostSectionHeight + row * (cellHeight + cellSpacing) + cellHeight / 2;

    return Offset(x, y);
  }
}
