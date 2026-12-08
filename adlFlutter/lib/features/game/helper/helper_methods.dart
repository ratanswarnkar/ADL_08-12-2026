bool isWhite(int index){
  int x = index ~/ 8;
  int y = index % 8;

  bool isWhite = (x + y)% 2 == 0;

  return isWhite;
}

bool isInBoard(int row,int col){
  return row >= 0 && row < 8 && col >= 0 && col <8;
}

/// Standard chess notation: row 0 = rank 8, col 0 = file a.
String chessSquareToAlgebraic(int row, int col) {
  final file = String.fromCharCode('a'.codeUnitAt(0) + col);
  final rank = 8 - row;
  return '$file$rank';
}

/// Parses [s] like `e2` / `E4` into `[row, col]` or null.
List<int>? chessAlgebraicToSquare(String s) {
  final t = s.trim().toLowerCase();
  if (t.length < 2) return null;
  final fc = t.codeUnitAt(0) - 'a'.codeUnitAt(0);
  final rank = int.tryParse(t.substring(1));
  if (fc < 0 || fc > 7 || rank == null || rank < 1 || rank > 8) {
    return null;
  }
  return [8 - rank, fc];
}