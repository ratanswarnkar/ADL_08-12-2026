import 'dart:math';
import '../../board/board_structure.dart';
import '../../model/piece.dart';
import '../../model/player.dart';
import '../game_helper.dart';

/// Bot AI difficulty levels
enum BotDifficulty { easy, medium, hard }

/// Bot AI service for making intelligent moves
class BotAI {
  final Random _random = Random();
  final BotDifficulty difficulty;

  BotAI({this.difficulty = BotDifficulty.medium});

  /// Select the best piece to move based on current game state
  Piece? selectPieceToMove({
    required List<Piece> validPieces,
    required int diceValue,
    required List<Player> allPlayers,
    required Player currentPlayer,
  }) {
    if (validPieces.isEmpty) return null;

    switch (difficulty) {
      case BotDifficulty.easy:
        return _selectRandomPiece(validPieces);
      case BotDifficulty.medium:
        return _selectMediumPiece(
          validPieces,
          diceValue,
          allPlayers,
          currentPlayer,
        );
      case BotDifficulty.hard:
        return _selectHardPiece(
          validPieces,
          diceValue,
          allPlayers,
          currentPlayer,
        );
    }
  }

  // ==================== EASY BOT ====================

  /// Easy bot: Randomly selects any valid piece
  Piece _selectRandomPiece(List<Piece> validPieces) {
    return validPieces[_random.nextInt(validPieces.length)];
  }

  // ==================== MEDIUM BOT ====================

  /// Medium bot: Uses basic strategy
  Piece _selectMediumPiece(
    List<Piece> validPieces,
    int diceValue,
    List<Player> allPlayers,
    Player currentPlayer,
  ) {
    // Priority 1: Complete a piece if possible
    final canFinish = validPieces.where((p) => _canFinishPiece(p, diceValue));
    if (canFinish.isNotEmpty) {
      return canFinish.first;
    }

    // Priority 2: Kill opponent piece if possible
    final canKill = validPieces.where(
      (p) => _canKillOpponent(p, diceValue, allPlayers, currentPlayer),
    );
    if (canKill.isNotEmpty) {
      return canKill.first;
    }

    // Priority 3: Move piece out of home on 6
    if (diceValue == 6) {
      final homePieces = validPieces.where((p) => p.isHome);
      if (homePieces.isNotEmpty) {
        return homePieces.first;
      }
    }

    // Priority 4: Move piece furthest from home
    validPieces.sort((a, b) => b.position.compareTo(a.position));
    return validPieces.first;
  }

  // ==================== HARD BOT ====================

  /// Hard bot: Uses advanced strategy with scoring
  Piece _selectHardPiece(
    List<Piece> validPieces,
    int diceValue,
    List<Player> allPlayers,
    Player currentPlayer,
  ) {
    final scoredPieces = validPieces.map((piece) {
      final score = _calculateMoveScore(
        piece,
        diceValue,
        allPlayers,
        currentPlayer,
      );
      return MapEntry(piece, score);
    }).toList();

    // Sort by score (highest first)
    scoredPieces.sort((a, b) => b.value.compareTo(a.value));

    return scoredPieces.first.key;
  }

  /// Calculate a score for moving a specific piece
  double _calculateMoveScore(
    Piece piece,
    int diceValue,
    List<Player> allPlayers,
    Player currentPlayer,
  ) {
    double score = 0.0;

    // High priority: Finish piece (100 points)
    if (_canFinishPiece(piece, diceValue)) {
      score += 100.0;
    }

    // High priority: Kill opponent (80 points)
    if (_canKillOpponent(piece, diceValue, allPlayers, currentPlayer)) {
      score += 80.0;
    }

    // Medium priority: Get piece out of home (60 points)
    if (piece.isHome && diceValue == 6) {
      score += 60.0;
    }

    // Medium priority: Move to safe square (40 points)
    if (_willBeOnSafeSquare(piece, diceValue, currentPlayer)) {
      score += 40.0;
    }

    // Low priority: Progress towards finish (1-30 points based on position)
    if (!piece.isHome) {
      final progressScore = _calculateProgressScore(piece, currentPlayer);
      score += progressScore;
    }

    // Penalty: Risk of being killed (-50 points)
    if (_isAtRiskOfBeingKilled(piece, diceValue, allPlayers, currentPlayer)) {
      score -= 50.0;
    }
    // Small bonus for variety (encourage moving different pieces)
    score += _random.nextDouble() * 5.0;

    return score;
  }

  // ==================== HELPER METHODS ====================

  /// Check if a piece can finish in this move
  bool _canFinishPiece(Piece piece, int diceValue) {
    // This is simplified - actual implementation would need to check
    // if the piece is at the last position of home path
    return false; // TODO: Implement proper finish check
  }

  /// Check if moving this piece will kill an opponent
  bool _canKillOpponent(
    Piece piece,
    int diceValue,
    List<Player> allPlayers,
    Player currentPlayer,
  ) {
    // Calculate new position after move
    final newPos = _calculateNewPosition(piece, diceValue, currentPlayer);
    if (newPos == piece.position) return false;

    // Check if any opponent piece is at new position
    for (final player in allPlayers) {
      if (player.id == currentPlayer.id) continue;

      for (final opponentPiece in player.pieces) {
        if (opponentPiece.position == newPos &&
            !opponentPiece.isHome &&
            !opponentPiece.isCompleted) {
          // Cannot kill on safe squares
          if (BoardStructure.commonStops.contains(newPos) ||
              BoardStructure.isStartingPosition(newPos)) {
            return false;
          }

          return true;
        }
      }
    }

    return false;
  }

  /// Check if piece will be on a safe square after move
  bool _willBeOnSafeSquare(Piece piece, int diceValue, Player currentPlayer) {
    final newPos = _calculateNewPosition(piece, diceValue, currentPlayer);
    return BoardStructure.commonStops.contains(newPos) ||
        BoardStructure.isStartingPosition(newPos);
  }

  /// Check if piece is at risk of being killed
  bool _isAtRiskOfBeingKilled(
    Piece piece,
    int diceValue,
    List<Player> allPlayers,
    Player currentPlayer,
  ) {
    if (piece.isHome || piece.isCompleted) return false;
    if (piece.isSafe) return false;

    // Check if any opponent is close enough to kill this piece
    for (final player in allPlayers) {
      if (player.id == currentPlayer.id) continue;

      for (final opponentPiece in player.pieces) {
        if (opponentPiece.isHome || opponentPiece.isCompleted) continue;

        // Simple distance check (can be improved)
        final distance = (opponentPiece.position - piece.position).abs();
        if (distance <= 6) {
          return true;
        }
      }
    }

    return false;
  }

  /// Calculate progress score (0-30) based on how far piece has progressed
  double _calculateProgressScore(Piece piece, Player currentPlayer) {
    if (piece.isHome) return 0.0;

    final area = GameHelper.homeAreaFromColor(currentPlayer.color);
    final movementPath = BoardStructure.getMovementPath(area);
    final homePath = BoardStructure.getHomePath(area);

    // On movement path
    if (movementPath.contains(piece.position)) {
      final index = movementPath.indexOf(piece.position);
      return (index / movementPath.length) * 20.0;
    }

    // On home path (closer to finish)
    if (homePath.contains(piece.position)) {
      final index = homePath.indexOf(piece.position);
      return 20.0 + (index / homePath.length) * 10.0;
    }

    return 0.0;
  }

  /// Calculate new position after move (simplified)
  int _calculateNewPosition(Piece piece, int diceValue, Player currentPlayer) {
    // This is a simplified version
    // In actual implementation, use MovementService
    if (piece.isHome && diceValue == 6) {
      final area = GameHelper.homeAreaFromColor(currentPlayer.color);
      return BoardStructure.getStartingPosition(area) ?? piece.position;
    }

    // For pieces on board, just add dice value (simplified)
    return piece.position + diceValue;
  }

  /// Get home area from player color
  // HomeArea _homeAreaFromColor(PlayerColor color) {
  //   switch (color) {
  //     case PlayerColor.red:
  //       return HomeArea.red;
  //     case PlayerColor.green:
  //       return HomeArea.green;
  //     case PlayerColor.blue:
  //       return HomeArea.blue;
  //     case PlayerColor.yellow:
  //       return HomeArea.yellow;
  //   }
  // }
}
