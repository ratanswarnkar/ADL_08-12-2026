// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import 'package:flutter/cupertino.dart';
//
// import '../../../constant/enum/enum.dart';
// import '../../../res/const_text.dart';
// import '../../../shared_common_widget/common/game_winner_popup.dart';
// import '../../../ui/ludo_home_screen.dart';
// import '../../provider/offline_game_provider.dart';
//
// // ════════════════════════════════════════════════════════════════
// // GameOfflineWinnerPopUp
// // Shared GameWinnerPopUp ko OfflineGameProvider data deta hai
// // ════════════════════════════════════════════════════════════════
// class GameOfflineWinnerPopUp extends StatelessWidget {
//   const GameOfflineWinnerPopUp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//     final all = game.players;
//
//     final ranked = all.where((p) => game.getRankOf(p.color) != null).toList()
//       ..sort(
//         (a, b) => game.getRankOf(a.color)!.compareTo(game.getRankOf(b.color)!),
//       );
//
//     final unranked = all
//         .where((p) => game.getRankOf(p.color) == null && !p.hasLeft)
//         .toList();
//
//     final left = all.where((p) => p.hasLeft).toList();
//
//     return GameWinnerPopUp(
//       ranked: ranked,
//       unranked: unranked,
//       leftPlayers: left,
//       getRank: (p) => game.getRankOf(p.color),
//       showHostBadge: false,
//       primaryLabel: 'Rematch',
//       primaryIcon: Icons.replay_rounded,
//       onPrimary: () => game.resetGame(),
//       onHome: () => Navigator.pushReplacement(
//         context,
//         CupertinoPageRoute(builder: (_) => const LudoHomeScreen()),
//       ),
//     );
//   }
// }
//
// class GameStatusBar extends StatelessWidget {
//   const GameStatusBar({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//     if (!game.isGameStarted) return ConstText(text: 'Starting game...');
//     if (game.phase == GamePhase.gameOver) return const SizedBox();
//     return const SizedBox();
//   }
// }
