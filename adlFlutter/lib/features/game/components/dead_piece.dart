import 'package:flutter/material.dart';
import 'package:grandMastii/features/game/components/piece.dart';

class DeadPiece extends StatelessWidget {
  final String imagePath;
  final bool isWhite;
  final ChessPieceType type;

  const DeadPiece({
    super.key,
    required this.imagePath,
    required this.isWhite,
    this.type = ChessPieceType.pawn,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = chessPieceUnicodeFor(type, isWhite);
    Widget glyphWidget() => Text(
          glyph,
          style: TextStyle(
            fontSize: 28,
            color: isWhite ? Colors.grey[300] : Colors.grey[700],
          ),
        );
    if (imagePath.isEmpty) {
      return glyphWidget();
    }
    return Image.asset(
      imagePath,
      color: isWhite ? Colors.grey[400] : Colors.grey[800],
      errorBuilder: (_, __, ___) => glyphWidget(),
    );
  }
}
