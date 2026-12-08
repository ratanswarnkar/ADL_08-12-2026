// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../constant/enum/enum.dart';
// import '../../../constant/game_helper/game_helper.dart';
// import '../../../constant/widget/dice_widget.dart';
// import '../../provider/offline_game_provider.dart';
//
// class OfflineDiceOverlay extends StatelessWidget {
//   final double boardSize;
//   const OfflineDiceOverlay({super.key, required this.boardSize});
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//     if (!game.isGameStarted) return const SizedBox();
//
//     final positions = {
//       PlayerColor.red: Alignment.bottomLeft,
//       PlayerColor.green: Alignment.topLeft,
//       PlayerColor.yellow: Alignment.topRight,
//       PlayerColor.blue: Alignment.bottomRight,
//     };
//
//     final screenSize = MediaQuery.of(context).size;
//     final shortestSide = screenSize.shortestSide;
//     double horizontalPadding, verticalPadding;
//     if (shortestSide < 360) {
//       // Very small devices (like iPhone SE)
//       horizontalPadding = boardSize * 0.04; // 4% for sides
//       verticalPadding = boardSize * 0.2; // 12% for top/bottom
//     } else if (shortestSide < 400) {
//       // Small devices
//       horizontalPadding = boardSize * 0.05; // 5% for sides
//       verticalPadding = boardSize * 0.27; // 15% for top/bottom
//     } else {
//       // Normal devices
//       horizontalPadding = boardSize * 0.06; // 6% for sides
//       verticalPadding = boardSize * 0.3; // 18% for top/bottom
//     }
//
//     return Stack(
//       children: game.players.map((p) {
//         final isActive = game.currentPlayer?.id == p.id;
//         // final hasFinished = p.completedPieces.length == 4;
//         final isRanked = game.getRankOf(p.color) != null;
//
//         final shouldHide =
//             p.hasLeft ||
//             p.hasWon ||
//             isRanked ||
//             game.phase == GamePhase.gameOver;
//
//         if (shouldHide) {
//           return const SizedBox();
//         }
//         final isHuman = p.type == PlayerType.human;
//         final isBot = p.type == PlayerType.bot;
//
//         final canRoll =
//             isActive && game.phase == GamePhase.waitingForDice && isHuman;
//
//         final value = game.diceValue <= 0 ? 1 : game.diceValue;
//         final color = GameHelper.uiColorFromPlayerColor(p.color);
//
//         return Align(
//           alignment: positions[p.color]!,
//           child: Padding(
//             padding: EdgeInsets.only(
//               left: p.color == PlayerColor.red || p.color == PlayerColor.green
//                   ? horizontalPadding
//                   : 0,
//               right:
//                   p.color == PlayerColor.blue || p.color == PlayerColor.yellow
//                   ? horizontalPadding
//                   : 0,
//               top: p.color == PlayerColor.green || p.color == PlayerColor.yellow
//                   ? verticalPadding
//                   : 0,
//               bottom: p.color == PlayerColor.red || p.color == PlayerColor.blue
//                   ? verticalPadding
//                   : 0,
//             ),
//             child: GestureDetector(
//               onTap: canRoll ? () => game.rollDice() : null,
//               child: DiceWidget(
//                 value: value,
//                 shouldRoll: isActive && game.phase == GamePhase.diceRolling,
//                 onRollComplete: () {
//                   game.onDiceAnimationComplete();
//                 },
//                 borderColor: color,
//                 canRoll: canRoll,
//                 showImage: isActive,
//                 playerName: p.name,
//               ),
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }
// }
