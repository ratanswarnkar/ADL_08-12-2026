// // ignore_for_file: deprecated_member_use
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../../../../generated/assets.dart';
// import '../../../constant/enum/enum.dart';
// import '../../../constant/game_helper/game_helper.dart';
// import '../../../constant/model/player.dart';
// import '../../../res/const_text.dart';
// import '../../../shared_common_widget/common/app_common_bottom_sheet.dart';
// import '../../../shared_common_widget/common/game_action_btn.dart';
// import '../../provider/offline_game_provider.dart';
// import '../../provider/set_up_provider.dart';
// import '../ludo_offline_screen.dart';
// import 'name_field_widget.dart';
//
// class SetupOfflinePlayerSelectBottomSheet extends StatefulWidget {
//   final GameMode gameMode;
//
//   const SetupOfflinePlayerSelectBottomSheet({
//     super.key,
//     this.gameMode = GameMode.offline,
//   });
//
//   @override
//   State<SetupOfflinePlayerSelectBottomSheet> createState() =>
//       _SetupBottomSheetState();
// }
//
// class _SetupBottomSheetState
//     extends State<SetupOfflinePlayerSelectBottomSheet> {
//   final List<TextEditingController> _nameControllers = List.generate(
//     4,
//     (i) => TextEditingController(text: 'Player ${i + 1}'),
//   );
//
//   bool _canStart(SetupProvider setup) {
//     if (setup.playerCount == 2) return setup.selectedPairPrimary != null;
//     if (setup.playerCount == 3)
//       return setup.threePlayerColors.toSet().length == 3;
//     return true;
//   }
//
//   void _startGame(BuildContext context, SetupProvider setup) {
//     if (!_canStart(setup)) return;
//
//     final colors = setup.finalColors;
//
//     final players = colors.asMap().entries.map((e) {
//       return Player.create(
//         id: 'p${e.key + 1}',
//         name: _nameControllers[e.key].text.trim().isEmpty
//             ? 'Player ${e.key + 1}'
//             : _nameControllers[e.key].text.trim(),
//         color: e.value,
//         isLocalPlayer: widget.gameMode == GameMode.offline ? e.key == 0 : true,
//       );
//     }).toList();
//
//     Navigator.pop(context);
//
//     if (widget.gameMode == GameMode.offline) {
//       context.read<OfflineGameProvider>().startGame(players);
//       Navigator.pushReplacement(
//         context,
//         CupertinoPageRoute(builder: (_) => const LudoOfflineScreen()),
//       );
//     } else {
//       // context.read<OnlineGameProvider>().createRoom(players);
//       // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnlineLobbyScreen()));
//       debugPrint('🌐 Online mode — room creation here');
//     }
//   }
//
//   String _pawnImage(PlayerColor c) {
//     switch (c) {
//       case PlayerColor.red:
//         return Assets.assets.ludo.imagess.pawns.pawnRed.path;
//       case PlayerColor.green:
//         return Assets.assets.ludo.imagess.pawns.pawnGreen.path;
//       case PlayerColor.blue:
//         return Assets.assets.ludo.imagess.pawns.pawnBlue.path;
//       case PlayerColor.yellow:
//         return Assets.assets.ludo.imagess.pawns.pawnYellow.path;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final setup = context.watch<SetupProvider>();
//
//     final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
//     return AppCommonBottomSheet(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           ConstText(
//             text: widget.gameMode == GameMode.offline
//                 ? 'PLAY OFFLINE'
//                 : 'PLAY ONLINE',
//             color: Color(0xFFFFD700),
//             fontSize: 20,
//             fontWeight: FontWeight.w900,
//             letterSpacing: 2,
//           ),
//
//           SizedBox(height: 16),
//
//           // Player Count Tabs: 2P, 3P, 4P
//           _buildPlayerCountTabs(setup),
//
//           SizedBox(height: 20),
//           // _buildContent(setup),
//           Expanded(
//             child: SingleChildScrollView(
//               keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//               child: _buildContent(setup),
//             ),
//           ),
//           const SizedBox(height: 20),
//
//           Align(
//             alignment: AlignmentGeometry.bottomCenter,
//             child: _buildStartButton(context, setup),
//           ),
//
//           SizedBox(
//             height: keyboardHeight > 0
//                 ? 8
//                 : MediaQuery.of(context).padding.bottom + 12,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPlayerCountTabs(SetupProvider setup) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [2, 3, 4].map((count) {
//         final isSelected = setup.playerCount == count;
//         return GestureDetector(
//           onTap: () => setup.selectPlayerCount(count),
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 200),
//             margin: const EdgeInsets.symmetric(horizontal: 6),
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(14),
//               gradient: isSelected
//                   ? const LinearGradient(
//                       colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
//                     )
//                   : null,
//               color: isSelected ? null : Colors.white.withOpacity(0.1),
//               border: Border.all(
//                 color: isSelected
//                     ? Colors.transparent
//                     : Colors.white.withOpacity(0.2),
//                 width: 1.5,
//               ),
//               boxShadow: isSelected
//                   ? [
//                       BoxShadow(
//                         color: const Color(0xFFFFD700).withOpacity(0.4),
//                         blurRadius: 12,
//                         spreadRadius: 1,
//                       ),
//                     ]
//                   : [],
//             ),
//             child: ConstText(
//               text: '${count}P',
//               color: isSelected ? Colors.black : Colors.white70,
//               fontWeight: FontWeight.w900,
//               fontSize: 16,
//               letterSpacing: 1,
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }
//
//   Widget _buildContent(SetupProvider setup) {
//     switch (setup.playerCount) {
//       case 2:
//         return _build2PContent(setup);
//       case 3:
//         return _build3PContent(setup);
//       case 4:
//         return _build4PContent(setup);
//       default:
//         return const SizedBox();
//     }
//   }
//
//   // ── 2P: Pick pair ──
//   Widget _build2PContent(SetupProvider setup) {
//     return Column(
//       children: [
//         const ConstText(
//           text: 'Choose Your Side',
//           color: Colors.white70,
//           fontSize: 14,
//           letterSpacing: 1,
//         ),
//         const SizedBox(height: 16),
//         ...GameHelper.twoPlayerPairs.map((pair) {
//           final primary = pair[0];
//           final secondary = pair[1];
//           final isSelected = setup.selectedPairPrimary == primary;
//           final label =
//               '${GameHelper.colorName(primary)}  vs  ${GameHelper.colorName(secondary)}';
//
//           return Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: _PairCard(
//               colors: pair,
//               label: label,
//               isSelected: isSelected,
//               pawnImageBuilder: _pawnImage,
//               // ✅ GameHelper.uiColorFromPlayerColor
//               colorValueBuilder: GameHelper.uiColorFromPlayerColor,
//               onTap: () => setup.selectTwoPlayerPair(primary),
//             ),
//           );
//         }),
//
//         if (setup.selectedPairPrimary != null) ...[
//           const Divider(color: Colors.white24),
//           const SizedBox(height: 8),
//           const ConstText(
//             text: 'Player Names',
//             color: Colors.white60,
//             fontSize: 13,
//           ),
//           const SizedBox(height: 8),
//           ...setup.finalColors.asMap().entries.map(
//             (e) => Padding(
//               padding: const EdgeInsets.only(bottom: 10),
//               child: NameField(
//                 controller: _nameControllers[e.key],
//                 index: e.key,
//                 pawnImage: _pawnImage(e.value),
//                 accentColor: GameHelper.uiColorFromPlayerColor(e.value),
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//         ],
//       ],
//     );
//   }
//
//   // ─────────────── 3P ───────────────
//   Widget _build3PContent(SetupProvider setup) {
//     return Column(
//       children: [
//         const ConstText(
//           text: 'Choose 3 Colors',
//           color: Colors.white70,
//           fontSize: 14,
//         ),
//         const SizedBox(height: 16),
//
//         ...List.generate(3, (slot) {
//           final selectedColor = setup.threePlayerColors[slot];
//
//           return Padding(
//             padding: const EdgeInsets.only(bottom: 14),
//             child: Row(
//               children: [
//                 ...PlayerColor.values.map((color) {
//                   final isSelected = selectedColor == color;
//                   final usedInOther = setup.threePlayerColors
//                       .asMap()
//                       .entries
//                       .any((e) => e.key != slot && e.value == color);
//                   final accent = GameHelper.uiColorFromPlayerColor(color);
//
//                   return GestureDetector(
//                     onTap: usedInOther
//                         ? null
//                         : () => setup.selectThreePlayerColor(slot, color),
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 150),
//                       width: 46,
//                       height: 46,
//                       margin: const EdgeInsets.only(right: 6),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: isSelected
//                               ? accent
//                               : Colors.white.withOpacity(0.15),
//                           width: isSelected ? 3 : 1.5,
//                         ),
//                         boxShadow: isSelected
//                             ? [
//                                 BoxShadow(
//                                   color: accent.withOpacity(0.6),
//                                   blurRadius: 10,
//                                   spreadRadius: 1,
//                                 ),
//                               ]
//                             : [],
//                         color: Colors.black26,
//                       ),
//                       child: Opacity(
//                         opacity: usedInOther ? 0.2 : 1.0,
//                         child: ClipOval(
//                           child: Padding(
//                             padding: const EdgeInsets.all(5),
//                             child: Image.asset(
//                               _pawnImage(color),
//                               fit: BoxFit.contain,
//                               errorBuilder: (_, __, ___) => Container(
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: accent,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 }),
//
//                 const SizedBox(width: 8),
//
//                 // Name field
//                 Expanded(
//                   child: TextField(
//                     controller: _nameControllers[slot],
//                     style: const TextStyle(color: Colors.white, fontSize: 13),
//                     decoration: InputDecoration(
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 10,
//                       ),
//                       hintText: 'P${slot + 1} Name',
//                       hintStyle: TextStyle(
//                         color: Colors.white.withOpacity(0.3),
//                         fontSize: 13,
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10),
//                         borderSide: BorderSide(
//                           color: GameHelper.uiColorFromPlayerColor(
//                             selectedColor,
//                           ).withOpacity(0.5),
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(10),
//                         borderSide: BorderSide(
//                           color: GameHelper.uiColorFromPlayerColor(
//                             selectedColor,
//                           ),
//                           width: 2,
//                         ),
//                       ),
//                       filled: true,
//                       fillColor: Colors.white.withOpacity(0.05),
//                       prefixIcon: Padding(
//                         padding: const EdgeInsets.all(10),
//                         child: Image.asset(
//                           _pawnImage(selectedColor),
//                           width: 20,
//                           errorBuilder: (_, __, ___) => Icon(
//                             Icons.circle,
//                             color: GameHelper.uiColorFromPlayerColor(
//                               selectedColor,
//                             ),
//                             size: 18,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }),
//
//         const SizedBox(height: 8),
//       ],
//     );
//   }
//
//   // ─────────────── 4P ───────────────
//   Widget _build4PContent(SetupProvider setup) {
//     // ✅ finalColors from SetupProvider (4P = all 4 colors)
//     final colors = setup.finalColors;
//
//     return Column(
//       children: [
//         const Text(
//           'All 4 Players',
//           style: TextStyle(color: Colors.white70, fontSize: 14),
//         ),
//         const SizedBox(height: 16),
//         ...colors.asMap().entries.map(
//           (e) => Padding(
//             padding: const EdgeInsets.only(bottom: 10),
//             child: NameField(
//               controller: _nameControllers[e.key],
//               index: e.key,
//               pawnImage: _pawnImage(e.value),
//               accentColor: GameHelper.uiColorFromPlayerColor(e.value),
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//       ],
//     );
//   }
//
//   Widget _buildStartButton(BuildContext context, SetupProvider setup) {
//     final canStart = _canStart(setup);
//     return GameActionButton(
//       enabled: canStart,
//       onTap: canStart ? () => _startGame(context, setup) : null,
//       text: canStart
//           ? (widget.gameMode == GameMode.offline
//                 ? "🎮 PLAY NOW"
//                 : "🌐 FIND MATCH")
//           : "SELECT TO CONTINUE",
//     );
//   }
// }
//
// class _PairCard extends StatelessWidget {
//   final List<PlayerColor> colors;
//   final String label;
//   final bool isSelected;
//   final VoidCallback onTap;
//   final String Function(PlayerColor) pawnImageBuilder;
//   final Color Function(PlayerColor) colorValueBuilder;
//
//   const _PairCard({
//     required this.colors,
//     required this.label,
//     required this.isSelected,
//     required this.onTap,
//     required this.pawnImageBuilder,
//     required this.colorValueBuilder,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(18),
//           gradient: isSelected
//               ? LinearGradient(
//                   colors: [
//                     colorValueBuilder(colors[0]).withOpacity(0.25),
//                     colorValueBuilder(colors[1]).withOpacity(0.25),
//                   ],
//                 )
//               : null,
//           color: isSelected ? null : Colors.white.withOpacity(0.07),
//           border: Border.all(
//             color: isSelected
//                 ? Colors.white.withOpacity(0.6)
//                 : Colors.white.withOpacity(0.15),
//             width: isSelected ? 2 : 1,
//           ),
//           boxShadow: isSelected
//               ? [
//                   BoxShadow(
//                     color: colorValueBuilder(colors[0]).withOpacity(0.3),
//                     blurRadius: 14,
//                   ),
//                 ]
//               : [],
//         ),
//         child: Row(
//           children: [
//             // Pawn images
//             ...colors.map(
//               (c) => Container(
//                 width: 44,
//                 height: 44,
//                 margin: const EdgeInsets.only(right: 8),
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: colorValueBuilder(c), width: 2.5),
//                   boxShadow: isSelected
//                       ? [
//                           BoxShadow(
//                             color: colorValueBuilder(c).withOpacity(0.5),
//                             blurRadius: 8,
//                           ),
//                         ]
//                       : [],
//                   color: Colors.black26,
//                 ),
//                 child: ClipOval(
//                   child: Padding(
//                     padding: const EdgeInsets.all(4),
//                     child: Image.asset(
//                       pawnImageBuilder(c),
//                       fit: BoxFit.contain,
//                       errorBuilder: (_, __, ___) => Container(
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: colorValueBuilder(c),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(width: 8),
//
//             Text(
//               label,
//               style: TextStyle(
//                 color: isSelected ? Colors.white : Colors.white60,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 15,
//               ),
//             ),
//
//             const Spacer(),
//
//             AnimatedScale(
//               scale: isSelected ? 1.0 : 0.0,
//               duration: const Duration(milliseconds: 200),
//               curve: Curves.elasticOut,
//               child: Container(
//                 width: 26,
//                 height: 26,
//                 decoration: const BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Color(0xFFFFD700),
//                 ),
//                 child: const Icon(Icons.check, size: 16, color: Colors.black),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
