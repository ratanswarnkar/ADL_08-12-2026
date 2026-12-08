
enum ChessPieceType { pawn, rook, knight, bishop, queen, king }

class ChessPiece {
  final ChessPieceType type;
  final bool isWhite;
  final String imagePath;
  bool hasMoved;

  ChessPiece({
    required this.type,
    required this.isWhite,
    required this.imagePath,
    this.hasMoved = false,
  });
}

/// Unicode chess symbols (works when PNG assets fail or [ChessPiece.imagePath] is empty).
String chessPieceUnicodeFor(ChessPieceType type, bool isWhite) {
  switch (type) {
    case ChessPieceType.king:
      return isWhite ? '\u2654' : '\u265A';
    case ChessPieceType.queen:
      return isWhite ? '\u2655' : '\u265B';
    case ChessPieceType.rook:
      return isWhite ? '\u2656' : '\u265C';
    case ChessPieceType.bishop:
      return isWhite ? '\u2657' : '\u265D';
    case ChessPieceType.knight:
      return isWhite ? '\u2658' : '\u265E';
    case ChessPieceType.pawn:
      return isWhite ? '\u2659' : '\u265F';
  }
}

String chessPieceUnicode(ChessPiece piece) =>
    chessPieceUnicodeFor(piece.type, piece.isWhite);