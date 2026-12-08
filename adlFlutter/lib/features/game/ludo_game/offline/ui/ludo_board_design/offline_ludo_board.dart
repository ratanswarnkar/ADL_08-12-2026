// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// import 'package:provider/provider.dart';
//
// import '../../../../../../generated/assets.dart';
// import '../../../constant/board/board_config.dart';
// import '../../../constant/board/board_structure.dart';
// import '../../../constant/widget/board_cell_widget.dart';
// import '../../provider/theme_provider.dart';
// import '../dice/offline_dice_layer.dart';
// import 'offline_ludo_home_layout.dart';
// import 'offline_pawn_layer.dart';
//
// class LudoBoard extends StatefulWidget {
//   const LudoBoard({super.key});
//
//   @override
//   State<LudoBoard> createState() => _LudoBoardState();
// }
//
// class _LudoBoardState extends State<LudoBoard> {
//   @override
//   Widget build(BuildContext context) {
//     final theme = context.watch<AssetThemeService>().theme;
//     final cells = BoardStructure.getAllCells();
//
//     final size = BoardConfig.calculateBoardSize(
//       MediaQuery.of(context).size.width,
//       MediaQuery.of(context).size.height,
//     );
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final size = BoardConfig.calculateBoardSize(
//           constraints.maxWidth,
//           constraints.maxHeight,
//         );
//         return Center(
//           child: Stack(
//             clipBehavior: Clip.none,
//             alignment: Alignment.center,
//             children: [
//               Container(
//                 width: size,
//                 height: size,
//                 // padding: const EdgeInsets.all(BoardConfig.boardPadding),
//                 decoration: BoxDecoration(
//                   color: theme.backgroundColor,
//                   // borderRadius: BorderRadius.circular(18),
//                   // color: Colors.black,
//                   border: Border.all(color: theme.boardBorderColor, width: 3),
//                   image: DecorationImage(
//                     image: AssetImage(
//                       Assets.assets.ludo.imagess.boards.classicBoard.path,
//                     ),
//                     fit: BoxFit.fill,
//                   ),
//                 ),
//                 child: AspectRatio(
//                   aspectRatio: 1,
//                   child: Stack(
//                     children: [
//                       GridView.count(
//                         crossAxisCount: BoardConfig.boardSize,
//                         crossAxisSpacing: 0,
//                         mainAxisSpacing: 0,
//                         physics: const NeverScrollableScrollPhysics(),
//                         shrinkWrap: true,
//                         padding: EdgeInsets.zero,
//                         children: cells
//                             .map((cell) => BoardCellWidget(cell: cell))
//                             .toList(),
//                       ),
//                       OfflineLudoHomeLayout(boardSize: size, theme: theme),
//                       OfflinePawnLayer(boardSize: size),
//                     ],
//                   ),
//                 ),
//               ),
//               OfflineDiceOverlay(boardSize: size),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
