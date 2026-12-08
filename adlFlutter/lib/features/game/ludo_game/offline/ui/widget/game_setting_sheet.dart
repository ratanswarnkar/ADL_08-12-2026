// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:grandMastii/core/utils/app_sizing.dart';
// import 'package:provider/provider.dart';
//
// import '../../../constant/audio/audio_service.dart';
// import '../../../constant/game_helper/game_helper.dart';
// import '../../../constant/model/player.dart';
// import '../../../res/const_text.dart';
// import '../../../shared_common_widget/game_setting_toggle_btn_widget.dart';
// import '../../../ui/ludo_home_screen.dart';
// import '../../provider/offline_game_provider.dart';
//
// // ─────────────────────────────────────────────
// // GAME OPTIONS BOTTOM SHEET
// // ─────────────────────────────────────────────
//
// class GameOfflineSettingSheet extends StatefulWidget {
//   const GameOfflineSettingSheet({super.key});
//
//   @override
//   State<GameOfflineSettingSheet> createState() =>
//       _GameOfflineSettingSheetState();
// }
//
// class _GameOfflineSettingSheetState extends State<GameOfflineSettingSheet> {
//   final _audio = AudioService.instance;
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//     final activePlayers = game.players
//         .where((p) => !p.hasLeft && !p.hasWon)
//         .toList();
//
//     return Container(
//       padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
//       decoration: const BoxDecoration(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [Color(0xFF162955), Color(0xFF0A1628)],
//         ),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Handle
//           Container(
//             margin: const EdgeInsets.only(top: 12, bottom: 12),
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: Colors.white.withAlpha(50),
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           // Title
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF1E88E5).withAlpha(40),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(
//                   Icons.settings_rounded,
//                   color: Color(0xFF64B5F6),
//                   size: ScreenSize.height * 0.06,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               const ConstText(
//                 text: 'Game Options',
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: 0.5,
//               ),
//             ],
//           ),
//
//           SizedBox(height: ScreenSize.height * 0.01),
//
//           // ── PLAYER LEAVE SECTION ──
//           if (activePlayers.isNotEmpty) ...[
//             Align(
//               alignment: Alignment.centerLeft,
//               child: ConstText(
//                 text: 'PLAYER LEAVE',
//                 color: Colors.white.withAlpha(120),
//                 fontSize: 12,
//                 fontWeight: FontWeight.w900,
//                 letterSpacing: 1.5,
//               ),
//             ),
//             SizedBox(height: ScreenSize.height * 0.015),
//             ...activePlayers.map((p) => _PlayerLeaveRow(player: p)),
//             SizedBox(height: ScreenSize.height * 0.007),
//             Divider(color: Colors.white.withAlpha(30)),
//             SizedBox(height: ScreenSize.height * 0.006),
//           ],
//
//           // ── SOUND SECTION ──
//           Align(
//             alignment: Alignment.centerLeft,
//             child: ConstText(
//               text: 'SOUND',
//               color: Colors.white.withAlpha(90),
//               fontSize: 12,
//               fontWeight: FontWeight.w900,
//               letterSpacing: 1.5,
//             ),
//           ),
//           SizedBox(height: ScreenSize.height * 0.01),
//           AudioToggleTile(
//             icon: _audio.bgMusicEnabled
//                 ? Icons.music_note_rounded
//                 : Icons.music_off_rounded,
//             iconColor: const Color(0xFF7C6AF7),
//             label: 'Background Music',
//             isEnabled: _audio.bgMusicEnabled,
//             onToggle: () async {
//               AudioService.instance.playButtonSound();
//               await _audio.toggleBgMusic();
//               // setState(() {});
//             },
//           ),
//
//           SizedBox(height: ScreenSize.height * 0.01),
//
//           // Sound Effects toggle
//           AudioToggleTile(
//             icon: _audio.soundEnabled
//                 ? Icons.volume_up_rounded
//                 : Icons.volume_off_rounded,
//             iconColor: const Color(0xFF4CAF50),
//             label: 'Sound Effects',
//             isEnabled: _audio.soundEnabled,
//             onToggle: () async {
//               // Sound band hone se pehle ek baar sound bajao
//               if (!_audio.soundEnabled) {
//                 // already off tha — on ho raha hai
//                 await _audio.toggleSound();
//                 AudioService.instance.playButtonSound();
//               } else {
//                 // on tha — band ho raha hai, pehle sound phir band
//                 AudioService.instance.playButtonSound();
//                 await Future.delayed(const Duration(milliseconds: 150));
//                 await _audio.toggleSound();
//               }
//               setState(() {});
//             },
//           ),
//
//           SizedBox(height: ScreenSize.height * 0.011),
//           Divider(color: Colors.white.withAlpha(30)),
//           SizedBox(height: ScreenSize.height * 0.006),
//
//           Align(
//             alignment: Alignment.centerLeft,
//             child: ConstText(
//               text: 'ACTIONS',
//               color: Colors.white.withAlpha(90),
//               fontSize: 12,
//               fontWeight: FontWeight.w900,
//               letterSpacing: 1.5,
//             ),
//           ),
//           SizedBox(height: ScreenSize.height * 0.01),
//
//           // Restart
//           OptionTile(
//             icon: Icons.restart_alt_rounded,
//             label: 'Restart Game',
//             color: const Color(0xFF42A5F5),
//             onTap: () {
//               Navigator.pop(context);
//               game.resetGame();
//             },
//           ),
//
//           SizedBox(height: ScreenSize.height * 0.015),
//
//           // Exit to home
//           OptionTile(
//             icon: Icons.home_rounded,
//             label: 'Exit to Home',
//             color: const Color(0xFFEF5350),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.pushReplacement(
//                 context,
//                 CupertinoPageRoute(builder: (context) => LudoHomeScreen()),
//               );
//               // Navigator.of(context).popUntil((route) => route.isFirst);
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Player leave row ──
// class _PlayerLeaveRow extends StatelessWidget {
//   final Player player;
//   const _PlayerLeaveRow({required this.player});
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.read<OfflineGameProvider>();
//     final color = GameHelper.uiColorFromPlayerColor(player.color);
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 08),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.3), width: 1),
//       ),
//       child: Row(
//         children: [
//           // Color dot
//           Container(
//             width: 10,
//             height: 10,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: color,
//               boxShadow: [
//                 BoxShadow(color: color.withOpacity(0.5), blurRadius: 6),
//               ],
//             ),
//           ),
//           const SizedBox(width: 10),
//           ConstText(
//             text: player.name,
//             color: Colors.white,
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//           ),
//           const Spacer(),
//           // Leave button
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(context);
//               game.playerLeave(player.color);
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.red.withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: Colors.red.withOpacity(0.5),
//                   width: 1,
//                 ),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: const [
//                   Icon(
//                     Icons.exit_to_app_rounded,
//                     color: Colors.redAccent,
//                     size: 14,
//                   ),
//                   SizedBox(width: 4),
//                   ConstText(
//                     text: 'Leave',
//                     color: Colors.redAccent,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
