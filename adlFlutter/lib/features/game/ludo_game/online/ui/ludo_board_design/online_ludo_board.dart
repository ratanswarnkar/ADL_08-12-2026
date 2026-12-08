import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../generated/assets.dart';
import '../../../constant/board/board_config.dart';
import '../../../constant/board/board_structure.dart';
import '../../../constant/enum/enum.dart';
import '../../../constant/game_helper/game_helper.dart';
import '../../../constant/widget/board_cell_widget.dart';
import '../../../offline/provider/theme_provider.dart';
import '../../provider/online_game_provider.dart';
import '../dice/online_dice_layer.dart';
import '../pawn/online_pawn_layer.dart';
import 'online_ludo_home_layout.dart';

// ================================================================

class OnlineLudoBoard extends StatefulWidget {
  const OnlineLudoBoard({super.key});

  @override
  State<OnlineLudoBoard> createState() => _OnlineLudoBoardState();
}

class _OnlineLudoBoardState extends State<OnlineLudoBoard> {
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AssetThemeService>().theme;
    final game = context.watch<OnlineGameProvider>();

    final cells = BoardStructure.getAllCells();

    final localPlayer = game.players.cast<dynamic>().firstWhere(
      (p) => p.isLocalPlayer,
      orElse: () => null,
    );

    final localColor = localPlayer?.color as PlayerColor?;
    final rotationAngle = GameHelper.getBoardRotationAngle(localColor);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = BoardConfig.calculateBoardSize(
          constraints.maxWidth / 1.15,
          constraints.maxHeight,
        );

        return Center(
          child: SizedBox(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: rotationAngle,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: theme.backgroundColor,
                      border: Border.all(
                        color: theme.boardBorderColor,
                        width: 3,
                      ),
                      image: DecorationImage(
                        image: AssetImage(
                          Assets.assets.ludo.imagess.boards.classicBoard.path,
                        ),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Stack(
                        children: [
                          GridView.count(
                            crossAxisCount: BoardConfig.boardSize,
                            crossAxisSpacing: 0,
                            mainAxisSpacing: 0,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            children: cells
                                .map((cell) => BoardCellWidget(cell: cell))
                                .toList(),
                          ),
                          OnlineLudoHomeLayout(boardSize: size, theme: theme),
                          OnlinePawnLayer(boardSize: size),
                        ],
                      ),
                    ),
                  ),
                ),
                OnlineDiceLayer(boardSize: 0, localColor: localColor),
              ],
            ),
          ),
        );
      },
    );
  }
}
