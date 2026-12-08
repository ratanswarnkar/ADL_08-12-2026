// import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../constant/enum/enum.dart';
// import '../../../constant/game_helper/bot_ai_service/bot_ai.dart';
// import '../../../constant/game_helper/game_helper.dart';
// import '../../../constant/model/player.dart';
// import '../../../res/const_text.dart';
// import '../../../shared_common_widget/common/app_common_bottom_sheet.dart';
// import '../../../shared_common_widget/common/game_action_btn.dart';
// import '../../provider/offline_game_provider.dart';
// import '../ludo_offline_screen.dart';
//
// class PlayWithComputerSheet extends StatefulWidget {
//   const PlayWithComputerSheet({super.key});
//
//   @override
//   State<PlayWithComputerSheet> createState() => _PlayWithComputerSheetState();
// }
//
// class _PlayWithComputerSheetState extends State<PlayWithComputerSheet> {
//   BotDifficulty? _difficulty;
//   int? _playerCount; // 2 or 4
//
//   // ── Build players based on selection ──
//   List<Player> _buildPlayers() {
//     final d = _difficulty!;
//     if (_playerCount == 2) {
//       return [
//         Player.create(
//           id: 'p1',
//           name: 'You',
//           color: PlayerColor.red,
//           type: PlayerType.human,
//           isLocalPlayer: true,
//         ),
//         Player.create(
//           id: 'p2',
//           name: 'Computer',
//           color: PlayerColor.yellow,
//           type: PlayerType.bot,
//           isLocalPlayer: false,
//           botDifficulty: d,
//         ),
//       ];
//     }
//     // 4P
//     return [
//       Player.create(
//         id: 'p1',
//         name: 'You',
//         color: PlayerColor.blue,
//         type: PlayerType.human,
//         isLocalPlayer: true,
//       ),
//       Player.create(
//         id: 'p2',
//         name: 'Computer 1',
//         color: PlayerColor.red,
//         type: PlayerType.bot,
//         isLocalPlayer: false,
//         botDifficulty: d,
//       ),
//       Player.create(
//         id: 'p3',
//         name: 'Computer 2',
//         color: PlayerColor.green,
//         type: PlayerType.bot,
//         isLocalPlayer: false,
//         botDifficulty: d,
//       ),
//       Player.create(
//         id: 'p4',
//         name: 'Computer 3',
//         color: PlayerColor.yellow,
//         type: PlayerType.bot,
//         isLocalPlayer: false,
//         botDifficulty: d,
//       ),
//     ];
//   }
//
//   void _startGame(BuildContext context) {
//     if (_difficulty == null || _playerCount == null) return;
//     final players = _buildPlayers();
//     Navigator.pop(context);
//     context.read<OfflineGameProvider>().startGame(players);
//     Navigator.pushReplacement(
//       context,
//       CupertinoPageRoute(builder: (_) => const LudoOfflineScreen()),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final canStart = _difficulty != null && _playerCount != null;
//
//     return AppCommonBottomSheet(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           // ── Title ──
//           Center(
//             child: ConstText(
//               text: '🤖  Play with Computer',
//               color: Color(0xFFFFD700),
//               fontSize: 17,
//               fontWeight: FontWeight.w900,
//               letterSpacing: 1.2,
//             ),
//           ),
//
//           const SizedBox(height: 16),
//
//           // ── Step 1: Difficulty ──
//           _StepLabel(
//             number: '1',
//             text: 'Choose Difficulty',
//             done: _difficulty != null,
//           ),
//           const SizedBox(height: 10),
//           _DifficultyRow(
//             selected: _difficulty,
//             onSelect: (d) => setState(() => _difficulty = d),
//           ),
//
//           const SizedBox(height: 16),
//
//           // ── Step 2: Player Count (visible always, disabled until step1 done) ──
//           _StepLabel(
//             number: '2',
//             text: 'Choose Players',
//             done: _playerCount != null,
//           ),
//           const SizedBox(height: 10),
//           AnimatedOpacity(
//             opacity: _difficulty != null ? 1.0 : 0.35,
//             duration: const Duration(milliseconds: 250),
//             child: IgnorePointer(
//               ignoring: _difficulty == null,
//               child: _PlayerCountRow(
//                 selected: _playerCount,
//                 onSelect: (c) => setState(() => _playerCount = c),
//               ),
//             ),
//           ),
//
//           // ── Preview (after both selected) ──
//           AnimatedSize(
//             duration: const Duration(milliseconds: 280),
//             curve: Curves.easeOutBack,
//             child: canStart
//                 ? Padding(
//                     padding: const EdgeInsets.only(top: 18),
//                     child: _PlayerPreview(players: _buildPlayers()),
//                   )
//                 : const SizedBox.shrink(),
//           ),
//
//           const SizedBox(height: 18),
//
//           // ── Start button ──
//           GameActionButton(
//             text: 'START GAME',
//             enabled: canStart,
//             onTap: canStart ? () => _startGame(context) : null,
//           ),
//
//           SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
//         ],
//       ),
//     );
//   }
// }
//
// // ================================================================
// // Difficulty Row
// // ================================================================
// class _DifficultyRow extends StatelessWidget {
//   final BotDifficulty? selected;
//   final ValueChanged<BotDifficulty> onSelect;
//
//   const _DifficultyRow({required this.selected, required this.onSelect});
//
//   @override
//   Widget build(BuildContext context) {
//     const configs = [
//       (BotDifficulty.easy, '😊', 'Easy', Color(0xFF4CAF50)),
//       (BotDifficulty.medium, '🎯', 'Medium', Color(0xFFFFB300)),
//       (BotDifficulty.hard, '🔥', 'Hard', Color(0xFFEF5350)),
//     ];
//
//     return Row(
//       children: configs.map((cfg) {
//         final (diff, emoji, label, color) = cfg;
//         final isSelected = selected == diff;
//
//         return Expanded(
//           child: GestureDetector(
//             onTap: () => onSelect(diff),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               margin: const EdgeInsets.symmetric(horizontal: 5),
//               padding: const EdgeInsets.symmetric(vertical: 07),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(14),
//                 color: isSelected
//                     ? color.withOpacity(0.18)
//                     : Colors.white.withOpacity(0.06),
//                 border: Border.all(
//                   color: isSelected ? color : Colors.white.withOpacity(0.12),
//                   width: isSelected ? 2 : 1,
//                 ),
//                 boxShadow: isSelected
//                     ? [
//                         BoxShadow(
//                           color: color.withOpacity(0.30),
//                           blurRadius: 12,
//                         ),
//                       ]
//                     : [],
//               ),
//               child: Column(
//                 children: [
//                   ConstText(text: emoji, fontSize: 22),
//                   const SizedBox(height: 4),
//                   ConstText(
//                     text: label,
//                     color: isSelected ? color : Colors.white54,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }
// }
//
// // ================================================================
// // Player Count Row: 2P / 4P
// // ================================================================
// class _PlayerCountRow extends StatelessWidget {
//   final int? selected;
//   final ValueChanged<int> onSelect;
//
//   const _PlayerCountRow({required this.selected, required this.onSelect});
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         _CountCard(
//           count: 2,
//           subtitle: 'You  vs  1 Bot',
//           isSelected: selected == 2,
//           onTap: () => onSelect(2),
//         ),
//         const SizedBox(width: 12),
//         _CountCard(
//           count: 4,
//           subtitle: 'You  vs  3 Bots',
//           isSelected: selected == 4,
//           onTap: () => onSelect(4),
//         ),
//       ],
//     );
//   }
// }
//
// class _CountCard extends StatelessWidget {
//   final int count;
//   final String subtitle;
//   final bool isSelected;
//   final VoidCallback onTap;
//
//   const _CountCard({
//     required this.count,
//     required this.subtitle,
//     required this.isSelected,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(16),
//             gradient: isSelected
//                 ? const LinearGradient(
//                     colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
//                   )
//                 : null,
//             color: isSelected ? null : Colors.white.withOpacity(0.06),
//             border: Border.all(
//               color: isSelected
//                   ? Colors.transparent
//                   : Colors.white.withOpacity(0.12),
//               width: 1,
//             ),
//             boxShadow: isSelected
//                 ? [
//                     BoxShadow(
//                       color: const Color(0xFFFFD700).withOpacity(0.35),
//                       blurRadius: 14,
//                     ),
//                   ]
//                 : [],
//           ),
//           child: Column(
//             children: [
//               ConstText(
//                 text: '${count}P',
//                 color: isSelected ? Colors.black : Colors.white,
//                 fontSize: 22,
//                 fontWeight: FontWeight.w900,
//               ),
//               const SizedBox(height: 4),
//               ConstText(
//                 text: subtitle,
//                 color: isSelected ? Colors.black54 : Colors.white38,
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // ================================================================
// // Player Preview — players ka list
// // ================================================================
// class _PlayerPreview extends StatelessWidget {
//   final List<Player> players;
//   const _PlayerPreview({required this.players});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.10)),
//       ),
//       child: Column(
//         children: players.map((p) {
//           final accent = GameHelper.uiColorFromPlayerColor(p.color);
//           final isBot = p.type == PlayerType.bot;
//
//           return Padding(
//             padding: const EdgeInsets.only(bottom: 8),
//             child: Row(
//               children: [
//                 // Pawn
//                 Container(
//                   width: 34,
//                   height: 34,
//                   padding: const EdgeInsets.all(5),
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: accent.withOpacity(0.15),
//                     border: Border.all(
//                       color: accent.withOpacity(0.5),
//                       width: 1.5,
//                     ),
//                   ),
//                   child: Image.asset(
//                     GameHelper().pawnImage(p.color),
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 // Name
//                 Expanded(
//                   child: ConstText(
//                     text: p.name,
//                     color: Colors.white,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 // Badge
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: isBot
//                         ? Colors.orange.withOpacity(0.12)
//                         : Colors.blue.withOpacity(0.12),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(
//                       color: isBot
//                           ? Colors.orange.withOpacity(0.4)
//                           : Colors.blueAccent.withOpacity(0.5),
//                     ),
//                   ),
//                   child: ConstText(
//                     text: isBot ? '🤖 Bot' : '👤 You',
//                     color: isBot ? Colors.orangeAccent : Colors.lightBlueAccent,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }
//
// // ================================================================
// // Step label widget
// // ================================================================
// class _StepLabel extends StatelessWidget {
//   final String number;
//   final String text;
//   final bool done;
//
//   const _StepLabel({
//     required this.number,
//     required this.text,
//     required this.done,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           width: 24,
//           height: 24,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: done ? const Color(0xFFFFD700) : Colors.white24,
//           ),
//           child: Center(
//             child: done
//                 ? const Icon(Icons.check_rounded, size: 14, color: Colors.black)
//                 : ConstText(
//                     text: number,
//                     color: Colors.white,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w800,
//                   ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         ConstText(
//           text: text,
//           color: done ? Colors.white : Colors.white60,
//           fontSize: 14,
//           fontWeight: FontWeight.w700,
//         ),
//       ],
//     );
//   }
// }
