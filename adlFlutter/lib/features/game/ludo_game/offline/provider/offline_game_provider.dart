// import 'dart:async';
// import 'dart:math';
// import 'package:flutter/material.dart';
//
// import '../../constant/audio/audio_service.dart';
// import '../../constant/board/board_structure.dart';
// import '../../constant/enum/enum.dart';
// import '../../constant/game_helper/bot_ai_service/bot_ai.dart';
// import '../../constant/game_helper/game_helper.dart';
// import '../../constant/model/piece.dart';
// import '../../constant/model/player.dart';
//
// /// ---------------- GAME PHASE ----------------
//
// /// ---------------- GAME PROVIDER ----------------
// class OfflineGameProvider extends ChangeNotifier {
//   final _audio = AudioService.instance;
//
//   /// PLAYERS
//   List<Player>? _players;
//   List<Player> get players => _players ?? [];
//
//   bool get isGameStarted => _players != null && _players!.isNotEmpty;
//
//   /// TURN
//   int _currentPlayerIndex = 0;
//
//   Player? get currentPlayer =>
//       isGameStarted ? _players![_currentPlayerIndex] : null;
//
//   /// DICE
//   int _diceValue = 1;
//   int get diceValue => _diceValue;
//
//   /// GAME STATE
//   GamePhase _phase = GamePhase.waitingForDice;
//   GamePhase get phase => _phase;
//
//   /// WINNER
//   Player? _winner;
//   Player? get winner => _winner;
//
//   /// 🔥 RANKINGS - order mein store hoge jaise win hoge
//   final List<Player> _rankings = [];
//   List<Player> get rankings => _rankings;
//
//   /// 🔥 Last player (loser)
//   Player? get loser {
//     if (_phase != GamePhase.gameOver) return null;
//     // Last player jo rankings mein nahi hai
//     return _players?.firstWhere(
//       (p) => !_rankings.any((r) => r.id == p.id),
//       orElse: () => _players!.last,
//     );
//   }
//
//   // ignore: unused_field
//   final Random _random = Random();
//
//   /// comes time how many 6 comes
//   int _consecutiveSixes = 0;
//
//   bool _killThisTurn = false;
//
//   // ── Bot timer ──
//   Timer? _botTimer;
//   bool _disposed = false;
//
//   bool get isCurrentPlayerBot => currentPlayer?.type == PlayerType.bot;
//
//   // ---------------- START GAME ----------------
//   static const List<PlayerColor> _boardTurnOrder = [
//     PlayerColor.blue,
//     PlayerColor.red,
//     PlayerColor.green,
//     PlayerColor.yellow,
//   ];
//
//   void startGame(List<Player> players) {
//     _botTimer?.cancel();
//
//     if (!GameHelper.isValidPlayerCount(players.length)) {
//       debugPrint('❌ Invalid player count: ${players.length}');
//       return;
//     }
//
//     /// 🔥 BEFORE SORT (original order)
//     debugPrint("🟡 BEFORE SORT:");
//     for (var p in players) {
//       debugPrint(
//         "Player: ${p.name} | userId: ${p.userId} | color: ${p.color.name}",
//       );
//     }
//
//     /// 🔥 SORT BY BOARD ORDER
//     players.sort((a, b) {
//       final indexA = _boardTurnOrder.indexOf(a.color);
//       final indexB = _boardTurnOrder.indexOf(b.color);
//       return indexA.compareTo(indexB);
//     });
//
//     /// 🔥 AFTER SORT (final turn order)
//     debugPrint("🟢 AFTER SORT (TURN ORDER):");
//     for (int i = 0; i < players.length; i++) {
//       final p = players[i];
//       debugPrint(
//         "Turn ${i + 1} → ${p.name} (userId: ${p.userId}) | Color: ${p.color.name}",
//       );
//     }
//
//     _players = players;
//
//     _currentPlayerIndex = 0;
//
//     _diceValue = 1;
//     _consecutiveSixes = 0;
//     _killThisTurn = false;
//     _rankings.clear();
//
//     _phase = GamePhase.waitingForDice;
//     _winner = null;
//
//     _audio.playBgMusic();
//
//     /// 🔥 CURRENT PLAYER
//     debugPrint(
//       "🎯 FIRST TURN PLAYER: ${currentPlayer?.name} | Color: ${currentPlayer?.color.name}",
//     );
//
//     notifyListeners();
//   }
//
//   /// Reset the game
//
//   void resetGame() {
//     if (!isGameStarted || _players == null) return;
//     final fresh = _players!
//         .map(
//           (p) => Player.create(
//             id: p.id,
//             name: p.name,
//             color: p.color,
//             type: p.type,
//             isLocalPlayer: p.isLocalPlayer,
//             botDifficulty: p.botDifficulty,
//           ),
//         )
//         .toList();
//     startGame(fresh);
//   }
//
//   // ================================================================
//   // BOT TURN SCHEDULER
//   // ================================================================
//
//   void _triggerBotDice({int delayMs = 600}) {
//     if (_disposed) return;
//     if (!isCurrentPlayerBot) return;
//     if (_phase == GamePhase.gameOver) return;
//     // ✅ NOTE: Phase check NAHI karte yahan — ye FIX hai
//
//     _botTimer?.cancel();
//     final scheduledPlayer = currentPlayer?.id; // snapshot
//     debugPrint('⏰ Trigger scheduled: ${currentPlayer?.name} in ${delayMs}ms');
//
//     _botTimer = Timer(Duration(milliseconds: delayMs), () {
//       if (_disposed) return;
//       if (_phase == GamePhase.gameOver) return;
//       // Still same player's turn?
//       if (currentPlayer?.id != scheduledPlayer) return;
//       if (!isCurrentPlayerBot) return;
//
//       if (_phase == GamePhase.waitingForDice) {
//         // ✅ Phase ready — roll!
//         debugPrint('🎲 Bot rolling: ${currentPlayer?.name}');
//         rollDice();
//       } else {
//         // Phase abhi settle nahi hua (e.g. still movingPiece) → retry
//         debugPrint('⚠️ Phase not ready (${_phase.name}) → retry in 200ms');
//         Future.delayed(const Duration(milliseconds: 200), () {
//           if (_disposed) return;
//           if (_phase == GamePhase.gameOver) return;
//           if (currentPlayer?.id != scheduledPlayer) return;
//           if (!isCurrentPlayerBot) return;
//           if (_phase == GamePhase.waitingForDice) rollDice();
//         });
//       }
//     });
//   }
//
//   // ✅ Bot piece select karta hai after dice animation
//   Future<void> _doBotMove() async {
//     if (!isCurrentPlayerBot) return;
//     if (currentPlayer == null) return;
//     final validPieces = _getValidPieces();
//     if (validPieces.isEmpty) return;
//
//     await Future.delayed(const Duration(milliseconds: 300));
//     if (_disposed) return;
//     if (_phase != GamePhase.selectingPiece) return;
//
//     // BotAI — player ki difficulty se
//     final botAI = BotAI(difficulty: currentPlayer!.botDifficulty);
//     final piece = botAI.selectPieceToMove(
//       validPieces: validPieces,
//       diceValue: _diceValue,
//       allPlayers: _players!,
//       currentPlayer: currentPlayer!,
//     );
//     debugPrint('🤖 ${currentPlayer?.name} → piece: ${piece?.id}');
//
//     if (piece != null && _phase == GamePhase.selectingPiece) {
//       await movePiece(piece);
//     }
//   }
//
//   // ---------------- DICE ROLL ----------------
//   void rollDice() {
//     // _endTurn();
//     if (!isGameStarted) return;
//     if (_phase != GamePhase.waitingForDice) return;
//     final random = Random();
//
//     // 🎲 DICE LOGIC
//     if (_consecutiveSixes >= 2) {
//       _diceValue = random.nextInt(5) + 1; // 1 to 5
//       debugPrint('🎲 ${currentPlayer?.name} rolled (6 blocked): $_diceValue');
//     } else {
//       _diceValue = random.nextInt(6) + 1; // 1 to 6
//       debugPrint('🎲 ${currentPlayer?.name} rolled: $_diceValue');
//     }
//
//     if (_diceValue == GameHelper.DICE_VALUE_TO_START) {
//       _consecutiveSixes++;
//     } else {
//       _consecutiveSixes = 0;
//     }
//     _audio.playDiceStart();
//
//     // _diceValue=6;
//     debugPrint('🎲 ${currentPlayer?.name} rolled: $_diceValue');
//     _phase = GamePhase.diceRolling;
//
//     printGameState();
//     notifyListeners();
//   }
//
//   void printGameState() {
//     final state = {
//       "currentPlayerIndex": _currentPlayerIndex,
//       "diceValue": _diceValue,
//       "phase": _phase.toString(),
//       "players": players
//           .map(
//             (p) => {
//               "id": p.id,
//               "pieces": p.pieces
//                   .map((pc) => {"id": pc.id, "pos": pc.position})
//                   .toList(),
//             },
//           )
//           .toList(),
//     };
//
//     debugPrint("GAME STATE => $state");
//   }
//
//   Future<void> onDiceAnimationComplete() async {
//     if (_phase != GamePhase.diceRolling) return;
//     final validPieces = _getValidPieces();
//     await _audio.stopDiceSound();
//
//     // 🔍 Now check valid move AFTER animation
//     if (!_hasAnyValidMove()) {
//       await Future.delayed(Duration(milliseconds: 600));
//       debugPrint('📵 No valid moves → auto skip turn');
//       _endTurn();
//       return;
//     }
//     if (validPieces.length == 1) {
//       debugPrint("🤖 Auto move pawn: ${validPieces.first.id}");
//       _phase = GamePhase.selectingPiece;
//       notifyListeners();
//
//       await Future.delayed(const Duration(milliseconds: 200));
//       await movePiece(validPieces.first);
//       return;
//     }
//     _phase = GamePhase.selectingPiece;
//     notifyListeners();
//     if (isCurrentPlayerBot) {
//       await _doBotMove();
//     }
//   }
//
//   List<Piece> _getValidPieces() {
//     if (!isGameStarted || currentPlayer == null) return [];
//
//     final validPieces = <Piece>[];
//
//     for (final piece in currentPlayer!.pieces) {
//       if (_canPieceMove(piece)) {
//         validPieces.add(piece);
//       }
//     }
//
//     return validPieces;
//   }
//
//   // ---------------- CHECK VALID MOVE ----------------
//   bool _hasAnyValidMove() {
//     if (!isGameStarted || currentPlayer == null) return false;
//     for (final piece in currentPlayer!.pieces) {
//       if (_canPieceMove(piece)) return true;
//     }
//     return false;
//   }
//
//   bool _canPieceMove(Piece piece) {
//     if (!piece.canMove) return false;
//
//     /// HOME → only on 6
//     if (piece.isHome) {
//       return _diceValue == GameHelper.DICE_VALUE_TO_START;
//     }
//     final area = GameHelper.homeAreaFromColor(piece.color);
//
//     /// 🔥 CHECK REAL NEXT POSITION
//     final nextPos = MovementHelper.calculateNextPosition(
//       area: area,
//       currentPos: piece.position,
//       dice: _diceValue,
//     );
//
//     /// ❌ SAME POSITION = INVALID (overshoot / pass issue)
//     if (nextPos == piece.position) return false;
//     // if (GameHelper.hasOpponentBlockAt(
//     //   position: nextPos,
//     //   currentPlayer: currentPlayer!,
//     //   allPlayers: _players!,
//     // )) {
//     //   return false;
//     // }
//
//     return true;
//   }
//
//   String? movingPieceId;
//   Future<void> movePiece(Piece piece) async {
//     if (_phase != GamePhase.selectingPiece) return;
//     if (currentPlayer == null) return;
//     if (!_canPieceMove(piece)) return;
//     movingPieceId = piece.id;
//
//     _killThisTurn = false;
//     _phase = GamePhase.movingPiece;
//     notifyListeners();
//
//     final area = GameHelper.homeAreaFromColor(piece.color);
//
//     final oldPosition = piece.position;
//
//     debugPrint("🎲 Dice: $_diceValue");
//     debugPrint("🚀 START MOVE: ${piece.id} from $oldPosition");
//
//     /// 🟢 CASE 1: PIECE IS IN HOME
//     if (piece.isHome) {
//       final startPos = BoardStructure.getStartingPosition(area)!;
//       movingPieceId = piece.id;
//
//       debugPrint("🏠 Home → StartPos: $startPos");
//
//       // _updatePiece(piece, startPos);
//       await _animateHomeToStart(piece, startPos);
//       await _audio.play(AudioEvent.pawnSafe);
//
//       notifyListeners();
//
//       await Future.delayed(const Duration(milliseconds: 200));
//       movingPieceId = null;
//
//       _phase = GamePhase.waitingForDice;
//       notifyListeners();
//       _triggerBotDice(delayMs: 500);
//       return;
//     }
//     const int stepDelay = 260; // ms — provider ka delay
//
//     int steps = _diceValue;
//     int currentPos = piece.position;
//
//     for (int i = 0; i < steps; i++) {
//       final nextPos = MovementHelper.calculateNextPosition(
//         area: area,
//         currentPos: currentPos,
//         dice: 1,
//       );
//
//       debugPrint("➡️ Step ${i + 1}: $currentPos → $nextPos");
//
//       if (nextPos == currentPos) {
//         debugPrint("⛔ Movement blocked / overshoot");
//         break;
//       }
//
//       currentPos = nextPos;
//       _audio.playMoveStep();
//
//       _updatePiece(piece, currentPos);
//       notifyListeners();
//       await Future.delayed(const Duration(milliseconds: stepDelay));
//     }
//
//     debugPrint("🏁 FINAL POSITION: $currentPos");
//     // await _audio.stopMoveSound();
//     /// SAFE SOUND
//     if (BoardStructure.isSafeCell(currentPos)) {
//       _audio.play(AudioEvent.pawnSafe);
//     }
//
//     /// 🟢 FINISH CHECK
//     if (GameHelper.isFinishedPosition(currentPos)) {
//       debugPrint("🎉 PIECE FINISHED");
//       _audio.play(AudioEvent.pawnFinished);
//
//       _completePiece(piece);
//       notifyListeners();
//       movingPieceId = null;
//
//       _checkWinner();
//       if (_phase == GamePhase.gameOver) return;
//       if (currentPlayer != null && currentPlayer!.hasWon) {
//         debugPrint("🏆 Player won → moving turn to next player");
//         _endTurn();
//         notifyListeners();
//
//         return;
//       }
//
//       debugPrint("🎲 Pawn finished → same player turn");
//       _phase = GamePhase.waitingForDice;
//       notifyListeners();
//       _triggerBotDice(delayMs: 500);
//
//       return;
//       // _phase = GamePhase.waitingForDice;
//       // return;
//     }
//
//     /// 🔴 KILL CHECK
//     _killThisTurn = await _handleKill(currentPos);
//     movingPieceId = null;
//     final rolledSix = _diceValue == GameHelper.DICE_VALUE_TO_START;
//
//     /// 🎯 TURN DECISION
//     if (rolledSix || _killThisTurn) {
//       debugPrint("🔁 Extra Turn");
//       // _audio.play(AudioEvent.extraTurn);
//       debugPrint("🔁 Extra Turn (six=$rolledSix, kill=$_killThisTurn)");
//
//       _phase = GamePhase.waitingForDice;
//       _triggerBotDice(delayMs: 500);
//     } else {
//       debugPrint("🔄 End Turn");
//       _endTurn();
//     }
//
//     notifyListeners();
//     return;
//   }
//
//   void _completePiece(Piece piece) {
//     final pieceIndex = GameHelper.findPieceIndex(
//       piece: piece,
//       player: currentPlayer!,
//     );
//
//     if (pieceIndex == null) return;
//
//     final updated = piece.copyWith(
//       position: GameHelper.POSITION_FINISHED,
//       isCompleted: true,
//     );
//
//     final pieces = [...currentPlayer!.pieces];
//     pieces[pieceIndex] = updated;
//
//     // final newScore = ScoreHelper.calculatePlayerScore(
//     //   currentPlayer!.copyWith(pieces: pieces),
//     // );
//
//     _players![_currentPlayerIndex] = currentPlayer!.copyWith(
//       pieces: pieces,
//       // score: newScore,
//     );
//     _checkWinner();
//   }
//
//   // ---------------- UPDATE PIECE ----------------
//   /// Update piece position
//
//   void _updatePiece(Piece piece, int newPosition) {
//     final pieceIndex = GameHelper.findPieceIndex(
//       piece: piece,
//       player: currentPlayer!,
//     );
//
//     if (pieceIndex == null) return;
//
//     // final updated = piece.moveTo(newPosition);
//
//     final updated = piece.copyWith(
//       position: newPosition,
//       isCompleted: false,
//       // lastMoved: DateTime.now(),
//     );
//     final updatedPieces = [...currentPlayer!.pieces];
//     updatedPieces[pieceIndex] = updated;
//
//     _players![_currentPlayerIndex] = currentPlayer!.copyWith(
//       pieces: updatedPieces,
//     );
//   }
//
//   Future<void> _animateHomeToStart(Piece piece, int startPos) async {
//     final pieceIndex = GameHelper.findPieceIndex(
//       piece: piece,
//       player: currentPlayer!,
//     );
//
//     if (pieceIndex == null) return;
//
//     _updatePieceState(
//       _currentPlayerIndex,
//       pieceIndex,
//       piece.copyWith(position: startPos, isBeingKilled: false),
//     );
//
//     notifyListeners();
//
//     await Future.delayed(const Duration(milliseconds: 200));
//   }
//
//   Future<bool> _handleKill(int position) async {
//     final pieceToKill = KillHelper.getPieceToKill(
//       position: position,
//       currentPlayer: currentPlayer!,
//       allPlayers: _players!,
//     );
//
//     if (pieceToKill == null) return false;
//
//     final playerIndex = GameHelper.findPlayerIndexByPiece(
//       piece: pieceToKill,
//       players: _players!,
//     );
//
//     if (playerIndex == null) return false;
//     _audio.play(AudioEvent.pawnKill);
//
//     await _animateKillAndSendHome(pieceToKill, playerIndex);
//     debugPrint('💀 Kill detected → extra turn');
//     return true;
//   }
//
//   /// Send a piece back to home (when killed)
//   Future<void> _animateKillAndSendHome(Piece piece, int playerIndex) async {
//     final player = _players![playerIndex];
//     final pieceIndex = GameHelper.findPieceIndex(piece: piece, player: player);
//     if (pieceIndex == null) return;
//
//     final area = GameHelper.homeAreaFromColor(piece.color);
//     final reversePath = MovementHelper.getReversePathToStart(
//       area: area,
//       currentPos: piece.position,
//     );
//
//     if (reversePath.isEmpty) {
//       _sendPieceHome(playerIndex, pieceIndex);
//       return;
//     }
//     movingPieceId = piece.id;
//
//     _updatePieceState(
//       playerIndex,
//       pieceIndex,
//       piece.copyWith(isBeingKilled: true),
//     );
//     notifyListeners();
//
//     await Future.delayed(const Duration(milliseconds: 30));
//
//     for (final pos in reversePath) {
//       _updatePieceState(
//         playerIndex,
//         pieceIndex,
//         _players![playerIndex].pieces[pieceIndex].copyWith(
//           position: pos,
//           isBeingKilled: true,
//         ),
//       );
//       notifyListeners();
//       await Future.delayed(const Duration(milliseconds: 60));
//     }
//
//     _sendPieceHome(playerIndex, pieceIndex);
//     movingPieceId = null;
//   }
//
//   void _sendPieceHome(int playerIndex, int pieceIndex) {
//     _updatePieceState(
//       playerIndex,
//       pieceIndex,
//       _players![playerIndex].pieces[pieceIndex].copyWith(
//         position: GameHelper.POSITION_HOME,
//         isBeingKilled: false,
//       ),
//     );
//     notifyListeners();
//   }
//   // Helper method for clean state updates
//
//   void _updatePieceState(int pIdx, int pieceIdx, Piece updatedPiece) {
//     final pieces = [..._players![pIdx].pieces];
//     pieces[pieceIdx] = updatedPiece;
//     _players![pIdx] = _players![pIdx].copyWith(pieces: pieces);
//   }
//
//   /// End current turn and move to next player
//
//   void _endTurn() {
//     // _diceValue = 0;
//     _consecutiveSixes = 0;
//     _killThisTurn = false;
//
//     if (_players == null || _players!.isEmpty) return;
//
//     final currentColor = currentPlayer!.color;
//     int nextIndexInBoard = _boardTurnOrder.indexOf(currentColor);
//
//     int safety = 0;
//
//     while (true) {
//       nextIndexInBoard = (nextIndexInBoard + 1) % _boardTurnOrder.length;
//
//       final nextColor = _boardTurnOrder[nextIndexInBoard];
//
//       final nextPlayer = _players!.where((p) => p.color == nextColor).toList();
//
//       if (nextPlayer.isNotEmpty) {
//         final candidate = nextPlayer.first;
//
//         // 🔥 SKIP WON OR LEFT
//         if (!candidate.hasWon && !candidate.hasLeft) {
//           _currentPlayerIndex = _players!.indexOf(candidate);
//           break;
//         }
//       }
//
//       safety++;
//       if (safety > 4) break;
//     }
//
//     _phase = GamePhase.waitingForDice;
//
//     debugPrint('🔄 Turn → ${currentPlayer?.name}');
//     notifyListeners();
//     _triggerBotDice();
//   }
//
//   // void _checkWinner() {
//   //   if (_players == null) return;
//   //
//   //   // ✅ Active players = not won + not left
//   //   final activePlayers = _players!
//   //       .where((p) => !p.hasWon && !p.hasLeft)
//   //       .toList();
//   //
//   //   // ✅ Normal win: current player ne saari pieces finish ki
//   //   if (currentPlayer != null &&
//   //       currentPlayer!.hasWon &&
//   //       !_rankings.any((r) => r.id == currentPlayer!.id)) {
//   //     _rankings.add(currentPlayer!);
//   //     debugPrint('🏆 Rank ${_rankings.length}: ${currentPlayer!.name}');
//   //   }
//   //   final totalNotLeft = _players!.where((p) => !p.hasLeft).toList();
//   //   final stillPlaying = totalNotLeft.where((p) => !p.hasWon).toList();
//   //   if (activePlayers.length == 1) {
//   //     final lastRemaining = activePlayers.first;
//   //     final totalEverActive = _players!.where((p) => !p.hasLeft || p.hasWon).length;
//   //
//   //     if (!_rankings.any((r) => r.id == lastRemaining.id)) {
//   //       _rankings.add(lastRemaining);
//   //       debugPrint('🏆 Auto Rank ${_rankings.length}: ${lastRemaining.name}');
//   //     }
//   //
//   //     _winner = _rankings.first; // pehla finisher = true winner
//   //     _phase = GamePhase.gameOver;
//   //     _botTimer?.cancel();
//   //     _audio.stopBgMusic();
//   //     debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
//   //     debugPrint('📊 Rankings: ${_rankings.map((r) => r.name).join(' > ')}');
//   //     notifyListeners();
//   //     return;
//   //   }
//   //
//   //   // ✅ 0 active players (sab finish ya left)
//   //   if (activePlayers.isEmpty) {
//   //     if (_winner == null && _rankings.isNotEmpty) {
//   //       _winner = _rankings.first;
//   //     }
//   //     _phase = GamePhase.gameOver;
//   //     _botTimer?.cancel();
//   //     _audio.stopBgMusic();
//   //     debugPrint('🏆 GAME OVER (all done)');
//   //     notifyListeners();
//   //     return;
//   //   }
//   // }
//   // ================================================================
//   // FIX 3: _checkWinner() — 2 player game mein jaldi game over rok
//   // ================================================================
//
//   void _checkWinner() {
//     if (_players == null) return;
//
//     // Active = not won + not left
//     final activePlayers = _players!
//         .where((p) => !p.hasWon && !p.hasLeft)
//         .toList();
//
//     // Current player ne saari pieces finish ki → rank do
//     if (currentPlayer != null &&
//         currentPlayer!.hasWon &&
//         !_rankings.any((r) => r.id == currentPlayer!.id)) {
//       _rankings.add(currentPlayer!);
//       debugPrint('🏆 Rank ${_rankings.length}: ${currentPlayer!.name}');
//     }
//
//     // ✅ FIX: Sirf tab game over karo jab total players - left players <= 1
//     // Matlab sirf 1 ya 0 real players bacha ho (jo left nahi hue)
//     final totalNotLeft = _players!.where((p) => !p.hasLeft).toList();
//     final stillPlaying = totalNotLeft.where((p) => !p.hasWon).toList();
//
//     // Agar sirf 1 active player bacha (aur wo left nahi hua)
//     if (activePlayers.length == 1) {
//       final lastRemaining = activePlayers.first;
//
//       // ✅ Sirf game over karo agar total non-left players > 1 the shuru mein
//       // Matlab: koi genuinely finish/left hua hai
//       final totalEverActive = _players!
//           .where((p) => !p.hasLeft || p.hasWon)
//           .length;
//
//       if (totalEverActive > 1) {
//         if (!_rankings.any((r) => r.id == lastRemaining.id)) {
//           _rankings.add(lastRemaining);
//           debugPrint('🏆 Auto Rank ${_rankings.length}: ${lastRemaining.name}');
//         }
//
//         _winner = _rankings.first;
//         _phase = GamePhase.gameOver;
//         _botTimer?.cancel();
//         _audio.stopBgMusic();
//         debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
//         notifyListeners();
//         return;
//       }
//     }
//
//     if (activePlayers.isEmpty) {
//       if (_winner == null && _rankings.isNotEmpty) {
//         _winner = _rankings.first;
//       }
//       _phase = GamePhase.gameOver;
//       _botTimer?.cancel();
//       _audio.stopBgMusic();
//       debugPrint('🏆 GAME OVER (all done)');
//       notifyListeners();
//       return;
//     }
//   }
//
//   void playerLeave(PlayerColor color) {
//     if (!isGameStarted) return;
//
//     final index = _players!.indexWhere((p) => p.color == color);
//
//     if (index == -1) return;
//
//     final player = _players![index];
//
//     if (player.hasLeft) return;
//
//     _players![index] = player.copyWith(eliminated: true);
//
//     debugPrint('🚪 ${player.name} LEFT');
//     // ✅ Human player leave kiya → game over
//     if (player.type == PlayerType.human) {
//       debugPrint('🛑 Human left → Game Over');
//       _phase = GamePhase.gameOver;
//       _audio.stopBgMusic();
//       _botTimer?.cancel();
//       notifyListeners();
//       return;
//     }
//
//     // 🔥 If current player left → move turn
//     if (_currentPlayerIndex == index && _phase != GamePhase.gameOver) {
//       _endTurn();
//     }
//     _checkWinner();
//
//     notifyListeners();
//   }
//
//   /// 🔥 Check if player has won (for UI)
//   bool hasPlayerWon(PlayerColor color) {
//     final player = _players?.firstWhere(
//       (p) => p.color == color,
//       orElse: () =>
//           Player.create(id: '', name: '', color: color, isLocalPlayer: false),
//     );
//     return player?.hasWon ?? false;
//   }
//
//   /// 🔥 Get rank number for a player (1-based), null if not won yet
//   int? getRankOf(PlayerColor color) {
//     for (int i = 0; i < _rankings.length; i++) {
//       if (_rankings[i].color == color) return i + 1;
//     }
//     return null;
//   }
//
//   /// Get game progress (0.0 to 1.0)
//   double getGameProgress() {
//     return GameHelper.calculateGameProgress(_players ?? []);
//   }
//
//   /// Get player rankings
//   List<Player> getPlayerRankings() {
//     return GameHelper.getPlayerRankings(_players ?? []);
//   }
//
//   /// Get leading player
//   Player? getLeadingPlayer() {
//     return ScoreHelper.getLeadingPlayer(_players ?? []);
//   }
//
//   /// Get all pieces at a position
//   List<Piece> getPiecesAtPosition(int position) {
//     return GameHelper.getPiecesAtPosition(
//       position: position,
//       players: _players ?? [],
//     );
//   }
//
//   /// Check if piece is at risk
//   bool isPieceAtRisk(Piece piece) {
//     if (currentPlayer == null) return false;
//
//     return KillHelper.isPieceAtRisk(
//       piece: piece,
//       currentPlayer: currentPlayer!,
//       allPlayers: _players ?? [],
//     );
//   }
// }
