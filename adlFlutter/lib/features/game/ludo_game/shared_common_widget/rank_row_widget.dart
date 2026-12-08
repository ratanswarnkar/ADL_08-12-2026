// ── Rank row in winner popup ──
import 'package:flutter/material.dart';
import '../constant/game_helper/game_helper.dart';
import '../constant/model/player.dart';
import '../res/const_text.dart';

class RankRowWidget extends StatelessWidget {
  final Player player;
  final int? rank;
  final int completedCount;
  final int totalPieces;
  final bool isLeft;

  const RankRowWidget({
    super.key,
    required this.player,
    required this.rank,
    required this.completedCount,
    required this.totalPieces,
    this.isLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    // Rank badge
    Widget rankBadge;
    if (isLeft) {
      rankBadge = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(30),
        ),
        child: const Icon(
          Icons.directions_run,
          color: Colors.redAccent,
          size: 16,
        ),
      );
    } else if (rank == 1) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥇', fontSize: 22)),
      );
    } else if (rank == 2) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥈', fontSize: 22)),
      );
    } else if (rank == 3) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥉', fontSize: 22)),
      );
    } else {
      rankBadge = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(20),
        ),
        child: Center(
          child: ConstText(
            text: rank != null ? '#$rank' : '-',
            color: Colors.white.withAlpha(100),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rank == 1
            ? const Color(0xFFFFD700).withOpacity(0.08)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank == 1
              ? const Color(0xFFFFD700).withOpacity(0.3)
              : color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          rankBadge,
          const SizedBox(width: 12),

          // Color dot
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 4),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Name
          Expanded(
            child: Text(
              isLeft ? '${player.name} (Left)' : player.name,
              style: TextStyle(
                color: isLeft
                    ? Colors.white.withOpacity(0.4)
                    : Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight: rank == 1 ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),

          // Pieces completed
          if (!isLeft)
            Row(
              children: List.generate(totalPieces, (i) {
                final done = i < completedCount;
                return Container(
                  margin: const EdgeInsets.only(left: 3),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? color : color.withAlpha(40),
                    border: Border.all(color: color.withAlpha(90), width: 1),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}
