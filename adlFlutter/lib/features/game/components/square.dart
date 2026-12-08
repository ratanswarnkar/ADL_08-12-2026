import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/game/components/piece.dart';
import 'package:provider/provider.dart';

import '../services/theme_managing_service.dart';

/// Fallback if board texture asset fails to load.
Color _squareShadeFallback(bool light) =>
    light ? const Color(0xFF4A4A4A) : const Color(0xFF181818);

Widget _squareTextureBackground(GameThemeService theme, bool isLightSquare) {
  final assetPath =
      isLightSquare ? theme.lightBoxFill : theme.darkBoxFill;
  return Image.asset(
    assetPath,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    alignment: Alignment.center,
    gaplessPlayback: true,
    errorBuilder: (_, __, ___) =>
        Container(color: _squareShadeFallback(isLightSquare)),
  );
}

Widget _pieceDisplay(ChessPiece piece, {double size = 34}) {
  final glyph = chessPieceUnicode(piece);
  Widget fallback() => Text(
    glyph,
    style: TextStyle(
      fontSize: size,
      height: 1.0,
      shadows: const [Shadow(blurRadius: 2, color: Colors.black54)],
    ),
  );
  if (piece.imagePath.isEmpty) {
    return fallback();
  }
  return Image.asset(
    piece.imagePath,
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (_, __, ___) => fallback(),
  );
}

class Square extends StatelessWidget {
  final bool isWhite;
  final ChessPiece? piece;
  final bool isSelected;
  final bool isValidMove;
  final bool highlightCheckVictim;
  final bool highlightCheckAttacker;
  final bool highlightLastMoveFrom;
  final bool highlightLastMoveTo;
  final void Function()? onTap;
  final bool? isWhitePlayer;
  const Square({
    super.key,
    required this.isWhite,
    required this.piece,
    required this.isSelected,
    required this.onTap,
    required this.isValidMove,
    this.highlightCheckVictim = false,
    this.highlightCheckAttacker = false,
    this.highlightLastMoveFrom = false,
    this.highlightLastMoveTo = false,
    this.isWhitePlayer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<GameThemeService>(context);

    final Widget? squareContent = piece != null
        ? _pieceDisplay(piece!, size: 32)
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Transform.rotate(
        angle: isWhitePlayer != null && isWhitePlayer! ? 0 : -3.15,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: _squareTextureBackground(theme, isWhite),
            ),
            if (highlightCheckAttacker)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.amber, width: 2.8),
                      color: Colors.amber.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
            if (highlightCheckVictim)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.redAccent, width: 2.8),
                      color: Colors.redAccent.withValues(alpha: 0.22),
                    ),
                  ),
                ),
              ),
            if (highlightLastMoveFrom || highlightLastMoveTo)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: highlightLastMoveTo
                            ? const Color(0xFF00E5FF)
                            : const Color(0xFF80DEEA),
                        width: highlightLastMoveTo ? 3.0 : 2.0,
                      ),
                      color: (highlightLastMoveTo
                              ? const Color(0xFF00E5FF)
                              : const Color(0xFF80DEEA))
                          .withValues(alpha: highlightLastMoveTo ? 0.22 : 0.12),
                    ),
                  ),
                ),
              ),
            if (isSelected)
              Positioned.fill(
                child: Container(
                  color: AppColor.primary.withValues(alpha: 0.38),
                ),
              ),
            if (isValidMove && piece != null)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColor.primary.withValues(alpha: 0.9),
                      width: 2,
                    ),
                  ),
                ),
              ),
            if (squareContent != null) Center(child: squareContent),
            if (isValidMove && piece == null && !isSelected)
              Center(
                child: Container(
                  height: 10,
                  width: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// class SquareBoard extends StatelessWidget {
//   final bool isWhite;
//   final ChessPiece? piece;
//   final bool isSelected;
//   final bool isValidMove;
//   final void Function()? onTap;
//
//   const SquareBoard({
//     super.key,
//     required this.isWhite,
//     required this.piece,
//     required this.isSelected,
//     required this.onTap,
//     required this.isValidMove,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     Provider.of<GameThemeService>(context);
//
//     final Widget? squareContent =
//         piece != null ? _pieceDisplay(piece!, size: 34) : null;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: EdgeInsets.zero,
//         decoration: BoxDecoration(
//           color: _squareShade(isWhite),
//         ),
//         child: Stack(
//           children: [
//             if (isSelected)
//               Container(
//                 color: AppColor.primary.withValues(alpha: 0.45),
//               ),
//             if (isValidMove && piece != null)
//               Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(
//                     color: AppColor.primary.withValues(alpha: 0.9),
//                     width: 2,
//                   ),
//                 ),
//               ),
//             if (squareContent != null) Center(child: squareContent),
//             if (isValidMove && piece == null && !isSelected)
//               Center(
//                 child: Container(
//                   height: 10,
//                   width: 10,
//                   decoration: const BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: AppColor.primary,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
