// import 'package:flutter/material.dart';
// import 'package:grandMastii/core/utils/app_sizing.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
// import 'package:grandMastii/features/game/controller/chess_online_game_controller.dart';
// import 'package:grandMastii/features/game/components/dead_piece.dart';
// import 'package:grandMastii/features/game/components/square.dart';
// import 'package:grandMastii/features/game/helper/helper_methods.dart';
// import 'package:grandMastii/features/game/services/theme_managing_service.dart';
// import 'package:grandMastii/generated/assets.dart';
// import 'package:provider/provider.dart';
//
// /// Online chess after both players matched on [WaitingScreen].
// /// Uses socket `makeMove` / `moveMade` and wood board assets under [assets/game/chess_board/].
// class ChessOnlinePlayScreen extends StatelessWidget {
//   const ChessOnlinePlayScreen({
//     super.key,
//     required this.roomId,
//     required this.myUserId,
//     required this.players,
//     required this.turnPlayerId,
//     required this.isWhiteTurn,
//   });
//
//   final String roomId;
//   final String myUserId;
//   final List<Map<String, dynamic>> players;
//   final String? turnPlayerId;
//   final bool isWhiteTurn;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => GameThemeService()),
//         ChangeNotifierProvider(
//           create: (_) => ChessOnlineGameController(
//             roomId: roomId,
//             myUserId: myUserId,
//             players: players,
//             initialIsWhiteTurn: isWhiteTurn,
//             initialTurnPlayerId: turnPlayerId,
//           ),
//         ),
//       ],
//       child: const _ChessOnlinePlayScaffold(),
//     );
//   }
// }
//
// class _ChessOnlinePlayScaffold extends StatefulWidget {
//   const _ChessOnlinePlayScaffold();
//
//   @override
//   State<_ChessOnlinePlayScaffold> createState() =>
//       _ChessOnlinePlayScaffoldState();
// }
//
// class _ChessOnlinePlayScaffoldState extends State<_ChessOnlinePlayScaffold> {
//   ChessOnlineGameController? _game;
//   String? _localAvatarUrl;
//   bool _gameEndPopupHandled = false;
//
//   Map<String, dynamic>? _meEntry(ChessOnlineGameController game) {
//     final pd = game.liveGameData?['playerData'] as List?;
//     if (pd == null) return null;
//     final my = game.myUserId.trim();
//     for (final e in pd) {
//       if (e is Map && e['userId']?.toString().trim() == my) {
//         return Map<String, dynamic>.from(e);
//       }
//     }
//     return null;
//   }
//
//   Map<String, dynamic>? _oppEntry(ChessOnlineGameController game) {
//     final pd = game.liveGameData?['playerData'] as List?;
//     if (pd == null) return null;
//     final my = game.myUserId.trim();
//     for (final e in pd) {
//       if (e is Map && e['userId']?.toString().trim() != my) {
//         return Map<String, dynamic>.from(e);
//       }
//     }
//     return null;
//   }
//
//   String? _avatarFromMap(Map<String, dynamic>? p) {
//     if (p == null) return null;
//     for (final k in [
//       'avatar_url',
//       'avatarUrl',
//       'avatar',
//       'imageUrl',
//       'image',
//       'photo',
//     ]) {
//       final v = p[k];
//       if (v is String && v.isNotEmpty) return v;
//     }
//     return null;
//   }
//
//   Widget _topOwnerBar(ChessOnlineGameController game) {
//     final me = _meEntry(game);
//     final name = me?['name']?.toString() ?? 'You';
//     final id = me?['userId']?.toString() ?? game.myUserId;
//     final avatar = _avatarFromMap(me) ?? _localAvatarUrl;
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         decoration: BoxDecoration(
//           color: Colors.black.withValues(alpha: 0.28),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.white24),
//         ),
//         child: SizedBox(
//           height: 72,
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: Align(
//                   alignment: Alignment.centerLeft,
//                   child: _OnlinePlayerTile(
//                     alignEnd: false,
//                     name: name,
//                     userId: id,
//                     imageUrl: avatar,
//                   ),
//                 ),
//               ),
//               // _turnTimerSlot(game.isMyTurn),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Fifty-move countdown (half-moves without pawn/capture). Visible so “ghost” logic isn’t hidden.
//   Widget _quietHalfmoveBar(ChessOnlineGameController game) {
//     if (game.shouldShowEndPopup) return const SizedBox.shrink();
//     final h = game.halfmoveClock;
//     final warm = h >= 80;
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
//       child: DecoratedBox(
//         decoration: BoxDecoration(
//           color: Colors.black.withValues(alpha: 0.22),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: warm ? Colors.amber.withValues(alpha: 0.55) : Colors.white24,
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.hourglass_empty_rounded,
//                 size: 16,
//                 color: warm
//                     ? Colors.amberAccent
//                     : AppColor.white.withValues(alpha: 0.65),
//               ),
//               const SizedBox(width: 8),
//               Flexible(
//                 child: Text(
//                   'Quiet moves: $h / 100  ·  draw if no pawn move or capture for 100 half-moves',
//                   textAlign: TextAlign.center,
//                   maxLines: 2,
//                   style: TextStyle(
//                     color: warm
//                         ? Colors.amber.shade100
//                         : AppColor.white.withValues(alpha: 0.78),
//                     fontSize: 11.5,
//                     height: 1.25,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Banner: server `check` pulse + local rules ([ChessOnlineGameController.showCheckBanner]).
//   Widget _checkBanner(ChessOnlineGameController game) {
//     if (!game.showCheckBanner) {
//       return const SizedBox.shrink();
//     }
//     final colour = game.isWhiteTurn ? 'White' : 'Black';
//     final name = game.isWhiteTurn
//         ? game.whitePlayerName()
//         : game.blackPlayerName();
//     final msg = game.isMyTurn ? 'Move out of check.' : '';
//     final ks = game.socketCheckedKingSquare;
//     final posLine = ks != null && ks.length >= 2
//         ? 'King sq ${chessSquareToAlgebraic(ks[0], ks[1])}'
//         : '';
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
//       child: DecoratedBox(
//         decoration: BoxDecoration(
//           color: const Color(0xFF5D1010),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: Colors.deepOrange, width: 2),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withValues(alpha: 0.45),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Text(
//                 'CHECK',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 19,
//                   fontWeight: FontWeight.w800,
//                   color: Colors.orange.shade200,
//                   letterSpacing: 2,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 '$colour · $name',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               if (posLine.isNotEmpty)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 4),
//                   child: Text(
//                     posLine,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white.withValues(alpha: 0.82),
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               if (msg.isNotEmpty)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 8),
//                   child: Text(
//                     msg,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white.withValues(alpha: 0.85),
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _bottomOpponentBar(ChessOnlineGameController game) {
//     final opp = _oppEntry(game);
//     final name = opp?['name']?.toString() ?? 'Opponent';
//     final id = opp?['userId']?.toString() ?? '—';
//     final avatar = _avatarFromMap(opp);
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         decoration: BoxDecoration(
//           color: Colors.black.withValues(alpha: 0.28),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.white24),
//         ),
//         child: SizedBox(
//           height: 72,
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               // _turnTimerSlot(!game.isMyTurn),
//               Expanded(
//                 child: Align(
//                   alignment: Alignment.centerRight,
//                   child: _OnlinePlayerTile(
//                     alignEnd: true,
//                     name: name,
//                     userId: id,
//                     imageUrl: avatar,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _onTerminalGameNotifier() {
//     final g = _game;
//     if (g == null || !mounted || _gameEndPopupHandled) return;
//     if (!g.shouldShowEndPopup) return;
//     _gameEndPopupHandled = true;
//     g.removeListener(_onTerminalGameNotifier);
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       if (!mounted) return;
//       await _showTerminalResultDialog(context, g);
//     });
//   }
//
//   Future<void> _showTerminalResultDialog(
//     BuildContext context,
//     ChessOnlineGameController game,
//   ) async {
//     final isDraw = game.terminalEndReason == 'draw';
//     final cm = game.terminalEndReason == 'checkmate';
//     final title = isDraw ? 'Draw' : (cm ? 'Checkmate!' : 'Game over');
//     final subtitle = game.terminalDrawSubtitle;
//     final outcome = isDraw
//         ? 'Draw'
//         : (game.didIWinTerminal
//               ? 'You won'
//               : (game.didILoseTerminal ? 'You lost' : 'Match ended'));
//     if (!mounted) return;
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColor.postTileBgDarkBlue,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         title: Text(
//           title,
//           textAlign: TextAlign.center,
//           style: const TextStyle(
//             color: AppColor.white,
//             fontWeight: FontWeight.w700,
//             fontSize: 22,
//           ),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               outcome,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: isDraw
//                     ? Colors.lightBlueAccent
//                     : (game.didIWinTerminal
//                           ? Colors.amberAccent
//                           : game.didILoseTerminal
//                           ? Colors.redAccent
//                           : AppColor.white),
//                 fontSize: 26,
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: 0.5,
//               ),
//             ),
//             if (subtitle != null && subtitle.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 10),
//                 child: Text(
//                   subtitle,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: AppColor.white.withValues(alpha: 0.82),
//                     fontSize: 14,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         actionsAlignment: MainAxisAlignment.center,
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(ctx).pop();
//               Navigator.of(context).maybePop();
//             },
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     AuthLocalDataSource().getCurrentUser().then((u) {
//       if (mounted) setState(() => _localAvatarUrl = u?.avatarUrl);
//     });
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       ScreenSize.init(context);
//       final theme = context.read<GameThemeService>();
//       final game = context.read<ChessOnlineGameController>();
//       _game = game;
//       game.initializeBoard(theme);
//       game.attachSocketListeners();
//       game.addListener(_onTerminalGameNotifier);
//       _onTerminalGameNotifier();
//     });
//   }
//
//   @override
//   void dispose() {
//     _game?.removeListener(_onTerminalGameNotifier);
//     _game?.detachSocketListeners();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     ScreenSize.init(context);
//     final game = context.watch<ChessOnlineGameController>();
//     final themeCon = context.watch<GameThemeService>();
//
//     return Scaffold(
//       backgroundColor: AppColor.bottomNavDarkBg,
//       appBar: AppBar(
//         backgroundColor: AppColor.postTileBgDarkBlue,
//         foregroundColor: AppColor.white,
//         title: Text(
//           'Chess · ${game.roomId}',
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.of(context).maybePop(),
//         ),
//       ),
//       body: SafeArea(
//         child: LayoutBuilder(
//           builder: (context, outerConstraints) {
//             return SingleChildScrollView(
//               physics: const ClampingScrollPhysics(),
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(
//                   minHeight: outerConstraints.maxHeight,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     _topOwnerBar(game),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 16),
//                       child: Text(
//                         '${game.whitePlayerName()} · ${game.blackPlayerName()}',
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           color: AppColor.white.withValues(alpha: 0.55),
//                           fontSize: 12,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 4,
//                       ),
//                       child: Text(
//                         game.isMyTurn ? 'Your turn' : "Opponent's turn",
//                         style: TextStyle(
//                           color: game.isMyTurn
//                               ? AppColor.tealColor
//                               : AppColor.white.withValues(alpha: 0.7),
//                           fontWeight: FontWeight.w600,
//                           fontSize: 15,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                     _quietHalfmoveBar(game),
//                     _checkBanner(game),
//                     const SizedBox(height: 4),
//                     SizedBox(
//                       height: 44,
//                       child: ListView.builder(
//                         scrollDirection: Axis.horizontal,
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         itemCount: game.whitePiecesTaken.length,
//                         itemBuilder: (context, i) => DeadPiece(
//                           imagePath: game.whitePiecesTaken[i].imagePath,
//                           isWhite: true,
//                           type: game.whitePiecesTaken[i].type,
//                         ),
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 8,
//                       ),
//                       child: LayoutBuilder(
//                         builder: (context, constraints) {
//                           final w = constraints.maxWidth;
//                           return SizedBox(
//                             width: w,
//                             height: w,
//                             child: _BoardGrid(themeCon: themeCon),
//                           );
//                         },
//                       ),
//                     ),
//                     _bottomOpponentBar(game),
//                     SizedBox(
//                       height: 44,
//                       child: ListView.builder(
//                         scrollDirection: Axis.horizontal,
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         itemCount: game.blackPiecesTaken.length,
//                         itemBuilder: (context, i) => DeadPiece(
//                           imagePath: game.blackPiecesTaken[i].imagePath,
//                           isWhite: false,
//                           type: game.blackPiecesTaken[i].type,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
//
// class _OnlinePlayerTile extends StatelessWidget {
//   const _OnlinePlayerTile({
//     required this.alignEnd,
//     required this.name,
//     required this.userId,
//     required this.imageUrl,
//   });
//
//   final bool alignEnd;
//   final String name;
//   final String userId;
//   final String? imageUrl;
//
//   @override
//   Widget build(BuildContext context) {
//     final avatar = ClipRRect(
//       borderRadius: BorderRadius.circular(8),
//       child: SizedBox(
//         width: 48,
//         height: 48,
//         child: imageUrl != null && imageUrl!.isNotEmpty
//             ? Image.network(
//                 imageUrl!,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) =>
//                     Image.asset(Assets.iconsAppIcon, fit: BoxFit.cover),
//               )
//             : Image.asset(Assets.iconsAppIcon, fit: BoxFit.cover),
//       ),
//     );
//     final textBlock = Column(
//       crossAxisAlignment: alignEnd
//           ? CrossAxisAlignment.end
//           : CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           name,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             color: AppColor.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 14,
//           ),
//         ),
//         Text(
//           'ID: $userId',
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             color: AppColor.white.withValues(alpha: 0.85),
//             fontSize: 11,
//           ),
//         ),
//       ],
//     );
//     if (alignEnd) {
//       return Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Flexible(child: textBlock),
//           const SizedBox(width: 8),
//           avatar,
//         ],
//       );
//     }
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         avatar,
//         const SizedBox(width: 8),
//         Flexible(child: textBlock),
//       ],
//     );
//   }
// }
//
// class _BoardGrid extends StatelessWidget {
//   const _BoardGrid({required this.themeCon});
//
//   final GameThemeService themeCon;
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<ChessOnlineGameController>();
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final s = constraints.maxWidth < constraints.maxHeight
//             ? constraints.maxWidth
//             : constraints.maxHeight;
//         // Inset scales with the actual board box so the wood frame art is not covered.
//         final inset = s * 0.072;
//
//         return Transform.rotate(
//           angle: game.isWhite == true ? 0 : 3.14159,
//           child: Container(
//             clipBehavior: Clip.antiAlias,
//             decoration: BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage(themeCon.boardBorder),
//                 fit: BoxFit.cover,
//                 alignment: Alignment.center,
//               ),
//               borderRadius: BorderRadius.circular(s * 0.02),
//             ),
//             child: GridView.builder(
//               padding: EdgeInsets.all(inset),
//               itemCount: 64,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 8,
//               ),
//               itemBuilder: (context, index) {
//                 final row = index ~/ 8;
//                 final col = index % 8;
//                 final isSel =
//                     game.selectedRow == row && game.selectedCol == col;
//                 final isValid = game.validMoves.any(
//                   (p) => p[0] == row && p[1] == col,
//                 );
//                 return Square(
//                   isWhitePlayer: game.isWhite,
//                   isWhite: isWhite(index),
//                   piece: game.board[row][col],
//                   isSelected: isSel,
//                   isValidMove: isValid,
//                   highlightCheckVictim: game.highlightsSocketCheckVictim(
//                     row,
//                     col,
//                   ),
//                   highlightCheckAttacker: game.highlightsSocketCheckAttacker(
//                     row,
//                     col,
//                   ),
//                   onTap: () => game.setBoardCase(row, col, context),
//                 );
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
