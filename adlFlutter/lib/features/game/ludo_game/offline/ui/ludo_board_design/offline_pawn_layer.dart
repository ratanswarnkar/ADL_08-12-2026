// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../constant/board/board_config.dart';
// import '../../../constant/enum/enum.dart';
// import '../../../constant/game_helper/game_helper.dart';
// import '../../../constant/model/piece.dart';
// import '../../../constant/widget/pawn_widget.dart';
// import '../../provider/offline_game_provider.dart';
// import '../../provider/theme_provider.dart';
//
// class OfflinePawnLayer extends StatelessWidget {
//   final double boardSize;
//   const OfflinePawnLayer({super.key, required this.boardSize});
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//     if (!game.isGameStarted) return const SizedBox();
//     final theme = context.read<AssetThemeService>().theme;
//
//     final cellSize = BoardConfig.calculateCellSize(boardSize);
//     final basePawnSize = BoardConfig.calculateBoardPawnSize(cellSize);
//
//     Piece? movingPiece;
//     for (final p in game.players) {
//       for (final piece in p.pieces) {
//         if (piece.id == game.movingPieceId) {
//           movingPiece = piece;
//           break;
//         }
//       }
//       if (movingPiece != null) break;
//     }
//
//     /// 🔥 Group pawns by cell position
//     /// ✅ Moving piece ko cellMap mein INCLUDE NAHI KARO
//     final Map<int, List<Piece>> cellMap = {};
//     for (final p in game.players) {
//       for (final piece in p.pieces) {
//         if (piece.isHome) continue;
//
//         if (piece.id == game.movingPieceId) continue;
//
//         final displayPos = piece.displayPositionPassingPieces;
//         cellMap.putIfAbsent(displayPos, () => []).add(piece);
//       }
//     }
//
//     // ✅ Normal pawns ke widgets
//     final List<Widget> pawnWidgets = cellMap.entries.expand((entry) {
//       final position = entry.key;
//       final pieces = entry.value;
//
//       final cellCenter = BoardConfig.getCellCenterOffset(position, cellSize);
//       final count = pieces.length;
//
//       double sizeFactor = 1.0;
//       if (count == 2) sizeFactor = 0.8;
//       if (count == 3) sizeFactor = 0.73;
//       if (count >= 4) sizeFactor = 0.65;
//
//       final sorted = [...pieces]
//         ..sort((a, b) {
//           if (a.position != b.position) {
//             return a.position.compareTo(b.position);
//           }
//           final cur = game.currentPlayer?.color;
//           final aActive = a.color == cur;
//           final bActive = b.color == cur;
//           if (aActive && !bActive) return 1;
//           if (!aActive && bActive) return -1;
//           return 0;
//         });
//
//       return List.generate(pieces.length, (i) {
//         final piece = sorted[sorted.length - 1 - i];
//         final isHumanTurn = game.currentPlayer?.type == PlayerType.human;
//         final isCurrentPlayerPiece = piece.color == game.currentPlayer?.color;
//
//         final isActive =
//             isCurrentPlayerPiece &&
//             isHumanTurn &&
//             piece.color == game.currentPlayer?.color &&
//             game.phase == GamePhase.selectingPiece &&
//             GameHelper.canPieceMove(
//               piece: piece,
//               diceValue: game.diceValue,
//               playerColor: piece.color,
//             );
//
//         final pawnSize = basePawnSize * sizeFactor;
//         final anchor = BoardConfig.pawnFootAnchor(pawnSize);
//
//         final offset = piece.isFinished
//             ? BoardConfig.getPassingPawnOffset(i, pieces.length, pawnSize)
//             : BoardConfig.getCellMultiPawnPositionSet(
//                 index: i,
//                 count: pieces.length,
//                 pawnSize: pawnSize,
//               );
//
//         return AnimatedPositioned(
//           key: ValueKey(piece.id),
//           duration: piece.isBeingKilled
//               ? const Duration(milliseconds: 35)
//               : const Duration(milliseconds: 250),
//           curve: piece.isBeingKilled ? Curves.linear : Curves.easeOutBack,
//           left: cellCenter.dx - anchor.dx + offset.dx,
//           top: cellCenter.dy - anchor.dy + offset.dy,
//           child: PawnWidget(
//             piece: piece,
//             pawnSize: pawnSize,
//             isActive: isActive,
//             pawnImagePath: theme.getPawnImage(
//               GameHelper.homeAreaFromColor(piece.color),
//             ),
//             onTap: isActive ? () => game.movePiece(piece) : null,
//           ),
//         );
//       });
//     }).toList();
//
//     // ✅ Moving pawn ko SABSE LAST render karo — ye sab ke upar overlap karega
//     if (movingPiece != null) {
//       final piece = movingPiece;
//       final displayPos = piece.displayPositionPassingPieces;
//       final cellCenter = BoardConfig.getCellCenterOffset(displayPos, cellSize);
//
//       // ✅ Moving pawn full size — koi sizeFactor nahi
//       final pawnSize = basePawnSize;
//       final anchor = BoardConfig.pawnFootAnchor(pawnSize);
//
//       // ✅ Moving pawn center pe — koi stacking offset nahi
//       const offset = Offset.zero;
//
//       pawnWidgets.add(
//         AnimatedPositioned(
//           key: ValueKey(piece.id),
//           duration: piece.isBeingKilled
//               ? const Duration(milliseconds: 35)
//               : const Duration(milliseconds: 250),
//           curve: piece.isBeingKilled ? Curves.linear : Curves.easeOutBack,
//           left: cellCenter.dx - anchor.dx + offset.dx,
//           top: cellCenter.dy - anchor.dy + offset.dy,
//           child: PawnWidget(
//             piece: piece,
//             pawnSize: pawnSize,
//             isActive: false,
//             pawnImagePath: theme.getPawnImage(
//               GameHelper.homeAreaFromColor(piece.color),
//             ),
//             onTap: null,
//           ),
//         ),
//       );
//     }
//
//     return Stack(clipBehavior: Clip.none, children: pawnWidgets);
//   }
// }
