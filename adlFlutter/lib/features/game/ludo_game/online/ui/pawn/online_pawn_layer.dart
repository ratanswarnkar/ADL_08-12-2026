import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant/board/board_config.dart';
import '../../../constant/enum/enum.dart';
import '../../../constant/game_helper/game_helper.dart';
import '../../../constant/model/piece.dart';
import '../../../constant/widget/pawn_widget.dart';
import '../../../offline/provider/theme_provider.dart';
import '../../provider/online_game_provider.dart';

class OnlinePawnLayer extends StatelessWidget {
  final double boardSize;

  const OnlinePawnLayer({super.key, required this.boardSize});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    if (!game.isGameStarted) return const SizedBox();

    final theme = context.read<AssetThemeService>().theme;
    final cellSize = BoardConfig.calculateCellSize(boardSize);
    final basePawnSize = BoardConfig.calculateBoardPawnSize(cellSize);
    final localPlayer = game.players.cast<dynamic>().firstWhere(
      (p) => p.isLocalPlayer,
      orElse: () => null,
    );
    final localColor = localPlayer?.color as PlayerColor?;
    final boardAngle = GameHelper.getBoardRotationAngle(localColor);
    final counterAngle = -boardAngle;

    Piece? movingPiece;
    for (final p in game.players) {
      for (final piece in p.pieces) {
        if (piece.id == game.movingPieceId) {
          movingPiece = piece;
          break;
        }
      }
      if (movingPiece != null) break;
    }

    final Map<int, List<Piece>> cellMap = {};
    for (final p in game.players) {
      for (final piece in p.pieces) {
        if (piece.isHome) continue;
        if (piece.id == game.movingPieceId) continue;
        final displayPos = piece.displayPositionPassingPieces;
        cellMap.putIfAbsent(displayPos, () => []).add(piece);
      }
    }

    final List<Widget> pawnWidgets = cellMap.entries.expand((entry) {
      final position = entry.key;
      final pieces = entry.value;

      final cellCenter = BoardConfig.getCellCenterOffset(position, cellSize);
      final count = pieces.length;

      double sizeFactor = 1.0;
      if (count == 2) sizeFactor = 0.8;
      if (count == 3) sizeFactor = 0.73;
      if (count >= 4) sizeFactor = 0.65;

      final sorted = [...pieces]
        ..sort((a, b) {
          if (a.position != b.position) {
            return a.position.compareTo(b.position);
          }
          final cur = game.currentPlayer?.color;
          final aActive = a.color == cur;
          final bActive = b.color == cur;
          if (aActive && !bActive) return 1;
          if (!aActive && bActive) return -1;
          return 0;
        });

      return List.generate(pieces.length, (i) {
        final piece = sorted[sorted.length - 1 - i];

        final isCurrentPlayerPiece = piece.color == game.currentPlayer?.color;
        // final isActive = isCurrentPlayerPiece &&
        //     game.isMyTurn &&
        //     game.phase == GamePhase.selectingPiece &&
        //     GameHelper.canPieceMove(
        //       piece: piece,
        //       diceValue: game.diceValue,
        //       playerColor: piece.color,
        //     );
        final canMove = game.diceValue > 0
            ? GameHelper.canPieceMove(
                piece: piece,
                diceValue: game.diceValue,
                playerColor: piece.color,
              )
            : false;
        final isActive =
            isCurrentPlayerPiece &&
            game.isMyTurn &&
            canMove &&
            (game.phase == GamePhase.selectingPiece ||
                game.movingPieceId ==
                    piece
                        .id // 🔥 IMPORTANT FIX
                        );

        final pawnSize = basePawnSize * sizeFactor;
        final anchor = BoardConfig.pawnFootAnchor(pawnSize);

        final offset = piece.isFinished
            ? BoardConfig.getPassingPawnOffset(i, pieces.length, pawnSize)
            : BoardConfig.getCellMultiPawnPositionSet(
                index: i,
                count: pieces.length,
                pawnSize: pawnSize,
              );

        return AnimatedPositioned(
          key: ValueKey(piece.id),
          duration: piece.isBeingKilled
              ? const Duration(milliseconds: 35)
              : const Duration(milliseconds: 250),
          curve: piece.isBeingKilled ? Curves.linear : Curves.easeOutBack,
          left: cellCenter.dx - anchor.dx + offset.dx,
          top: cellCenter.dy - anchor.dy + offset.dy,
          child: PawnWidget(
            piece: piece,
            pawnSize: pawnSize,
            isActive: isActive,
            pawnImagePath: theme.getPawnImage(
              GameHelper.homeAreaFromColor(piece.color),
            ),
            onTap: isActive ? () => game.movePiece(piece) : null,
            counterRotation: 0.0,
          ),
        );
      });
    }).toList();

    if (movingPiece != null && !movingPiece.isHome) {
      final piece = movingPiece;
      final displayPos = piece.isFinished
          ? piece.displayPositionPassingPieces
          : piece.position;
      final cellCenter = BoardConfig.getCellCenterOffset(displayPos, cellSize);

      final pawnSize = basePawnSize;
      final anchor = BoardConfig.pawnFootAnchor(pawnSize);
      const offset = Offset.zero;

      pawnWidgets.add(
        AnimatedPositioned(
          key: ValueKey(piece.id),
          duration: piece.isBeingKilled
              ? const Duration(milliseconds: 35)
              : const Duration(milliseconds: 160),
          curve: piece.isBeingKilled ? Curves.linear : Curves.easeOutBack,
          left: cellCenter.dx - anchor.dx,
          top: cellCenter.dy - anchor.dy,
          child: PawnWidget(
            piece: piece,
            pawnSize: pawnSize,
            isActive: false,
            pawnImagePath: theme.getPawnImage(
              GameHelper.homeAreaFromColor(piece.color),
            ),
            onTap: null,
            counterRotation: 0.0,
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: pawnWidgets);
  }
}
