import 'dart:async';
import 'package:flutter/material.dart';

import 'dart:math';

import '../../constant/audio/audio_service.dart';
import '../../constant/board/board_structure.dart';
import '../../constant/enum/enum.dart';
import '../../constant/game_helper/game_helper.dart';
import '../../constant/model/piece.dart';
import '../../constant/model/player.dart';
import '../model/online_room.dart';
import '../model/socket_events.dart';
import '../../../shared/game_emoji/game_emoji_controller.dart';
import '../service/socket_service.dart';

class OnlineGameProvider extends ChangeNotifier {
  var _socket = SocketService.instance;
  final _audio = AudioService.instance;
  final _random = Random();

  OnlineRoom? _room;
  OnlineRoom? get room => _room;
  String get roomCode => _room?.roomCode ?? '';

  List<Player> get players => _room?.players ?? [];
  bool get isGameStarted => _room?.isGameStarted ?? false;

  Player? get localPlayer =>
      players.where((p) => p.isLocalPlayer).cast<Player?>().firstOrNull;

  bool get isLocalPlayerHost => localPlayer?.isHost ?? false;

  int _currentPlayerIndex = 0;

  Player? get currentPlayer =>
      players.isNotEmpty &&
          _currentPlayerIndex >= 0 &&
          _currentPlayerIndex < players.length
      ? players[_currentPlayerIndex]
      : null;

  bool get isMyTurn => currentPlayer?.isLocalPlayer ?? false;

  int _diceValue = 1;
  int get diceValue => _diceValue;

  int _consecutiveSixes = 0;
  /// Rolls since last 6 — keyed by local player id only.
  final Map<String, int> _rollsSinceSixByPlayer = {};
  /// Next six is due after this many rolls (3–5) — per player.
  final Map<String, int> _nextSixInByPlayer = {};
  /// Per-player consecutive sixes (triple-six block is per user, not shared).
  final Map<String, int> _consecutiveSixesByPlayer = {};
  bool _killThisTurn = false;

  bool _isWaitingForAck = false;
  bool get isWaitingForAck => _isWaitingForAck;

  GamePhase _phase = GamePhase.waitingForDice;
  GamePhase get phase => _phase;

  Player? _winner;
  Player? get winner => _winner;

  final List<Player> _rankings = [];
  List<Player> get rankings => _rankings;

  final Map<String, int> _rankByPlayerId = {};
  final Map<String, int> _winAmountByPlayerId = {};

  int? _winAmount;
  int? get winAmount => _winAmount;

  int? _prizePool;
  int? get prizePool => _prizePool;

  Player? get loser {
    if (_phase != GamePhase.gameOver) return null;
    return players.cast<Player?>().firstWhere(
      (p) => !_rankings.any((r) => r.id == p!.id),
      orElse: () => players.isNotEmpty ? players.last : null,
    );
  }

  bool canRoll(player) {
    return currentPlayer?.id == player.id &&
        isMyTurn &&
        !isWaitingForAck &&
        phase == GamePhase.waitingForDice;
  }

  bool shouldRoll(player) {
    return currentPlayer?.id == player.id && phase == GamePhase.diceRolling;
  }

  bool shouldHide(player) {
    return player.hasLeft ||
        player.hasWon ||
        getRankOf(player.id) != null ||
        phase == GamePhase.gameOver;
  }

  String? movingPieceId;

  static const List<PlayerColor> _boardTurnOrder = [
    PlayerColor.blue,
    PlayerColor.red,
    PlayerColor.green,
    PlayerColor.yellow,
  ];

  OnlineProviderState _state = OnlineProviderState.idle;
  OnlineProviderState get state => _state;

  void setState(OnlineProviderState newState) {
    if (_disposed) return;
    _state = newState;
    notifyListeners();
  }

  bool get isConnected => _socket.isConnected;

  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  final Set<String> _disconnectedUserIds = {};
  bool isPlayerDisconnected(String userId) =>
      _disconnectedUserIds.contains(userId);

  bool _disposed = false;
  StreamSubscription<bool>? _connectionSub;
  String? _pendingRoomCode;
  String? _pendingPlayerId;
  Timer? _joinRetryTimer;
  int _joinRetryCount = 0;

  Future<void> init() async {
    _connectionSub ??=
        _socket.connectionStream.listen((_) => notifyListeners());
    if (!_socket.isConnected) {
      await _socket.connect();
    }
    _registerListeners();
    debugPrint('🌐 OnlineGameProvider initialized');
  }

  bool _listenersRegistered = false;

  void _registerListeners() {
    // ← guard — ek baar hi register karo
    if (_listenersRegistered) return;
    _listenersRegistered = true;

    _socket.on(SocketEvents.roomJoined, _onRoomJoined);
    _socket.on(SocketEvents.roomUpdated, _onRoomUpdated);
    _socket.on(SocketEvents.roomError, _onRoomError);
    _socket.on(SocketEvents.playerLeft, _onPlayerLeft);
    _socket.on(SocketEvents.playerDisconnected, _onPlayerDisconnected);
    _socket.on(SocketEvents.playerReconnected, _onPlayerReconnected);
    _socket.on(SocketEvents.gameStarted, _onGameStarted);

    // Game — remote players ke events
    _socket.on(SocketEvents.diceRolled, _onDiceRolledBroadcast);
    _socket.on(SocketEvents.pieceMoved, _onRemotePieceMoved);
    _socket.on(SocketEvents.pieceKilled, _onRemotePieceKilled);
    _socket.on(SocketEvents.turnChanged, _onRemoteTurnChanged);
    _socket.on(SocketEvents.noValidMoves, _onRemoteNoValidMoves);
    _socket.on(SocketEvents.playerWon, _onRemotePlayerWon);
    _socket.on(SocketEvents.gameOver, _onRemoteGameOver);
  }

  // ════════════════════════════════════════════════════════════════
  // LOBBY ACTIONS
  // ════════════════════════════════════════════════════════════════

  void createRoom({required String roomCode, required String playerId}) {
    _room = null;
    _pendingRoomCode = roomCode;
    _pendingPlayerId = playerId;
    _startJoinRetryLoop();
    _setState(OnlineProviderState.loading);
    _emitJoinRoomWhenConnected();
  }

  void joinRoom({required String roomCode, required String playerId}) {
    if (roomCode.trim().length != 6) {
      _setError('Enter valid 6-digit room code');
      return;
    }
    _room = null;
    _pendingRoomCode = roomCode;
    _pendingPlayerId = playerId;
    _startJoinRetryLoop();
    _setState(OnlineProviderState.loading);
    _emitJoinRoomWhenConnected();
  }

  // void setReady() {
  //   if (_room == null) return;
  //   _socket.emit(SocketEvents.setReady, {'roomCode': roomCode});
  // }

  void startGame(String userId) {
    if (_room == null) return;
    if (!isLocalPlayerHost) {
      _setError('Only host can start');
      return;
    }
    if (players.length < 2) {
      _setError('At least 2 players required');
      return;
    }
    _socket.emit(SocketEvents.startGame, {
      SocketPayloadKeys.roomCode: roomCode,
      SocketPayloadKeys.playerId: userId,
    });
  }

  void rollDice() {
    if (!isGameStarted) return;
    if (_phase != GamePhase.waitingForDice) return;
    if (!isMyTurn) return;
    final playerId = localPlayer?.id;
    if (playerId == null || playerId.isEmpty) return;

    final consec = _consecutiveSixesByPlayer[playerId] ?? 0;
    final rollsSince = _rollsSinceSixByPlayer[playerId] ?? 0;
    final nextSixIn = _nextSixInByPlayer[playerId] ??
        GameHelper.pickNextSixGap(_random);
    _nextSixInByPlayer[playerId] = nextSixIn;

    final int localDice = GameHelper.rollCadencedDiceForUser(
      _random,
      rollsSinceLastSix: rollsSince,
      nextSixIn: nextSixIn,
      allowSix: consec < 2,
      onCadenceUpdated: (since, gap) {
        _rollsSinceSixByPlayer[playerId] = since;
        _nextSixInByPlayer[playerId] = gap;
      },
    );
    if (localDice == GameHelper.DICE_VALUE_TO_START) {
      _consecutiveSixesByPlayer[playerId] = consec + 1;
    } else {
      _consecutiveSixesByPlayer[playerId] = 0;
    }
    _consecutiveSixes = _consecutiveSixesByPlayer[playerId] ?? 0;

    final rollId =
        '${localPlayer?.id}_${DateTime.now().millisecondsSinceEpoch}';
    _diceValue = localDice;
    _audio.playDiceStart();
    _phase = GamePhase.diceRolling;
    notifyListeners();

    debugPrint(
      '🎲 [MY TURN] Emit diceRolled: $localDice '
      '(user=$playerId consec=$_consecutiveSixes '
      'sinceSix=${_rollsSinceSixByPlayer[playerId]} '
      'nextSixIn=${_nextSixInByPlayer[playerId]})',
    );
    _socket.emit(SocketEvents.rollDice, {
      SocketPayloadKeys.roomCode: roomCode,
      SocketPayloadKeys.playerId: localPlayer?.id,
      SocketPayloadKeys.diceValue: localDice,
      SocketPayloadKeys.consecutiveSixes: _consecutiveSixes,
      'rollId': rollId,
    });
  }

  // ── DICE ANIMATION COMPLETE ──

  Future<void> onDiceAnimationComplete() async {
    if (_phase != GamePhase.diceRolling) return;
    await _audio.stopDiceSound();

    if (!isMyTurn) {
      _phase = GamePhase.selectingPiece;
      notifyListeners();
      return;
    }

    // Mera turn — valid moves check
    final validPieces = _getValidPieces();

    if (!_hasAnyValidMove()) {
      await Future.delayed(const Duration(milliseconds: 600));
      debugPrint('📵 No valid moves');

      if (_isWaitingForAck) return;
      // _isWaitingForAck = true;
      _phase = GamePhase.waitingForDice;

      notifyListeners();

      _socket.emitWithAck(
        SocketEvents.noValidMoves,
        {
          SocketPayloadKeys.roomCode: roomCode,
          SocketPayloadKeys.playerId: localPlayer?.id,
        },
        callback: (dynamic _) {
          if (_disposed) return;
          _isWaitingForAck = false;
          // _diceValue = 0;
          _endTurn();
        },
      );
      return;
    }

    if (validPieces.length == 1) {
      debugPrint('🤖 Auto move: ${validPieces.first.id}');
      _phase = GamePhase.selectingPiece;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
      await movePiece(validPieces.first);
      return;
    }

    _phase = GamePhase.selectingPiece;
    notifyListeners();
  }

  // ── MOVE PIECE — ACK approach ──

  Future<void> movePiece(Piece piece) async {
    if (!isMyTurn) return;

    if (_phase != GamePhase.selectingPiece) return;
    if (currentPlayer == null) return;
    if (!_canPieceMove(piece)) return;
    if (_isWaitingForAck) return;

    _killThisTurn = false;
    movingPieceId = piece.id;
    _phase = GamePhase.movingPiece;
    _isWaitingForAck = true;
    notifyListeners();
    // Future.microtask(() => notifyListeners());
    final area = GameHelper.homeAreaFromColor(piece.color);
    final fromPos = piece.position;
    debugPrint('🎲 Dice: $_diceValue | 🚀 Move: ${piece.id} from $fromPos');

    // ── CASE 1: HOME → START ──
    if (piece.isHome) {
      final startPos = BoardStructure.getStartingPosition(area)!;
      debugPrint('🏠 Home → Start: $startPos');

      _socket.emitWithAck(
        SocketEvents.movePiece,
        {
          SocketPayloadKeys.roomCode: roomCode,
          SocketPayloadKeys.pieceId: piece.id,
          SocketPayloadKeys.positions: [startPos],
          SocketPayloadKeys.isHomeToStart: piece.isHome,
          SocketPayloadKeys.playerId: localPlayer?.id,
        },
        callback: (dynamic ackData) async {
          if (_disposed) return;
          _isWaitingForAck = false;
          final ack = _toMap(ackData);
          if (ack == null || ack['success'] != true) {
            debugPrint('❌ move_piece ACK failed — rollback');
            _phase = GamePhase.selectingPiece;
            movingPieceId = null;
            notifyListeners();
            return;
          }
          _phase = GamePhase.movingPiece;
          notifyListeners();
          debugPrint('✅ Home→Start confirmed by server');
          await _animateHomeToStart(piece, startPos, _currentPlayerIndex);
          await _audio.play(AudioEvent.pawnSafe);
          await Future.delayed(const Duration(milliseconds: 200));
          movingPieceId = null;

          _phase = GamePhase.waitingForDice;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 100));

          _emitTurnChanged(isExtraTurn: true);
        },
      );
      return;
    }

    // ── CASE 2: NORMAL MOVE ──

    int currentPos = piece.position;
    final List<int> collectedPositions = [];

    for (int i = 0; i < _diceValue; i++) {
      final nextPos = MovementHelper.calculateNextPosition(
        area: area,
        currentPos: currentPos,
        dice: 1,
      );
      if (nextPos == currentPos) {
        debugPrint('⛔ Overshoot at step ${i + 1}');
        break;
      }
      currentPos = nextPos;
      collectedPositions.add(currentPos);
    }

    debugPrint('📍 Positions to move: $collectedPositions');

    _socket.emitWithAck(
      SocketEvents.movePiece,
      {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.pieceId: piece.id,
        SocketPayloadKeys.positions: collectedPositions,
        SocketPayloadKeys.isHomeToStart: false,
        SocketPayloadKeys.playerId: localPlayer?.id,
      },
      callback: (dynamic ackData) async {
        if (_disposed) return;
        _isWaitingForAck = false;

        final ack = _toMap(ackData);
        if (ack == null || ack['success'] != true) {
          debugPrint('❌ move_piece ACK failed — rollback');
          _phase = GamePhase.selectingPiece;
          movingPieceId = null;
          notifyListeners();
          return;
        }

        _phase = GamePhase.movingPiece;
        notifyListeners();
        final confirmedPositions = ack['positions'] != null
            ? List<int>.from(ack['positions'] as List)
            : collectedPositions;

        debugPrint('✅ ACK positions: $confirmedPositions');
        // await Future.delayed(const Duration(milliseconds: 80));

        // Step-by-step animate karo
        for (final pos in confirmedPositions) {
          _audio.playMoveStep();
          _updatePiece(piece, pos, _currentPlayerIndex);
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 250));
        }

        final finalPos = confirmedPositions.isNotEmpty
            ? confirmedPositions.last
            : piece.position;

        debugPrint('🏁 Final: $finalPos');

        if (BoardStructure.isSafeCell(finalPos)) {
          _audio.play(AudioEvent.pawnSafe);
        }

        // ── FINISH CHECK ──
        if (GameHelper.isFinishedPosition(finalPos)) {
          debugPrint('🎉 Piece finished!');
          _audio.play(AudioEvent.pawnFinished);
          _completePiece(piece, _currentPlayerIndex);
          movingPieceId = null;
          notifyListeners();

          _checkWinnerAndEmit();
          if (_phase == GamePhase.gameOver) return;

          if (currentPlayer != null && currentPlayer!.hasWon) {
            _endTurn();
            return;
          }

          _phase = GamePhase.waitingForDice;
          notifyListeners();
          _emitTurnChanged(isExtraTurn: true);
          return;
        }

        // ── KILL CHECK ──
        _killThisTurn = await _handleKillAndEmit(finalPos);
        movingPieceId = null;

        if (_diceValue == GameHelper.DICE_VALUE_TO_START || _killThisTurn) {
          debugPrint('🔁 Extra turn!');
          _phase = GamePhase.waitingForDice;
          movingPieceId = null;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 100));
          _emitTurnChanged(isExtraTurn: true);
        } else {
          debugPrint('🔄 End turn');
          _endTurn();
        }

        notifyListeners();
      },
    );
  }

  // ════════════════════════════════════════════════════════════════
  // PRIVATE GAME LOGIC
  // ════════════════════════════════════════════════════════════════

  List<Piece> _getValidPieces() {
    if (currentPlayer == null) return [];
    return currentPlayer!.pieces.where(_canPieceMove).toList();
  }

  bool _hasAnyValidMove() => currentPlayer?.pieces.any(_canPieceMove) ?? false;

  bool _canPieceMove(Piece piece) {
    if (!piece.canMove) return false;
    if (piece.isHome) return _diceValue == GameHelper.DICE_VALUE_TO_START;
    final area = GameHelper.homeAreaFromColor(piece.color);
    final nextPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: _diceValue,
    );
    return nextPos != piece.position;
  }

  Future<bool> _handleKillAndEmit(int position) async {
    if (currentPlayer == null) return false;

    final pieceToKill = KillHelper.getPieceToKill(
      position: position,
      currentPlayer: currentPlayer!,
      allPlayers: players,
    );
    if (pieceToKill == null) return false;

    final playerIndex = GameHelper.findPlayerIndexByPiece(
      piece: pieceToKill,
      players: players,
    );
    if (playerIndex == null) return false;

    _audio.play(AudioEvent.pawnKill);

    _socket.emit(SocketEvents.pieceKilled, {
      SocketPayloadKeys.roomCode: roomCode,
      SocketPayloadKeys.pieceId: pieceToKill.id,
      SocketPayloadKeys.playerId: localPlayer?.id,
    });

    await _animateKillAndSendHome(pieceToKill, playerIndex);
    debugPrint('💀 Kill → extra turn');
    return true;
  }

  Future<void> _animateKillAndSendHome(Piece piece, int playerIndex) async {
    final player = players[playerIndex];
    final pieceIndex = GameHelper.findPieceIndex(piece: piece, player: player);
    if (pieceIndex == null) return;

    final area = GameHelper.homeAreaFromColor(piece.color);
    final reversePath = MovementHelper.getReversePathToStart(
      area: area,
      currentPos: piece.position,
    );

    if (reversePath.isEmpty) {
      _sendPieceHome(playerIndex, pieceIndex);
      return;
    }

    movingPieceId = piece.id;
    _updatePieceState(
      playerIndex,
      pieceIndex,
      piece.copyWith(isBeingKilled: true),
    );
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 30));

    for (final pos in reversePath) {
      _updatePieceState(
        playerIndex,
        pieceIndex,
        players[playerIndex].pieces[pieceIndex].copyWith(
          position: pos,
          isBeingKilled: true,
        ),
      );
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 60));
    }

    _sendPieceHome(playerIndex, pieceIndex);
    movingPieceId = null;
  }

  void _sendPieceHome(int playerIndex, int pieceIndex) {
    _updatePieceState(
      playerIndex,
      pieceIndex,
      players[playerIndex].pieces[pieceIndex].copyWith(
        position: GameHelper.POSITION_HOME,
        isBeingKilled: false,
      ),
    );
    notifyListeners();
  }

  void _completePiece(Piece piece, int playerIdx) {
    final pieceIndex = GameHelper.findPieceIndex(
      piece: piece,
      player: players[playerIdx],
    );
    if (pieceIndex == null) return;
    final pieces = [...players[playerIdx].pieces];
    pieces[pieceIndex] = piece.copyWith(
      position: GameHelper.POSITION_FINISHED,
      isCompleted: true,
    );
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
    _checkWinnerAndEmit();
  }

  void _endTurn() {
    _diceValue = 0;
    final endingId = currentPlayer?.id;
    if (endingId != null && endingId.isNotEmpty) {
      _consecutiveSixesByPlayer[endingId] = 0;
    }
    _consecutiveSixes = 0;
    _killThisTurn = false;
    _isWaitingForAck = false;
    movingPieceId = null;
    _lastProcessedRollId = '';

    _phase = GamePhase.waitingForDice;

    if (players.isEmpty) return;

    final currentColor = currentPlayer!.color;
    int nextIndexInBoard = _boardTurnOrder.indexOf(currentColor);
    int safety = 0;

    while (true) {
      nextIndexInBoard = (nextIndexInBoard + 1) % _boardTurnOrder.length;
      final nextColor = _boardTurnOrder[nextIndexInBoard];

      final nextPlayer = players.cast<Player?>().firstWhere(
        (p) => p?.color == nextColor,
        orElse: () => null,
      );

      if (nextPlayer != null) {
        if (!nextPlayer.hasWon && !nextPlayer.hasLeft) {
          _currentPlayerIndex = players.indexOf(nextPlayer);
          break;
        }
      }
      safety++;
      if (safety > 4) break;
    }

    _phase = GamePhase.waitingForDice;
    debugPrint(
      '🔄 [_endTurn] END - New phase: $_phase, new currentPlayer: ${currentPlayer?.name}',
    );
    notifyListeners();
    // _emitTurnChanged(isExtraTurn: false);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_disposed) return;
      _emitTurnChanged(isExtraTurn: false);
    });
  }

  void _checkWinnerAndEmit() {
    if (_room == null) return;

    final activePlayers = players
        .where((p) => !p.hasWon && !p.hasLeft)
        .toList();

    if (currentPlayer != null &&
        currentPlayer!.hasWon &&
        !_rankings.any((r) => r.id == currentPlayer!.id)) {
      _rankings.add(currentPlayer!);
      _rankByPlayerId[currentPlayer!.id] = _rankings.length;
      debugPrint('🏆 Rank ${_rankings.length}: ${currentPlayer!.name}');

      _socket.emit(SocketEvents.playerWon, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.playerId: currentPlayer!.id,
        SocketPayloadKeys.rank: _rankings.length,
      });
    }

    if (activePlayers.length == 1) {
      final lastRemaining = activePlayers.first;
      if (!_rankings.any((r) => r.id == lastRemaining.id)) {
        _rankings.add(lastRemaining);
        _rankByPlayerId[lastRemaining.id] = _rankings.length;
        debugPrint('🏆 Auto rank: ${lastRemaining.name}');
      }
      _winner = _rankings.first;
      _phase = GamePhase.gameOver;
      _audio.stopBgMusic();

      _socket.emit(SocketEvents.gameOver, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.rankings: _rankings
            .asMap()
            .entries
            .map(
              (e) => {
                SocketPayloadKeys.playerId: e.value.id,
                SocketPayloadKeys.rank: e.key + 1,
              },
            )
            .toList(),
        SocketPayloadKeys.winnerId: _winner?.id,
      });

      debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
      _setState(OnlineProviderState.gameOver);
      return;
    }

    if (activePlayers.isEmpty) {
      if (_winner == null && _rankings.isNotEmpty) _winner = _rankings.first;
      _phase = GamePhase.gameOver;
      _audio.stopBgMusic();

      _socket.emit(SocketEvents.gameOver, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.rankings: _rankings
            .asMap()
            .entries
            .map(
              (e) => {
                SocketPayloadKeys.playerId: e.value.id,
                SocketPayloadKeys.rank: e.key + 1,
              },
            )
            .toList(),
        SocketPayloadKeys.winnerId: _winner?.id,
      });

      _setState(OnlineProviderState.gameOver);
    }
  }

  void _emitTurnChanged({required bool isExtraTurn}) {
    _socket.emit(SocketEvents.turnChanged, {
      'roomCode': roomCode,
      'currentPlayerIndex': _currentPlayerIndex,
      'isExtraTurn': isExtraTurn,
      'playerId': localPlayer?.id,
    });
  }

  void applyFullStateSync(Map<String, dynamic> map) {
    if (_room == null) return;

    debugPrint('🔄 Applying full state sync...');

    final playersData = map[SocketPayloadKeys.players] as List? ?? [];

    final updatedPlayers = players.map((player) {
      final pData = playersData.cast<Map<String, dynamic>?>().firstWhere(
        (p) => p?['id'] == player.id,
        orElse: () => null,
      );

      if (pData == null) return player;

      final piecesData = pData[SocketPayloadKeys.pieces] as List? ?? [];

      final updatedPieces = player.pieces.map((piece) {
        final pcData = piecesData.cast<Map<String, dynamic>?>().firstWhere(
          (pc) => pc?['id'] == piece.id,
          orElse: () => null,
        );

        if (pcData == null) return piece;

        return piece.copyWith(
          position:
              pcData[SocketPayloadKeys.position] as int? ?? piece.position,
          isCompleted:
              pcData[SocketPayloadKeys.isCompleted] as bool? ??
              piece.isCompleted,
        );
      }).toList();

      return player.copyWith(pieces: updatedPieces);
    }).toList();

    _room = _room!.copyWith(players: updatedPlayers);

    _currentPlayerIndex =
        map[SocketPayloadKeys.currentPlayerIndex] as int? ??
        _currentPlayerIndex;
    _diceValue = map[SocketPayloadKeys.diceValue] as int? ?? 0;
    _phase = GamePhase.waitingForDice;
    _isWaitingForAck = false;
    _diceValue = 0;
    movingPieceId = null;

    debugPrint(
      '✅ Full state synced | '
      'currentPlayer: ${currentPlayer?.name} | '
      'myTurn: $isMyTurn',
    );

    notifyListeners();
  }

  void _onRoomJoined(dynamic data) {
    debugPrint('📥 [SUCCESS] Room Joined Response: $data');
    final map = _extractRoomMap(data);
    if (map == null) return;

    _room = OnlineRoom.fromMap(
      map,
      mySocketId: _socket.mySocketId ?? '',
      myUserId: _pendingPlayerId ?? '',
    );

    _pendingRoomCode = null;
    _stopJoinRetryLoop();
    _setState(OnlineProviderState.inLobby);
    _bindGameEmojiSession();
    notifyListeners();
  }

  void _bindGameEmojiSession() {
    final me = (localPlayer?.userId ?? localPlayer?.id ?? _pendingPlayerId ?? '')
        .trim();
    final code = roomCode.trim();
    if (me.isEmpty || code.isEmpty) return;
    GameEmojiController.instance.bindSession(gameId: code, myUserId: me);
  }

  void _onRoomError(dynamic data) {
    debugPrint(
      '📥 [ERROR] Room Join Error: $data',
    ); // <--- Ye print check karein
    final map = _toMap(data);
    _setError(map?['message'] as String? ?? 'Room error');
    _setState(OnlineProviderState.idle);
  }
  // void _onRoomJoined(dynamic data) {
  //   final map = _extractRoomMap(data);
  //   if (map == null) return;
  //   _room = OnlineRoom.fromMap(
  //     map,
  //     mySocketId: _socket.mySocketId ?? '',
  //     myUserId: _pendingPlayerId ?? '',
  //   );
  //   _pendingRoomCode = null;
  //   _stopJoinRetryLoop();
  //   _setState(OnlineProviderState.inLobby);
  //   debugPrint('✅ Room joined');
  //   notifyListeners();
  // }

  void _onRoomUpdated(dynamic data) {
    final map = _extractRoomMap(data);
    if (map == null) return;
    debugPrint(
      '🧩 ludo_room_updated keys: ${map.keys.toList()} | '
      'players/raw candidates => '
      'players:${(map['players'] as List?)?.length ?? 'na'}, '
      'participants:${(map['participants'] as List?)?.length ?? 'na'}, '
      'members:${(map['members'] as List?)?.length ?? 'na'}, '
      'users:${(map['users'] as List?)?.length ?? 'na'}',
    );
    _room = OnlineRoom.fromMap(
      map,
      mySocketId: _socket.mySocketId ?? '',
      myUserId: _pendingPlayerId ?? '',
    );
    if (_state == OnlineProviderState.loading ||
        _state == OnlineProviderState.idle) {
      _setState(OnlineProviderState.inLobby);
    }
    _bindGameEmojiSession();
    notifyListeners();
  }

  // void _onRoomError(dynamic data) {
  //   final map = _toMap(data);
  //   _setError(map?['message'] as String? ?? 'Room error');
  //   _setState(OnlineProviderState.idle);
  // }

  void _onGameStarted(dynamic data) {
    final map = _extractRoomMap(data);
    if (map == null) return;
    _room = OnlineRoom.fromMap(
      map,
      mySocketId: _socket.mySocketId ?? '',
      myUserId: _pendingPlayerId ?? '',
    );
    debugPrint(
      '🔍 localPlayer: ${localPlayer?.name} | isHost: ${localPlayer?.isHost}',
    );
    debugPrint('🔍 currentPlayerIndex: $_currentPlayerIndex');
    debugPrint('🔍 currentPlayer: ${currentPlayer?.name}');
    debugPrint('🔍 isMyTurn: $isMyTurn');
    _currentPlayerIndex = map['currentPlayerIndex'] as int? ?? 0;
    _diceValue = 1;
    _consecutiveSixes = 0;
    _rollsSinceSixByPlayer.clear();
    _nextSixInByPlayer.clear();
    _consecutiveSixesByPlayer.clear();
    _killThisTurn = false;
    _isWaitingForAck = false;
    _rankings.clear();
    _rankByPlayerId.clear();
    _winAmountByPlayerId.clear();
    _winAmount = null;
    _prizePool = null;
    _winner = null;
    _phase = GamePhase.waitingForDice;
    _disconnectedUserIds.clear();
    _audio.playBgMusic();
    _setState(OnlineProviderState.playing);
    _bindGameEmojiSession();
    debugPrint('🎮 Game started! My turn: $isMyTurn | ${currentPlayer?.name}');
    notifyListeners();
  }

  String _lastProcessedRollId = '';

  /// Keep local cadence accurate if server overrides the roll.
  void _syncLocalDiceCadenceAfterCorrection({
    required String playerId,
    required int previous,
    required int confirmed,
  }) {
    if (previous == confirmed) return;
    if (confirmed == GameHelper.DICE_VALUE_TO_START) {
      _rollsSinceSixByPlayer[playerId] = 0;
      _nextSixInByPlayer[playerId] = GameHelper.pickNextSixGap(_random);
    } else if (previous == GameHelper.DICE_VALUE_TO_START) {
      // Client thought it was a 6; server said otherwise — count as a dry roll
      final since = (_rollsSinceSixByPlayer[playerId] ?? 0);
      _rollsSinceSixByPlayer[playerId] = since == 0 ? 1 : since;
    }
  }

  void _onDiceRolledBroadcast(dynamic data) {
    final map = _toMap(data);
    if (map == null) return;

    final fromPlayerId = map[SocketPayloadKeys.playerId] as String? ?? '';
    final confirmedDice = map[SocketPayloadKeys.diceValue] as int? ?? 1;
    final rollId = map['rollId'] as String? ?? '';

    if (rollId.isNotEmpty && rollId == _lastProcessedRollId) {
      debugPrint('⏭️ [DUPLICATE] Skipping: $rollId');
      return;
    }
    if (fromPlayerId != currentPlayer?.id) {
      debugPrint(
        '⚠️ Dice broadcast from wrong player — ignore | current: ${currentPlayer?.id}, from: $fromPlayerId',
      );
      return;
    }

    // if (_phase == GamePhase.waitingForDice && fromPlayerId != localPlayer?.id) {
    //   debugPrint('⚠️ Delayed broadcast from previous turn — ignoring (phase: $_phase)');
    //   return;
    // }
    if (_phase != GamePhase.waitingForDice && _phase != GamePhase.diceRolling) {
      debugPrint('⚠️ Dice broadcast ignored — wrong phase: $_phase');
      return;
    }
    if (rollId.isNotEmpty) {
      _lastProcessedRollId = rollId;
    }
    if (fromPlayerId == localPlayer?.id) {
      _isWaitingForAck = false;
      if (_diceValue != confirmedDice) {
        debugPrint('🔧 Server corrected dice: $_diceValue → $confirmedDice');
        _syncLocalDiceCadenceAfterCorrection(
          playerId: fromPlayerId,
          previous: _diceValue,
          confirmed: confirmedDice,
        );
        _diceValue = confirmedDice;
        if (_diceValue == GameHelper.DICE_VALUE_TO_START) {
          final c = _consecutiveSixesByPlayer[fromPlayerId] ?? 0;
          _consecutiveSixesByPlayer[fromPlayerId] = c > 0 ? c : 1;
        } else {
          _consecutiveSixesByPlayer[fromPlayerId] = 0;
        }
        _consecutiveSixes =
            _consecutiveSixesByPlayer[fromPlayerId] ?? 0;
      }
      debugPrint('🎲 [OWN BROADCAST] Synced: $confirmedDice — animation skip');
      return;
    }
    _isWaitingForAck = false;
    _diceValue = confirmedDice;

    // if (_diceValue == GameHelper.DICE_VALUE_TO_START) {
    //   _consecutiveSixes++;
    // } else {
    //   _consecutiveSixes = 0;
    // }

    if (_phase != GamePhase.diceRolling) {
      _audio.playDiceStart();
      _phase = GamePhase.diceRolling;
    }

    debugPrint('🎲 [REMOTE BROADCAST] Dice: $_diceValue from: $fromPlayerId');
    notifyListeners();
  }

  Future<void> _onRemotePieceMoved(dynamic data) async {
    if (isMyTurn) return;
    final map = _toMap(data);
    if (map == null) return;

    final pieceId = map[SocketPayloadKeys.pieceId] as String? ?? '';
    final positions = List<int>.from(
      map[SocketPayloadKeys.positions] as List? ?? [],
    );
    final isHomeToStart =
        map[SocketPayloadKeys.isHomeToStart] as bool? ?? false;
    if (_isWaitingForAck && isMyTurn) {
      debugPrint("⚠️ Ignore duplicate own move");
      return;
    }
    final playerIdx = _findPlayerIdxByPieceId(pieceId);
    if (playerIdx == null) return;
    final piece = _findPieceById(pieceId, playerIdx);
    if (piece == null) return;

    movingPieceId = pieceId;
    _phase = GamePhase.movingPiece;
    notifyListeners();

    if (isHomeToStart) {
      if (positions.isNotEmpty) {
        _updatePiece(piece, positions.first, playerIdx);
        notifyListeners();
      }
      await _audio.play(AudioEvent.pawnSafe);
      await Future.delayed(const Duration(milliseconds: 200));
    } else {
      for (final pos in positions) {
        _updatePiece(piece, pos, playerIdx);
        _audio.playMoveStep();
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 260));
      }
      if (positions.isNotEmpty) {
        final last = positions.last;
        if (BoardStructure.isSafeCell(last)) _audio.play(AudioEvent.pawnSafe);
        if (GameHelper.isFinishedPosition(last)) {
          _markPieceCompleted(pieceId, playerIdx);
          _audio.play(AudioEvent.pawnFinished);
        }
      }
    }

    movingPieceId = null;
    notifyListeners();
  }

  // ── Remote piece killed ──
  Future<void> _onRemotePieceKilled(dynamic data) async {
    if (isMyTurn) return;
    final map = _toMap(data);
    if (map == null) return;

    final pieceId = map[SocketPayloadKeys.pieceId] as String? ?? '';
    final playerIdx = _findPlayerIdxByPieceId(pieceId);
    if (playerIdx == null) return;
    final piece = _findPieceById(pieceId, playerIdx);
    if (piece == null) return;

    _audio.play(AudioEvent.pawnKill);
    await _animateKillAndSendHome(piece, playerIdx);
    notifyListeners();
  }

  void _onRemoteTurnChanged(dynamic data) {
    final map = _toMap(data);
    if (map == null) return;
    final newIndex = map['currentPlayerIndex'] as int? ?? 0;
    final isExtraTurn = map['isExtraTurn'] as bool? ?? false;
    if (newIndex < 0 || newIndex >= players.length) {
      debugPrint('⚠️ Invalid currentPlayerIndex: $newIndex — ignored');
      return;
    }

    /// 🔥 NEVER IGNORE → DELAY INSTEAD
    if (_phase == GamePhase.diceRolling || _phase == GamePhase.movingPiece) {
      debugPrint("⏳ Delaying turn change (animation running)");
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_disposed) return;
        _applyTurnChange(newIndex, isExtraTurn);
      });
      return;
    }
    _applyTurnChange(newIndex, isExtraTurn);

    // final isSamePlayer = newIndex == _currentPlayerIndex;
    //
    // _currentPlayerIndex = newIndex;
    // _diceValue          = 0;
    // _isWaitingForAck    = false;
    // movingPieceId       = null;
    // _phase              = GamePhase.waitingForDice;
    // // if (isExtraTurn) _audio.play(AudioEvent.extraTurn);
    // if (isExtraTurn && !isSamePlayer) {
    //   _audio.play(AudioEvent.extraTurn);
    // } else if (isExtraTurn && isSamePlayer && isMyTurn) {
    //   _audio.play(AudioEvent.extraTurn);
    // }

    debugPrint('🔄 Turn → ${currentPlayer?.name} | My turn: $isMyTurn');
    // notifyListeners();
  }

  void _applyTurnChange(int newIndex, bool isExtraTurn) {
    final isSamePlayer = newIndex == _currentPlayerIndex;

    _currentPlayerIndex = newIndex;
    // _diceValue = 0;
    _isWaitingForAck = false;

    movingPieceId = null;
    _phase = GamePhase.waitingForDice;

    if (isExtraTurn) {
      _audio.play(AudioEvent.extraTurn);
    }

    debugPrint('🔄 Turn Applied → ${currentPlayer?.name} | My turn: $isMyTurn');

    notifyListeners();
  }

  void _onRemoteNoValidMoves(dynamic data) {
    if (isMyTurn) return;
    debugPrint('📵 [REMOTE] No valid moves');
    // Remote player ka turn automatically turnChanged event se handle hoga
    notifyListeners();
  }

  void _onRemotePlayerWon(dynamic data) {
    debugPrint('🏆 [REMOTE] user won : $data');
    final map = _toMap(data);
    if (map == null) return;
    final playerId = map['playerId']?.toString() ??
        map['user_id']?.toString() ??
        '';
    final player = _playerByServerId(playerId);
    if (player != null && !_rankings.any((r) => r.id == player.id)) {
      _rankings.add(player);
      _rankByPlayerId[player.id] = _rankings.length;
      _audio.play(AudioEvent.pawnFinished);
      debugPrint('🏆 [REMOTE] Rank ${_rankings.length}: ${player.name}');
    }
    notifyListeners();
  }

  void _onRemoteGameOver(dynamic data) {
    debugPrint('🏆 [REMOTE] game over : $data');
    final map = _toMap(data);
    if (map == null) return;

    _rankings.clear();
    _rankByPlayerId.clear();
    _winAmountByPlayerId.clear();
    _winAmount = _asInt(
      map[SocketPayloadKeys.winAmount] ?? map['win_amount'],
    );
    _prizePool = _asInt(
      map[SocketPayloadKeys.prizePool] ?? map['prize_pool'],
    );

    final rawRankings = map[SocketPayloadKeys.rankings] ?? map['ranking'];
    final rankingList = rawRankings is List ? rawRankings : const [];
    for (var i = 0; i < rankingList.length; i++) {
      final row = _toMap(rankingList[i]);
      if (row == null) continue;
      final player = _playerByServerId(
        row[SocketPayloadKeys.playerId] ??
            row['user_id'] ??
            row['userId'] ??
            row[SocketPayloadKeys.id] ??
            row[SocketPayloadKeys.winnerId],
      );
      if (player == null || _rankings.any((rk) => rk.id == player.id)) continue;
      final rank = _asInt(row[SocketPayloadKeys.rank] ?? row['winnerRank']) ??
          (i + 1);
      _rankings.add(player);
      _rankByPlayerId[player.id] = rank;
      final rowWin = _asInt(
        row[SocketPayloadKeys.winAmount] ?? row['win_amount'],
      );
      if (rowWin != null) _winAmountByPlayerId[player.id] = rowWin;
    }

    final winner = _playerByServerId(
          map[SocketPayloadKeys.winnerId] ??
              map['winner_id'] ??
              map['winner'],
        ) ??
        (_rankings.isNotEmpty ? _rankings.first : null);

    if (winner != null && !_rankings.any((p) => p.id == winner.id)) {
      _rankings.insert(0, winner);
    }
    if (winner != null) {
      _rankByPlayerId[winner.id] =
          _asInt(map[SocketPayloadKeys.winnerRank] ?? map['winner_rank']) ??
          _rankByPlayerId[winner.id] ??
          1;
      if (_winAmount != null) {
        _winAmountByPlayerId.putIfAbsent(winner.id, () => _winAmount!);
      }
    }

    _rankings.sort((a, b) {
      final ra = _rankByPlayerId[a.id] ?? 999;
      final rb = _rankByPlayerId[b.id] ?? 999;
      return ra.compareTo(rb);
    });

    _winner = winner ?? (_rankings.isNotEmpty ? _rankings.first : null);
    _phase = GamePhase.gameOver;
    _audio.stopBgMusic();
    _setState(OnlineProviderState.gameOver);
    debugPrint(
      '🏆 GAME OVER | Winner: ${_winner?.name} | rank: ${getRankOf(_winner?.id ?? '')} | winAmount: $_winAmount | prizePool: $_prizePool',
    );
  }

  Player? _playerByServerId(dynamic rawId) {
    final id = rawId?.toString().trim() ?? '';
    if (id.isEmpty) return null;
    for (final p in players) {
      if (p.id == id || p.userId == id) return p;
    }
    return null;
  }

  int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }

  // void _onPlayerLeft(dynamic data) {
  //   final map = _toMap(data);
  //   if (map == null) return;
  //   final String leftUserId = map['user_id']?.toString()
  //       ?? map['userId']?.toString()
  //       ?? '';
  //
  //   debugPrint('👋 playerLeft: userId=$leftUserId | data: $map');
  //
  //   if (!isGameStarted) {
  //     _onRoomUpdated(data);
  //     return;
  //   }
  //
  //   if (leftUserId.isNotEmpty) {
  //     _markPlayerEliminated(leftUserId);
  //   }
  // }
  void _onPlayerLeft(dynamic data) {
    final map = _toMap(data);
    if (map == null) return;

    // ✅ Find the player with is_left == 1 inside the players array
    final playersList = (map['players'] as List? ?? [])
        .cast<Map<String, dynamic>>();

    final leftPlayerMap = playersList.firstWhere(
      (p) => Player.parseBool(p['is_left']),
      orElse: () => {},
    );

    final String leftUserId = leftPlayerMap['user_id']?.toString() ?? '';

    debugPrint('👋 playerLeft: userId=$leftUserId | data: $map');

    if (!isGameStarted) {
      _onRoomUpdated(data);
      return;
    }

    if (leftUserId.isNotEmpty) {
      _markPlayerEliminated(leftUserId);
    }
  }

  void _onPlayerDisconnected(dynamic data) {
    final map = _toMap(data);
    if (map == null) return;
    final userId = map['userId'] as String? ?? '';
    if (userId.isEmpty) return;

    _disconnectedUserIds.add(userId);
    _updatePlayerConnectionByUserId(userId, false);
    notifyListeners();
  }

  void _updatePlayerConnectionByUserId(String userId, bool connected) {
    if (_room == null) return;
    final updated = players.map((p) {
      if (p.id != userId) return p;
      return p.copyWith(isConnected: connected);
    }).toList();
    _room = _room!.copyWith(players: updated);
  }

  void _onPlayerReconnected(dynamic data) {
    final map = _toMap(data);
    if (map == null) return;
    final userId = map['userId'] as String? ?? '';
    if (userId.isEmpty) return;

    _disconnectedUserIds.remove(userId);
    _updatePlayerConnectionByUserId(userId, true);

    // final myUserId = globalUserProvider?.userId ?? '';
    // if (userId == myUserId) {
    //   debugPrint('🔌 Self reconnected → full state sync');
    //   applyFullStateSync(map);
    //   return;
    // }

    debugPrint('🔌 $userId reconnected');
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // PLAYER LEAVE
  // ════════════════════════════════════════════════════════════════

  // void playerLeave() {
  //   if (_room == null) return;
  //   _socket.emit(SocketEvents.leaveRoom, {'roomCode': roomCode});
  //   _markPlayerEliminated(_socket.mySocketId ?? '');
  // }

  void leaveRoom(String? userId) {
    GameEmojiController.instance.unbindSession();
    if (_room == null) return;

    // 1. Server ko inform karo
    _socket.emit(SocketEvents.leaveRoom, {
      SocketPayloadKeys.roomCode: roomCode,
      SocketPayloadKeys.playerId: userId,
    });

    if (isGameStarted && userId != null) {
      _markPlayerEliminated(userId);
    }
    _clearState();
  }

  /// Voice-party exit: emit [leave_room] and reset even if [_room] is null.
  void leaveRoomForVoicePartyExit(
    String? userId, {
    String? roomCodeOverride,
  }) {
    final uid = userId?.trim() ?? '';
    final code = (roomCodeOverride ?? roomCode ?? _pendingRoomCode ?? '')
        .trim();

    if (_room != null) {
      leaveRoom(uid.isEmpty ? null : uid);
      return;
    }

    if (code.isNotEmpty && uid.isNotEmpty) {
      _socket.emit(SocketEvents.leaveRoom, {
        SocketPayloadKeys.roomCode: code,
        SocketPayloadKeys.playerId: uid,
        'room_code': code,
        'user_id': uid,
      });
    }

    _pendingRoomCode = null;
    _pendingPlayerId = null;
    _clearState();
  }

  // ════════════════════════════════════════════════════════════════
  // GAME ACTIONS — MY TURN ONLY
  // void _markPlayerEliminated(String targetUserId) {
  //   if (_room == null) return;
  //
  //   // ── sirf player.id (userId) se match ──
  //   final playerIdx = players.indexWhere((p) => p.id == targetUserId);
  //   if (playerIdx == -1) {
  //     debugPrint('⚠️ Eliminated: player not found for userId=$targetUserId');
  //     return;
  //   }
  //
  //   final player = players[playerIdx];
  //
  //   if (player.eliminated) {
  //     debugPrint('⚠️ Already eliminated: ${player.name}');
  //     return;
  //   }
  //
  //   debugPrint('💀 Eliminating: ${player.name} (userId=$targetUserId)');
  //
  //   // eliminated mark karo
  //   final updatedPlayers = players.asMap().entries.map((e) {
  //     if (e.key != playerIdx) return e.value;
  //     return e.value.copyWith(eliminated: true);
  //   }).toList();
  //   _room = _room!.copyWith(players: updatedPlayers);
  //
  //   // Rankings mein last rank pe dalo
  //   if (!_rankings.any((r) => r.id == player.id)) {
  //     _rankings.add(players[playerIdx]);
  //     debugPrint('📋 ${player.name} → rank ${_rankings.length}');
  //   }
  //
  //   // Agar uski turn thi → next player pe jaao
  //   if (currentPlayer?.id == targetUserId &&
  //       _phase != GamePhase.gameOver) {
  //     debugPrint('🔄 Eliminated player ki turn thi → endTurn');
  //     _endTurn();
  //     return;
  //   }
  //
  //   _checkWinnerAndEmit();
  //   notifyListeners();
  // }

  void _markPlayerEliminated(String targetUserId) {
    if (_room == null) return;

    final updatedPlayers = players.map((p) {
      if (p.id != targetUserId) return p;

      return p.copyWith(eliminated: true);
    }).toList();

    _room = _room!.copyWith(players: updatedPlayers);

    if (currentPlayer?.id == targetUserId && _phase != GamePhase.gameOver) {
      debugPrint(
        '🏃 Player ($targetUserId) left during turn. Switching turn...',
      );
      _endTurn();
    }

    _checkWinnerAndEmit();
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // PUBLIC UI HELPERS
  // ════════════════════════════════════════════════════════════════

  bool canSelectPiece(Piece piece) {
    print("Shubham");
    if (!isMyTurn) return false;
    print("Shubham1");

    if (_phase != GamePhase.selectingPiece) return false;
    print("Shubham2");

    // if (_isWaitingForAck) return false;
    print("Shubham3");

    if (piece.color != currentPlayer?.color) return false;
    return _canPieceMove(piece);
  }

  bool canPieceMove(Piece piece) => _canPieceMove(piece);

  int? getRankOf(String playerId) {
    final explicit = _rankByPlayerId[playerId];
    if (explicit != null) return explicit;
    for (int i = 0; i < _rankings.length; i++) {
      if (_rankings[i].id == playerId) return i + 1;
    }
    return null;
  }

  int? winAmountOf(String playerId) => _winAmountByPlayerId[playerId];

  int? getRankOfColor(PlayerColor color) {
    for (int i = 0; i < _rankings.length; i++) {
      if (_rankings[i].color == color) return i + 1;
    }
    return null;
  }

  bool hasPlayerWon(String playerId) => _rankings.any((r) => r.id == playerId);

  double getGameProgress() => GameHelper.calculateGameProgress(players);

  List<Player> getPlayerRankings() => GameHelper.getPlayerRankings(players);

  Player? getLeadingPlayer() => ScoreHelper.getLeadingPlayer(players);

  List<Piece> getPiecesAtPosition(int position) =>
      GameHelper.getPiecesAtPosition(position: position, players: players);

  bool isPieceAtRisk(Piece piece) {
    if (currentPlayer == null) return false;
    return KillHelper.isPieceAtRisk(
      piece: piece,
      currentPlayer: currentPlayer!,
      allPlayers: players,
    );
  }

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // STATE HELPERS
  // ════════════════════════════════════════════════════════════════

  void _updatePiece(Piece piece, int newPos, int playerIdx) {
    final pieceIndex = GameHelper.findPieceIndex(
      piece: piece,
      player: players[playerIdx],
    );
    if (pieceIndex == null) return;
    final pieces = [...players[playerIdx].pieces];
    pieces[pieceIndex] = piece.copyWith(position: newPos, isCompleted: false);
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
  }

  Future<void> _animateHomeToStart(
    Piece piece,
    int startPos,
    int playerIdx,
  ) async {
    final pieceIndex = GameHelper.findPieceIndex(
      piece: piece,
      player: players[playerIdx],
    );
    if (pieceIndex == null) return;
    _updatePieceState(
      playerIdx,
      pieceIndex,
      piece.copyWith(position: startPos, isBeingKilled: false),
    );
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));
  }

  void _updatePieceState(int pIdx, int pieceIdx, Piece updated) {
    final pieces = [...players[pIdx].pieces];
    pieces[pieceIdx] = updated;
    _setPlayer(pIdx, players[pIdx].copyWith(pieces: pieces));
  }

  void _markPieceCompleted(String pieceId, int playerIdx) {
    final pieces = [...players[playerIdx].pieces];
    final idx = pieces.indexWhere((p) => p.id == pieceId);
    if (idx == -1) return;
    pieces[idx] = pieces[idx].copyWith(
      position: GameHelper.POSITION_FINISHED,
      isCompleted: true,
    );
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
  }

  void _setPlayer(int playerIdx, Player updated) {
    if (_room == null) return;
    final list = [...players];
    list[playerIdx] = updated;
    _room = _room!.copyWith(players: list);
  }

  void _updatePlayerConnection(String socketId, bool connected) {
    if (_room == null) return;
    final updated = players.map((p) {
      if (p.socketId != socketId) return p;
      return p.copyWith(isConnected: connected);
    }).toList();
    _room = _room!.copyWith(players: updated);
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // INDEX HELPERS
  // ════════════════════════════════════════════════════════════════

  int? _findPlayerIdxByPieceId(String pieceId) {
    for (int i = 0; i < players.length; i++) {
      if (players[i].pieces.any((p) => p.id == pieceId)) return i;
    }
    return null;
  }

  Piece? _findPieceById(String pieceId, int playerIdx) => players[playerIdx]
      .pieces
      .cast<Piece?>()
      .firstWhere((p) => p?.id == pieceId, orElse: () => null);

  // ════════════════════════════════════════════════════════════════
  // STATE HELPERS
  // ════════════════════════════════════════════════════════════════

  void _setState(OnlineProviderState s) {
    _state = s;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMsg = msg;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      if (!_disposed) {
        _errorMsg = null;
        notifyListeners();
      }
    });
  }

  void _clearState() {
    _room = null;
    _currentPlayerIndex = 0;
    _diceValue = 1;
    _consecutiveSixes = 0;
    _rollsSinceSixByPlayer.clear();
    _nextSixInByPlayer.clear();
    _consecutiveSixesByPlayer.clear();
    _killThisTurn = false;
    _isWaitingForAck = false;
    _phase = GamePhase.waitingForDice;
    _rankings.clear();
    _rankByPlayerId.clear();
    _winAmountByPlayerId.clear();
    _winAmount = null;
    _prizePool = null;
    _winner = null;
    movingPieceId = null;
    _listenersRegistered = false;
    _disconnectedUserIds.clear();
    _setState(OnlineProviderState.idle);
  }

  Map<String, dynamic>? _toMap(dynamic data) {
    if (data == null) return null;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  Map<String, dynamic>? _extractRoomMap(dynamic data) {
    final root = _toMap(data);
    if (root == null) return null;
    final candidates = [root['data'], root['room'], root['payload']];
    for (final c in candidates) {
      final m = _toMap(c);
      if (m != null) return m;
    }
    return root;
  }

  Future<void> _emitJoinRoomWhenConnected() async {
    if (_socket.isConnected) {
      _tryRejoinPendingRoom();
      return;
    }
    await _socket.connect();
    if (_socket.isConnected) {
      _tryRejoinPendingRoom();
    }
  }

  void _tryRejoinPendingRoom() {
    if (!_socket.isConnected || _pendingRoomCode == null) return;

    debugPrint('🚀 [LUDO EMIT] join_room: $_pendingRoomCode');
    _socket.emit(SocketEvents.joinRoom, {
      'room_code': _pendingRoomCode, // Snake case for backend
      'user_id': _pendingPlayerId, // Snake case for backend
      'roomCode': _pendingRoomCode, // Camel case fallback
      'playerId': _pendingPlayerId, // Camel case fallback
    });
  }

  //
  // void _tryRejoinPendingRoom() {
  //   if ((_pendingRoomCode ?? '').isEmpty || (_pendingPlayerId ?? '').isEmpty) {
  //     return;
  //   }
  //   _socket.emit(SocketEvents.joinRoom, {
  //     SocketPayloadKeys.roomCode: _pendingRoomCode,
  //     SocketPayloadKeys.playerId: _pendingPlayerId,
  //     // Backend compatibility (some deployments still read snake_case).
  //     'room_code': _pendingRoomCode,
  //     'user_id': _pendingPlayerId,
  //   });
  // }

  void _startJoinRetryLoop() {
    _stopJoinRetryLoop();
    _joinRetryCount = 0;
    _joinRetryTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_disposed || players.isNotEmpty) {
        timer.cancel();
        return;
      }

      if (!_socket.isConnected) {
        debugPrint(
          '📡 Retry Loop: Socket not connected, retrying connection...',
        );
        unawaited(_socket.connect());
        return;
      }

      _joinRetryCount++;
      if (_joinRetryCount > 15) {
        // 1 minute retry limit
        timer.cancel();
        debugPrint('❌ Join Timeout');
        return;
      }

      _tryRejoinPendingRoom();
    });
  }

  // void _startJoinRetryLoop() {
  //   _stopJoinRetryLoop();
  //   _joinRetryCount = 0;
  //   _joinRetryTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
  //     if (_disposed) {
  //       timer.cancel();
  //       return;
  //     }
  //     if ((_pendingRoomCode ?? '').isEmpty ||
  //         (_pendingPlayerId ?? '').isEmpty) {
  //       timer.cancel();
  //       return;
  //     }
  //     // Stop retrying once room has at least one parsed player.
  //     if (players.isNotEmpty) {
  //       timer.cancel();
  //       return;
  //     }
  //     _joinRetryCount++;
  //     if (_joinRetryCount > 12) {
  //       timer.cancel();
  //       return;
  //     }
  //     // Avoid forcing reconnect loops; only re-emit join when socket is up.
  //     if (_socket.isConnected) {
  //       _tryRejoinPendingRoom();
  //     }
  //   });
  // }

  void _stopJoinRetryLoop() {
    _joinRetryTimer?.cancel();
    _joinRetryTimer = null;
  }

  // ════════════════════════════════════════════════════════════════
  // DISPOSE
  // ════════════════════════════════════════════════════════════════

  @override
  void dispose() {
    _disposed = true;
    GameEmojiController.instance.unbindSession();
    _audio.stopBgMusic();
    _listenersRegistered = false;
    _connectionSub?.cancel();
    _connectionSub = null;
    _stopJoinRetryLoop();
    _socket.offGameListeners();
    super.dispose();
  }
}
