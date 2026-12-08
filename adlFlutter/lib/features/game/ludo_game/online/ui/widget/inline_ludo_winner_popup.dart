// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared_common_widget/common/game_winner_popup.dart';
import '../../provider/online_game_provider.dart';

/// Winner popup specifically for inline Ludo in voice party.
/// On exit, it calls [leaveRoomForVoicePartyExit] instead of navigating away.
class InlineLudoWinnerPopUp extends StatelessWidget {
  final String? roomCodeOverride;
  final VoidCallback? onExit;

  const InlineLudoWinnerPopUp({
    super.key,
    this.roomCodeOverride,
    this.onExit,
  });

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

    void leaveInlineGame() {
      final userId = game.localPlayer?.id ?? game.players.firstOrNull?.id;
      game.leaveRoomForVoicePartyExit(
        userId?.toString(),
        roomCodeOverride: roomCodeOverride,
      );
      
      // Notify voice party to clear the game UI
      onExit?.call();
    }

    return GameWinnerPopUp(
      ranked: ranked,
      unranked: unranked,
      leftPlayers: left,
      getRank: (p) => game.getRankOf(p.id),
      winAmount: game.winAmount,
      prizePool: game.prizePool,
      getWinAmount: (p) => game.winAmountOf(p.id),
      onHome: leaveInlineGame,
    );
  }
}
