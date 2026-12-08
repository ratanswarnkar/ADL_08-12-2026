// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../constant/board/board_config.dart';
// import '../../../constant/board/board_structure.dart';
// import '../../../constant/enum/enum.dart';
// import '../../../constant/game_helper/game_helper.dart';
// import '../../../constant/model/piece.dart' show Piece;
// import '../../../constant/model/player.dart';
// import '../../../constant/themes/ludo_board_theme.dart';
// import '../../../constant/widget/board_home_pawn_circular_animated.dart';
// import '../../../constant/widget/pawn_widget.dart';
// import '../../../res/const_text.dart';
// import '../../provider/offline_game_provider.dart';
//
// class OfflineLudoHomeLayout extends StatelessWidget {
//   final double boardSize;
//   final AssetTheme theme;
//
//   const OfflineLudoHomeLayout({
//     super.key,
//     required this.boardSize,
//     required this.theme,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final double homeSize = BoardConfig.calculateHomeSectionSize(boardSize);
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             // if (joinedPlayerColors.contains(PlayerColor.green))
//             OfflineLudoHomeSection(
//               boardSize: homeSize,
//               homeArea: HomeArea.green,
//               theme: theme,
//             ),
//
//             // if (joinedPlayerColors.contains(PlayerColor.yellow))
//             OfflineLudoHomeSection(
//               boardSize: homeSize,
//               homeArea: HomeArea.yellow,
//               theme: theme,
//             ),
//           ],
//         ),
//
//         // SizedBox(
//         //   width: BoardConfig.calculateCenterRectangleSize(boardSize),
//         //   height: BoardConfig.calculateCenterRectangleSize(boardSize),
//         //   child: Image.asset(
//         //     theme.centerRectangle,
//         //     fit: BoxFit.fill,
//         //   ),
//         // ),
//
//         // LudoCenterSection(boardSize: boardSize, theme: theme),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             // if (joinedPlayerColors.contains(PlayerColor.red))
//             OfflineLudoHomeSection(
//               boardSize: homeSize,
//               homeArea: HomeArea.red,
//               theme: theme,
//             ),
//
//             // if (joinedPlayerColors.contains(PlayerColor.blue))
//             OfflineLudoHomeSection(
//               boardSize: homeSize,
//               homeArea: HomeArea.blue,
//               theme: theme,
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
//
// class OfflineLudoHomeSection extends StatefulWidget {
//   final HomeArea homeArea;
//   final double boardSize;
//   final AssetTheme theme;
//
//   const OfflineLudoHomeSection({
//     super.key,
//     required this.homeArea,
//     required this.boardSize,
//     required this.theme,
//   });
//
//   @override
//   State<OfflineLudoHomeSection> createState() => _OfflineLudoHomeSectionState();
// }
//
// class _OfflineLudoHomeSectionState extends State<OfflineLudoHomeSection>
//     with TickerProviderStateMixin {
//   late final AnimationController _blink;
//   late final AnimationController _rotation;
//
//   @override
//   void initState() {
//     super.initState();
//     _blink = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     );
//
//     /// 🔥 rotating dotted border
//     _rotation = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _blink.dispose();
//     _rotation.dispose();
//
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//     // final theme = context.read<AssetThemeService>().theme;
//     // final size = BoardConfig.calculateHomeSectionSize(
//     //   MediaQuery.of(context).size.width,
//     // );
//
//     /// 🔥 SAFE PLAYER FETCH
//     final Player? player = game.players
//         .where((p) => GameHelper.homeAreaFromColor(p.color) == widget.homeArea)
//         .cast<Player?>()
//         .firstOrNull;
//
//     final bool hasPlayer = player != null;
//
//     if (!hasPlayer) {
//       return _buildEmptyHome(widget.boardSize, widget.theme);
//     }
//
//     /// 🔥 LEFT CASE
//     if (player.hasLeft) {
//       return _buildLeftHome(widget.boardSize, widget.theme);
//     }
//
//     /// 🔥 WIN CASE (INCLUDING AUTO WIN)
//     final bool hasWon = player.hasWon || game.getRankOf(player.color) != null;
//     // final bool hasWon = hasPlayer && game.hasPlayerWon(player.color);
//     final int? rank = hasPlayer ? game.getRankOf(player.color) : null;
//
//     if (hasWon && rank != null) {
//       return _buildWinHome(widget.boardSize, widget.theme, rank);
//     }
//
//     final activeColor = hasPlayer
//         ? GameHelper.uiColorFromPlayerColor(player.color)
//         : null;
//
//     final offsets = BoardConfig.commonHomePawnOffsets;
//
//     final Map<int, Piece> homeSlotMap = hasPlayer
//         ? {
//             for (final p in player.pieces)
//               if (p.isHome && !p.isCompleted) p.homeSlotIndex: p,
//           }
//         : {};
//
//     final bool isActiveHome =
//         hasPlayer &&
//         game.currentPlayer != null &&
//         GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
//             widget.homeArea &&
//         game.phase == GamePhase.waitingForDice;
//
//     if (isActiveHome && !_blink.isAnimating) {
//       _blink.repeat();
//     } else if (!isActiveHome && _blink.isAnimating) {
//       _blink.stop();
//       _blink.value = 0;
//     }
//     final bool isCurrentHuman = game.currentPlayer?.type == PlayerType.human;
//
//     final bool shouldHighlightPawn =
//         hasPlayer &&
//         isCurrentHuman &&
//         game.currentPlayer != null &&
//         GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
//             widget.homeArea &&
//         game.diceValue == 6 &&
//         homeSlotMap.isNotEmpty &&
//         game.phase == GamePhase.selectingPiece;
//     return SizedBox(
//       width: widget.boardSize,
//       height: widget.boardSize,
//       child: AnimatedBuilder(
//         animation: _blink,
//         builder: (_, __) {
//           final showOverlay = _blink.value < 0.5;
//
//           return Stack(
//             children: [
//               /// HOME IMAGE (ALWAYS)
//               Positioned.fill(
//                 child: Image.asset(
//                   widget.theme.getHomeImage(widget.homeArea),
//                   fit: BoxFit.fill,
//                 ),
//               ),
//
//               /// TURN FLASH
//               if (isActiveHome && showOverlay)
//                 Positioned.fill(
//                   child: Container(color: activeColor!.withOpacity(0.35)),
//                 ),
//
//               /// HOME PAWNS (ONLY IF PLAYER EXISTS)
//               if (hasPlayer)
//                 for (int slot = 0; slot < offsets.length; slot++)
//                   if (homeSlotMap.containsKey(slot))
//                     Builder(
//                       builder: (_) {
//                         final piece = homeSlotMap[slot]!;
//
//                         final startOffset = Offset(
//                           widget.boardSize * offsets[slot].dx,
//                           widget.boardSize * offsets[slot].dy,
//                         );
//
//                         final cellSize = BoardConfig.calculateCellSize(
//                           widget.boardSize,
//                         );
//
//                         final startCell = BoardStructure.getStartingPosition(
//                           widget.homeArea,
//                         )!;
//
//                         final cellCenter = BoardConfig.getCellCenterOffset(
//                           startCell,
//                           cellSize,
//                         );
//
//                         return Stack(
//                           children: [
//                             /// HOME SLOT PAWN
//                             if (game.movingPieceId != piece.id)
//                               Positioned(
//                                 left: startOffset.dx,
//                                 top: startOffset.dy,
//                                 child: GestureDetector(
//                                   behavior: HitTestBehavior.translucent,
//                                   onTap: () {
//                                     if (game.currentPlayer?.color !=
//                                         piece.color) {
//                                       return;
//                                     }
//                                     if (game.phase !=
//                                         GamePhase.selectingPiece) {
//                                       return;
//                                     }
//                                     if (game.currentPlayer?.type !=
//                                         PlayerType.human)
//                                       return; // ✅ Bot block
//
//                                     game.movePiece(piece);
//                                   },
//
//                                   child: AnimatedScale(
//                                     duration: const Duration(milliseconds: 250),
//                                     curve: Curves.easeOut,
//                                     scale: shouldHighlightPawn ? 1.15 : 1.0,
//
//                                     child: Stack(
//                                       alignment: Alignment.center,
//                                       clipBehavior: Clip.none,
//                                       children: [
//                                         /// 🔥 Bottom Border Ring
//                                         if (shouldHighlightPawn)
//                                           Positioned(
//                                             bottom: -3,
//                                             child: Container(
//                                               width: widget.boardSize * 0.12,
//                                               height: widget.boardSize * 0.12,
//                                               decoration: BoxDecoration(
//                                                 borderRadius:
//                                                     BorderRadius.circular(50),
//                                                 border: Border.all(
//                                                   color: Colors.black,
//                                                   width: 2,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//
//                                         /// 🔥 Rotating dotted border
//                                         if (shouldHighlightPawn)
//                                           Positioned(
//                                             bottom: -6,
//                                             child: RotationTransition(
//                                               turns: _rotation,
//                                               child: CustomPaint(
//                                                 size: Size(
//                                                   widget.boardSize * 0.16,
//                                                   widget.boardSize * 0.16,
//                                                 ),
//                                                 painter: DottedCirclePainter(
//                                                   color: Colors.black,
//                                                   strokeWidth: 3,
//                                                   dashCount: 14,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//
//                                         /// Pawn Image
//                                         Image.asset(
//                                           widget.theme.getPawnImage(
//                                             widget.homeArea,
//                                           ),
//                                           width: widget.boardSize * 0.22,
//                                           height: widget.boardSize * 0.22,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//
//                             /// 🔥 Animated pawn leaving home
//                             if (game.movingPieceId == piece.id)
//                               HomePawnAnimated(
//                                 piece: piece,
//                                 size: widget.boardSize * 0.22,
//                                 pawnImage: widget.theme.getPawnImage(
//                                   widget.homeArea,
//                                 ),
//
//                                 startOffset: startOffset,
//
//                                 endOffset: Offset(
//                                   cellCenter.dx - widget.boardSize * 0.11,
//                                   cellCenter.dy - widget.boardSize * 0.11,
//                                 ),
//                               ),
//                           ],
//                         );
//                       },
//                     ),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildWinHome(double size, AssetTheme theme, int rank) {
//     return SizedBox(
//       width: size,
//       height: size,
//       child: Stack(
//         children: [
//           Positioned.fill(
//             child: Image.asset(
//               theme.getHomeImage(widget.homeArea),
//               fit: BoxFit.cover,
//             ),
//           ),
//           Positioned.fill(
//             child: Container(color: Colors.black.withOpacity(0.5)),
//           ),
//           Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 ConstText(
//                   text: '#$rank',
//                   fontSize: size * 0.35,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//                 ConstText(text: '🏆', fontSize: size * 0.2),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLeftHome(double size, AssetTheme theme) {
//     return SizedBox(
//       width: size,
//       height: size,
//       child: Stack(
//         children: [
//           Positioned.fill(
//             child: Image.asset(
//               theme.getHomeImage(widget.homeArea),
//               fit: BoxFit.cover,
//             ),
//           ),
//           Positioned.fill(
//             child: Container(color: Colors.black.withOpacity(0.6)),
//           ),
//           Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.directions_run,
//                   size: size * 0.3,
//                   color: Colors.redAccent,
//                 ),
//                 ConstText(
//                   text: "LEFT",
//                   fontSize: size * 0.18,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmptyHome(double size, AssetTheme theme) {
//     return SizedBox(
//       width: size,
//       height: size,
//       child: Image.asset(
//         theme.getHomeImage(widget.homeArea),
//         fit: BoxFit.cover,
//       ),
//     );
//   }
// }
