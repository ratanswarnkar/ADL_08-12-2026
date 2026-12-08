import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../offline/provider/theme_provider.dart';
import '../board/board_cell.dart';
import '../board/board_config.dart';
import '../enum/enum.dart';

class BoardCellWidget extends StatelessWidget {
  final BoardCell cell;
  const BoardCellWidget({super.key, required this.cell});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AssetThemeService>().theme;

    Widget background = const SizedBox();

    switch (cell.type) {
      // case CellType.homeArea:
      //   background = Image.asset(
      //     theme.getHomeImage(cell.homeArea!),
      //     fit: BoxFit.fill,
      //   );
      //   break;

      case CellType.homePath:
        background = Image.asset(
          theme.getPathImage(cell.homeArea!),
          fit: BoxFit.cover,
        );
        break;

      case CellType.homeStop:
        background = Image.asset(
          theme.homeStop(cell.homeArea!),
          fit: BoxFit.cover,
        );
        break;

      case CellType.commonStop:
        background = Image.asset(theme.commonStop, fit: BoxFit.cover);
        break;

      case CellType.movementPath:
        background = Container(color: theme.pathColor);
        break;

      default:
        background = const SizedBox();
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Colors.black,
            width: BoardConfig.cellBorderWidth,
          ),
          bottom: BorderSide(
            color: Colors.black,
            width: BoardConfig.cellBorderWidth,
          ),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: background),
          // Center(
          //   child: Text(
          //     '${cell.position}',
          //     style: const TextStyle(
          //       fontSize: 8,
          //       color: Colors.red,
          //     ),
          //   ),
          // ),
          // PieceStack(cellPosition: cell.position),
        ],
      ),
    );
  }
}
