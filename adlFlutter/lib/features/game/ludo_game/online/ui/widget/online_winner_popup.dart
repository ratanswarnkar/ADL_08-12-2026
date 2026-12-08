// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../helper/ludo_navigation_helper.dart';
import '../../../shared_common_widget/common/game_winner_popup.dart';
import '../../provider/online_game_provider.dart';

class OnlineWinnerPopUp extends StatelessWidget {
  const OnlineWinnerPopUp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final all = game.players;

    final ranked = all.where((p) => game.getRankOf(p.id) != null).toList()
      ..sort((a, b) => game.getRankOf(a.id)!.compareTo(game.getRankOf(b.id)!));

    final unranked = all
        .where((p) => game.getRankOf(p.id) == null && !p.hasLeft)
        .toList();

    final left = all.where((p) => p.hasLeft).toList();

    void leaveAndGoHome() {
      final userId = game.localPlayer?.id ?? game.players.firstOrNull?.id;
      game.leaveRoom(userId);
      if (!context.mounted) return;
      exitLudoToAppHome(context);
    }

    return GameWinnerPopUp(
      ranked: ranked,
      unranked: unranked,
      leftPlayers: left,
      getRank: (p) => game.getRankOf(p.id),
      winAmount: game.winAmount,
      prizePool: game.prizePool,
      getWinAmount: (p) => game.winAmountOf(p.id),
      onHome: leaveAndGoHome,
    );
  }
}
