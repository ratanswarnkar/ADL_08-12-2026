import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../generated/assets.dart';
import '../board/board_structure.dart';
import '../enum/enum.dart';
import '../model/piece.dart';
import '../model/player.dart';

/// Game Helper - Contains all utility and helper functions
/// This keeps the GameProvider clean and focused on state management
class GameHelper {
  // ==================== CONSTANTS ====================

  static const int POSITION_HOME = -1;
  static const int POSITION_FINISHED = -2;
  static const int DICE_VALUE_TO_START = 6;
  static const int MAX_CONSECUTIVE_SIXES = 3;
  static const int MIN_PLAYERS = 2;
  static const int MAX_PLAYERS = 4;
  static const int PIECES_PER_PLAYER = 4;

  /// Sixes are paced per player: roughly one every [MIN_ROLLS_BETWEEN_SIX]–
  /// [MAX_ROLLS_BETWEEN_SIX] of that player's own rolls (feels random, keeps
  /// pawns leaving home without one player flooding sixes).
  static const int MIN_ROLLS_BETWEEN_SIX = 3;
  static const int MAX_ROLLS_BETWEEN_SIX = 5;

  /// Mutable per-player cadence used only for that player's local rolls.
  static int pickNextSixGap(Random random) {
    return MIN_ROLLS_BETWEEN_SIX +
        random.nextInt(MAX_ROLLS_BETWEEN_SIX - MIN_ROLLS_BETWEEN_SIX + 1);
  }

  /// Cadenced dice for one player. Tracks only that player's rolls.
  ///
  /// - No 6 until at least [MIN_ROLLS_BETWEEN_SIX] rolls since the last 6
  /// - Guaranteed 6 by [MAX_ROLLS_BETWEEN_SIX] (or when [rollsSinceLastSix]
  ///   reaches [nextSixIn])
  /// - Small early chance on roll 3–4 so it does not feel scripted
  ///
  /// [rollsSinceLastSix] / [nextSixIn] are updated in place via the callbacks.
  /// When [allowSix] is false (e.g. consecutive-six rule), returns 1–5 but still
  /// advances the cadence so the player is not starved afterward.
  static int rollCadencedDiceForUser(
    Random random, {
    required int rollsSinceLastSix,
    required int nextSixIn,
    required void Function(int rollsSince, int nextSixIn) onCadenceUpdated,
    bool allowSix = true,
  }) {
    final since = rollsSinceLastSix + 1;
    var gap = nextSixIn;
    if (gap < MIN_ROLLS_BETWEEN_SIX || gap > MAX_ROLLS_BETWEEN_SIX) {
      gap = pickNextSixGap(random);
    }

    late final int value;
    if (!allowSix) {
      value = random.nextInt(5) + 1;
      onCadenceUpdated(since, gap);
      return value;
    }

    final due = since >= gap;
    if (due || since >= MAX_ROLLS_BETWEEN_SIX) {
      value = DICE_VALUE_TO_START;
    } else if (since >= MIN_ROLLS_BETWEEN_SIX) {
      // Roll 3 or 4 before the scheduled gap — chance to hit early
      final earlyChance = since == 3 ? 0.28 : 0.45;
      value = random.nextDouble() < earlyChance
          ? DICE_VALUE_TO_START
          : random.nextInt(5) + 1;
    } else {
      // Rolls 1–2 after a six (or game start): never a six
      value = random.nextInt(5) + 1;
    }

    if (value == DICE_VALUE_TO_START) {
      onCadenceUpdated(0, pickNextSixGap(random));
    } else {
      onCadenceUpdated(since, gap);
    }
    return value;
  }

  /// @deprecated Prefer [rollCadencedDiceForUser].
  static int rollWeightedDice(Random random, {bool allowSix = true}) {
    var since = 0;
    var gap = pickNextSixGap(random);
    return rollCadencedDiceForUser(
      random,
      rollsSinceLastSix: since,
      nextSixIn: gap,
      allowSix: allowSix,
      onCadenceUpdated: (s, g) {
        since = s;
        gap = g;
      },
    );
  }

  // ==================== VALIDATION ====================

  /// Check if player count is valid (2-4 players)
  static bool isValidPlayerCount(int count) {
    return count >= MIN_PLAYERS && count <= MAX_PLAYERS;
  }

  /// Check if a piece can move with given dice value
  static bool canPieceMove({
    required Piece piece,
    required int diceValue,
    required PlayerColor playerColor,
  }) {
    if (!piece.canMove) return false;

    final area = homeAreaFromColor(playerColor);

    // Piece is at home - needs 6 to start
    if (piece.isHome) {
      return diceValue == DICE_VALUE_TO_START;
    }

    // Piece is on board - check if valid move exists
    final newPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: diceValue,
    );

    // Invalid move (overshoot or error)
    return newPos != piece.position;
  }

  /// Check if any piece of the player can move
  static bool hasAnyValidMove({
    required List<Piece> pieces,
    required int diceValue,
    required PlayerColor playerColor,
  }) {
    for (final piece in pieces) {
      if (canPieceMove(
        piece: piece,
        diceValue: diceValue,
        playerColor: playerColor,
      )) {
        return true;
      }
    }
    return false;
  }

  /// Check if player has won (all pieces completed)
  static bool hasPlayerWon(Player player) {
    return player.hasWon;
  }

  // ==================== POSITION HELPERS ====================

  /// Check if position is a finished position
  static bool isFinishedPosition(int position) {
    return position == POSITION_FINISHED;
  }

  /// Check if position is safe (cannot be killed)
  static bool isSafePosition(int position) {
    if (position == POSITION_HOME || position == POSITION_FINISHED) return true;

    // Common stops (star squares)
    if (BoardStructure.commonStops.contains(position)) return true;

    // Starting positions
    if (BoardStructure.isStartingPosition(position)) return true;

    // Home path cells (safe from opponents)
    for (final area in HomeArea.values) {
      if (BoardStructure.getHomePath(area).contains(position)) return true;
    }

    return false;
  }

  // ══════════════════════════════════════════════════════════
  // 🔥 BLOCK CHECK
  // ══════════════════════════════════════════════════════════

  /// Returns true if ANY opponent has a block (2+ pawns) at position
  static bool hasOpponentBlockAt({
    required int position,
    required Player currentPlayer,
    required List<Player> allPlayers,
  }) {
    for (final player in allPlayers) {
      if (player.id == currentPlayer.id) continue;

      int count = 0;
      for (final piece in player.pieces) {
        if (piece.position == position && piece.isOnBoard) {
          count++;
          if (count >= 2) {
            return true; // 🔥 BLOCK FOUND
          }
        }
      }
    }
    return false;
  }

  // ==================== PIECE HELPERS ====================

  /// Get all pieces at a specific position
  static List<Piece> getPiecesAtPosition({
    required int position,
    required List<Player> players,
    bool includeCompleted = false,
  }) {
    final pieces = <Piece>[];
    for (final player in players) {
      for (final piece in player.pieces) {
        if (includeCompleted || !piece.isCompleted) {
          if (piece.position == position) {
            pieces.add(piece);
          }
        }
      }
    }
    return pieces;
  }

  /// Get opponent pieces at a position (excluding current player)
  static List<Piece> getOpponentPiecesAtPosition({
    required int position,
    required Player currentPlayer,
    required List<Player> allPlayers,
  }) {
    final pieces = <Piece>[];

    for (final player in allPlayers) {
      // Skip current player
      if (player.id == currentPlayer.id) continue;

      for (final piece in player.pieces) {
        if (piece.position == position && !piece.isHome && !piece.isCompleted) {
          pieces.add(piece);
        }
      }
    }

    return pieces;
  }

  /// Find player by ID (important for online)
  static Player? findPlayerById({
    required String playerId,
    required List<Player> players,
  }) {
    try {
      return players.firstWhere((p) => p.id == playerId);
    } catch (e) {
      return null;
    }
  }

  /// Find player index by ID
  static int? findPlayerIndexById({
    required String playerId,
    required List<Player> players,
  }) {
    for (int i = 0; i < players.length; i++) {
      if (players[i].id == playerId) return i;
    }
    return null;
  }

  /// Find piece by ID (important for online sync)
  static Piece? findPieceById({
    required String pieceId,
    required List<Player> players,
  }) {
    for (final player in players) {
      for (final piece in player.pieces) {
        if (piece.id == pieceId) return piece;
      }
    }
    return null;
  }

  /// Find player index by piece ID
  static int? findPlayerIndexByPieceId({
    required String pieceId,
    required List<Player> players,
  }) {
    for (int i = 0; i < players.length; i++) {
      if (players[i].pieces.any((p) => p.id == pieceId)) {
        return i;
      }
    }
    return null;
  }

  /// Find piece index in player's pieces
  static int? findPieceIndexById({
    required String pieceId,
    required Player player,
  }) {
    for (int i = 0; i < player.pieces.length; i++) {
      if (player.pieces[i].id == pieceId) return i;
    }
    return null;
  }

  /// Find player index by piece
  static int? findPlayerIndexByPiece({
    required Piece piece,
    required List<Player> players,
  }) {
    for (int i = 0; i < players.length; i++) {
      if (players[i].pieces.any((p) => p.id == piece.id)) {
        return i;
      }
    }
    return null;
  }

  /// Find piece in player's pieces
  static int? findPieceIndex({required Piece piece, required Player player}) {
    for (int i = 0; i < player.pieces.length; i++) {
      if (player.pieces[i].id == piece.id) {
        return i;
      }
    }
    return null;
  }

  String pawnImage(PlayerColor c) {
    switch (c) {
      case PlayerColor.red:
        return "assets/ludo/imagess/pawns/red_pawn.png";
      case PlayerColor.green:
        return "assets/ludo/imagess/pawns/green_pawn.png";
      case PlayerColor.blue:
        return "assets/ludo/imagess/pawns/blue_pawn.png";
      case PlayerColor.yellow:
        return "assets/ludo/imagess/pawns/yellow_pawn.png";
    }
  }

  // ══════════════════════════════════════════════════════════
  // COLOR CONVERSION
  // ══════════════════════════════════════════════════════════

  static HomeArea homeAreaFromColor(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return HomeArea.red;
      case PlayerColor.green:
        return HomeArea.green;
      case PlayerColor.blue:
        return HomeArea.blue;
      case PlayerColor.yellow:
        return HomeArea.yellow;
    }
  }

  /// Convert HomeArea to PlayerColor
  static PlayerColor colorFromHomeArea(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return PlayerColor.red;
      case HomeArea.green:
        return PlayerColor.green;
      case HomeArea.blue:
        return PlayerColor.blue;
      case HomeArea.yellow:
        return PlayerColor.yellow;
    }
  }

  static Color uiColorFromPlayerColor(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return const Color(0xFFE53935);
      case PlayerColor.green:
        return const Color(0xFF43A047);
      case PlayerColor.yellow:
        return const Color(0xFFFDD835);
      case PlayerColor.blue:
        return const Color(0xFF1E88E5);
    }
  }

  // ---------------- OPPOSITE COLORS ----------------
  static const Map<PlayerColor, PlayerColor> oppositeColor = {
    PlayerColor.red: PlayerColor.yellow,
    PlayerColor.yellow: PlayerColor.red,
    PlayerColor.green: PlayerColor.blue,
    PlayerColor.blue: PlayerColor.green,
  };

  // ---------------- 2 PLAYER PAIRS ----------------
  static const List<List<PlayerColor>> twoPlayerPairs = [
    [PlayerColor.red, PlayerColor.yellow],
    [PlayerColor.green, PlayerColor.blue],
  ];

  // ---------------- 3 PLAYER DEFAULT ----------------
  static const List<PlayerColor> defaultThreePlayers = [
    PlayerColor.blue,
    PlayerColor.red,
    PlayerColor.green,
  ];

  // ---------------- UI HELPERS ----------------
  static String colorName(PlayerColor c) => c.name.toUpperCase();

  static double getBoardRotationAngle(PlayerColor? localColor) {
    switch (localColor) {
      case PlayerColor.red:
        return 0.0;
      case PlayerColor.blue:
        return pi / 2; // 90°
      case PlayerColor.yellow:
        return pi; // 180°
      case PlayerColor.green:
        return 3 * pi / 2; // 270°
      default:
        return 0.0;
    }
  }

  static double getPawnCounterRotationAngle(PlayerColor? localColor) {
    return -getBoardRotationAngle(localColor);
  }

  static Alignment rotateCW(Alignment a) {
    if (a == Alignment.bottomLeft) return Alignment.topLeft;
    if (a == Alignment.topLeft) return Alignment.topRight;
    if (a == Alignment.topRight) return Alignment.bottomRight;
    if (a == Alignment.bottomRight) return Alignment.bottomLeft;
    return a;
  }

  static Alignment getRotatedAlignment(
    PlayerColor color,
    PlayerColor? localColor,
  ) {
    const original = {
      PlayerColor.red: Alignment.bottomLeft,
      PlayerColor.green: Alignment.topLeft,
      PlayerColor.yellow: Alignment.topRight,
      PlayerColor.blue: Alignment.bottomRight,
    };

    int steps = switch (localColor) {
      PlayerColor.red => 0,
      PlayerColor.blue => 1,
      PlayerColor.yellow => 2,
      PlayerColor.green => 3,
      _ => 0,
    };

    Alignment a = original[color]!;

    for (int i = 0; i < steps; i++) {
      a = rotateCW(a);
    }

    return a;
  }

  static String getPlayerName(player) {
    return player.isLocalPlayer ? 'You' : player.name;
  }

  static int safeDiceValue(int value) {
    return value <= 0 ? 1 : value;
  }

  // ==================== GAME STATE HELPERS ====================

  /// Calculate game progress (0.0 to 1.0)
  static double calculateGameProgress(List<Player> players) {
    if (players.isEmpty) return 0.0;

    final totalPieces = players.length * PIECES_PER_PLAYER;
    final completedPieces = players
        .map((p) => p.completedPieces.length)
        .fold(0, (sum, count) => sum + count);

    return completedPieces / totalPieces;
  }

  /// Get player rankings by completed pieces
  static List<Player> getPlayerRankings(List<Player> players) {
    final sorted = [...players];
    sorted.sort(
      (a, b) => b.completedPieces.length.compareTo(a.completedPieces.length),
    );
    return sorted;
  }

  // ==================== MOVEMENT HELPERS ====================

  /// Check if piece will finish on this move
  static bool willFinishOnMove({
    required Piece piece,
    required int diceValue,
    required PlayerColor playerColor,
  }) {
    if (piece.isHome || piece.isCompleted) return false;

    final area = homeAreaFromColor(playerColor);
    final newPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: diceValue,
    );

    return newPos == POSITION_FINISHED;
  }
}

/// Handles all movement calculations
class MovementHelper {
  static int calculateNextPosition({
    required HomeArea area,
    required int currentPos,
    required int dice,
  }) {
    final movementPath = BoardStructure.getMovementPath(area);
    final homePath = BoardStructure.getHomePath(area);
    final startPos = BoardStructure.getStartingPosition(area);
    final passingCell = BoardStructure.passingPoints[area]!;

    // ================= START =================

    /// HOME → START
    if (currentPos == GameHelper.POSITION_HOME) {
      return dice == GameHelper.DICE_VALUE_TO_START ? startPos! : currentPos;
    }

    /// START
    if (currentPos == startPos) {
      final i = dice - 1;
      return i < movementPath.length ? movementPath[i] : currentPos;
    }

    /// 🔹 On MOVEMENT PATH
    if (movementPath.contains(currentPos)) {
      final index = movementPath.indexOf(currentPos);
      final nextIndex = index + dice;

      // Normal movement
      if (nextIndex < movementPath.length) {
        return movementPath[nextIndex];
      }

      // Enter home path
      final overflow = nextIndex - movementPath.length;
      if (overflow == 0) {
        return homePath.isNotEmpty ? homePath[0] : currentPos;
      }
      if (overflow < homePath.length) {
        return homePath[overflow];
      }

      // 🔥 EXACT PASS → PASSING CELL (VISIBLE)
      if (overflow == homePath.length) {
        return GameHelper.POSITION_FINISHED;
      }

      return currentPos; // overshoot ❌
    }

    /// 🔹 On HOME PATH
    if (homePath.contains(currentPos)) {
      final index = homePath.indexOf(currentPos);
      final nextIndex = index + dice;

      if (nextIndex < homePath.length) {
        return homePath[nextIndex];
      }

      // 🔥 EXACT PASS → PASSING CELL
      if (nextIndex == homePath.length) {
        return GameHelper.POSITION_FINISHED;
      }

      return currentPos;
    }

    /// 🔹 FROM PASSING CELL → FINISH
    if (currentPos == passingCell) {
      return GameHelper.POSITION_FINISHED;
    }

    return currentPos;
  }

  static List<int> getReversePathToStart({
    required HomeArea area,
    required int currentPos,
  }) {
    final movementPath = BoardStructure.getMovementPath(area);
    final startPos = BoardStructure.getStartingPosition(area);

    if (currentPos == startPos) return [];

    final index = movementPath.indexOf(currentPos);

    if (index != -1) {
      return movementPath.sublist(0, index + 1).reversed.toList();
    }

    return [];
  }
}

/// Handles kill/capture logic
class KillHelper {
  /// Check if a piece can be killed at a position
  static bool canKillAtPosition({
    required int position,
    required Player currentPlayer,
    required List<Player> allPlayers,
  }) {
    // Cannot kill on safe squares
    if (GameHelper.isSafePosition(position)) return false;

    // Check if any opponent piece exists at position
    final opponentPieces = GameHelper.getOpponentPiecesAtPosition(
      position: position,
      currentPlayer: currentPlayer,
      allPlayers: allPlayers,
    );

    if (opponentPieces.isEmpty) return false;

    final colorCount = <PlayerColor, int>{};
    for (final p in opponentPieces) {
      colorCount[p.color] = (colorCount[p.color] ?? 0) + 1;
    }

    for (final count in colorCount.values) {
      if (count >= 2) return false; // Block
    }

    return true;
  }

  /// Get the piece that should be killed at a position
  static Piece? getPieceToKill({
    required int position,
    required Player currentPlayer,
    required List<Player> allPlayers,
  }) {
    if (!canKillAtPosition(
      position: position,
      currentPlayer: currentPlayer,
      allPlayers: allPlayers,
    )) {
      return null;
    }

    final opponentPieces = GameHelper.getOpponentPiecesAtPosition(
      position: position,
      currentPlayer: currentPlayer,
      allPlayers: allPlayers,
    );

    // Return first opponent piece (only kill one at a time)
    return opponentPieces.isNotEmpty ? opponentPieces.first : null;
  }

  /// Check if a piece is at risk of being killed
  static bool isPieceAtRisk({
    required Piece piece,
    required Player currentPlayer,
    required List<Player> allPlayers,
  }) {
    if (piece.isHome || piece.isCompleted) return false;
    if (GameHelper.isSafePosition(piece.position)) return false;

    // Check if any opponent is close enough to kill
    for (final player in allPlayers) {
      if (player.id == currentPlayer.id) continue;

      for (final opponentPiece in player.pieces) {
        if (opponentPiece.isHome || opponentPiece.isCompleted) continue;

        // Simple proximity check (within 6 moves)
        final distance = (opponentPiece.position - piece.position).abs();
        if (distance > 0 && distance <= 6) {
          return true;
        }
      }
    }

    return false;
  }
}

class OnlineGameSerializer {
  static Map<String, dynamic> createGameStateSnapshot({
    required List<Player> players,
    required int currentPlayerIndex,
    required int diceValue,
    required String phase,
    String? winnerId,
  }) {
    return {
      'players': players.map((p) => playerToMap(p)).toList(),
      'currentPlayerIndex': currentPlayerIndex,
      'diceValue': diceValue,
      'phase': phase,
      'winnerId': winnerId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static Map<String, dynamic> playerToMap(Player player) {
    return {
      'id': player.id,
      'name': player.name,
      'color': player.color.name,
      'type': player.type.name,
      'pieces': player.pieces.map(pieceToMap).toList(),
      'score': player.score,
    };
  }

  static Map<String, dynamic> pieceToMap(Piece piece) {
    return {
      'id': piece.id,
      'playerId': piece.playerId,
      'color': piece.color.name,
      'position': piece.position,
      'isCompleted': piece.isCompleted,
    };
  }

  static Player playerFromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      name: map['name'],
      color: PlayerColor.values.firstWhere((e) => e.name == map['color']),
      type: PlayerType.values.firstWhere((e) => e.name == map['type']),
      isLocalPlayer: false,
      pieces: (map['pieces'] as List).map((p) => pieceFromMap(p)).toList(),
      score: map['score'] ?? 0,
    );
  }

  static Piece pieceFromMap(Map<String, dynamic> map) {
    return Piece(
      id: map['id'],
      playerId: map['playerId'],
      color: PlayerColor.values.firstWhere((e) => e.name == map['color']),
      position: map['position'],
      isCompleted: map['isCompleted'],
      homeSlotIndex: map['homeSlotIndex'],
    );
  }
}

class OnlineActionFactory {
  static Map<String, dynamic> diceRoll({
    required String playerId,
    required int diceValue,
  }) {
    return {
      'type': 'dice_roll',
      'playerId': playerId,
      'diceValue': diceValue,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static Map<String, dynamic> move({
    required String playerId,
    required String pieceId,
    required int fromPosition,
    required int toPosition,
    required int diceValue,
    String? killedPieceId,
  }) {
    return {
      'type': 'move',
      'playerId': playerId,
      'pieceId': pieceId,
      'fromPosition': fromPosition,
      'toPosition': toPosition,
      'diceValue': diceValue,
      'killedPieceId': killedPieceId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static Map<String, dynamic> turnChange({
    required String fromPlayerId,
    required String toPlayerId,
  }) {
    return {
      'type': 'turn_change',
      'fromPlayerId': fromPlayerId,
      'toPlayerId': toPlayerId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static Map<String, dynamic> gameOver({required String winnerId}) {
    return {
      'type': 'game_over',
      'winnerId': winnerId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }
}

// ==================== KILL HELPER ====================

// ==================== SCORE HELPER ====================

/// Handles scoring and statistics
class ScoreHelper {
  /// Calculate player score based on completed pieces
  static int calculatePlayerScore(Player player) {
    return player.completedPieces.length * 10;
  }

  /// Get total moves made by a player
  static int getTotalMoves(Player player) {
    return player.pieces.where((p) => p.lastMoved != null).length;
  }

  /// Calculate completion percentage
  static double getCompletionPercentage(Player player) {
    return (player.completedPieces.length / GameHelper.PIECES_PER_PLAYER) * 100;
  }

  /// Get player with highest score
  static Player? getLeadingPlayer(List<Player> players) {
    if (players.isEmpty) return null;

    return players.reduce(
      (a, b) => a.completedPieces.length > b.completedPieces.length ? a : b,
    );
  }
}

// ==================== DEBUG HELPER ====================

/// Helps with debugging and logging
class DebugHelper {
  static const bool enableDebugPrints = true;

  /// Print game state
  static void printGameState({
    required List<Player> players,
    required Player? currentPlayer,
    required int diceValue,
    required String phase,
  }) {
    if (!enableDebugPrints) return;

    print('═══════════════════════════════════════');
    print('🎮 GAME STATE');
    print('═══════════════════════════════════════');
    print('Current Player: ${currentPlayer?.name ?? "None"}');
    print('Dice Value: $diceValue');
    print('Phase: $phase');
    print('───────────────────────────────────────');

    for (final player in players) {
      final completed = player.completedPieces.length;
      final onBoard = player.boardPieces.length;
      final atHome = player.homePieces.length;

      print('${player.name}: ✓$completed 🎯$onBoard 🏠$atHome');
    }

    print('═══════════════════════════════════════');
  }

  /// Print piece movement
  static void printPieceMovement({
    required Piece piece,
    required int fromPosition,
    required int toPosition,
  }) {
    if (!enableDebugPrints) return;

    String fromStr = _positionToString(fromPosition);
    String toStr = _positionToString(toPosition);

    print('🎯 ${piece.id}: $fromStr → $toStr');
  }

  /// Convert position to readable string
  static String _positionToString(int position) {
    if (position == GameHelper.POSITION_HOME) return '🏠 HOME';
    if (position == GameHelper.POSITION_FINISHED) return '🏁 FINISH';
    return '📍 $position';
  }
}
