import 'package:flutter/cupertino.dart';

/// Single fixed chess theme: board textures and pieces live under [assets/game/].
class GameThemeService extends ChangeNotifier {
  static const String _boardBorder = 'assets/game/chess_board/white_wood.png';
  static const String _lightBox = 'assets/game/chess_board/white_wood.png';
  static const String _darkBox = 'assets/game/chess_board/wood_square.png';

  /// One shared map: keys match [GameController] / [ChessOnlineGameController] (`pawn_w`, `rook_b`, …).
  static const Map<String, String> _pieces = {
    'pawn_w': 'assets/game/pieces/white_pawn_w.png',
    'pawn_b': 'assets/game/pieces/black_pawn_b.png',
    'rook_w': 'assets/game/pieces/white_rock_w.png',
    'rook_b': 'assets/game/pieces/black_rook_b.png',
    'knight_w': 'assets/game/pieces/white_knght_w.png',
    'knight_b': 'assets/game/pieces/black_knight_b.png',
    'bishop_w': 'assets/game/pieces/white_bishop_w.png',
    'bishop_b': 'assets/game/pieces/black_bishap_b.png',
    'queen_w': 'assets/game/pieces/whitw_queen_w.png',
    'queen_b': 'assets/game/pieces/black_queen_b.png',
    'king_w': 'assets/game/pieces/white_king_w.png',
    'king_b': 'assets/game/pieces/black_king_b.png',
  };

  /// Kept for older call sites; only one theme exists.
  int get boardThemeId => 0;

  /// Kept for older call sites; only one piece set exists.
  int get piecesId => 0;

  String get boardBorder => _boardBorder;
  String get lightBoxFill => _lightBox;
  String get darkBoxFill => _darkBox;

  Map<String, String> get whitePieces => _pieces;
  Map<String, String> get blackPieces => _pieces;

  /// Asset path for a piece when rebuilding the board from server JSON (no Provider).
  static String pieceImagePathForSync(String typeRaw, bool isWhite) {
    final t = typeRaw.toString().split('.').last.toLowerCase();
    final key = '${t}_${isWhite ? 'w' : 'b'}';
    return _pieces[key] ??
        _pieces[isWhite ? 'pawn_w' : 'pawn_b']!;
  }

  GameThemeService();

  /// No-op: multi-theme removed.
  void setBoardThemeId(int id) {}

  /// No-op: multi-piece sets removed.
  void setPiecesId(int id) {}

  /// No-op: profile-driven theme removed; assets are fixed.
  void setInitPieceAndBoardId(BuildContext context) {}
}
