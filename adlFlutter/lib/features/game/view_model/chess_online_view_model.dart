import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';

enum ChessOnlineStatus {
  idle,
  searching,     // emitted findOrCreateGame, waiting for roomJoined
  waitingForOpponent, // in room but second player hasn't joined yet
  playing,       // both players present, game is on
  gameOver,
  opponentLeft,
  error,
}

/// Holds all real-time state for an online chess game.
/// Register this as a [ChangeNotifier] provider at the game feature level
/// (same pattern as [GameViewModel]).
class ChessOnlineViewModel extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;
  final Logger _logger = Logger();

  // ── State ──────────────────────────────────────────────────────────────────

  ChessOnlineStatus _status = ChessOnlineStatus.idle;
  ChessOnlineStatus get status => _status;

  String? _roomId;
  String? get roomId => _roomId;

  /// The userId whose turn it is right now.
  String? _turnPlayerId;
  String? get turnPlayerId => _turnPlayerId;

  /// Raw player list returned by the server (each item is a Map).
  List<dynamic> _players = [];
  List<dynamic> get players => List.unmodifiable(_players);

  /// Set once after roomJoined so the UI can compare against current userId.
  bool _isMyTurn = false;
  bool get isMyTurn => _isMyTurn;

  /// Last move data received from the server.
  Map<String, dynamic>? _lastMove;
  Map<String, dynamic>? get lastMove => _lastMove;

  /// Game-over data: { winnerId, loserId, reason }.
  Map<String, dynamic>? _gameOverData;
  Map<String, dynamic>? get gameOverData => _gameOverData;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ── Local userId kept so we can resolve isMyTurn on every move ─────────────
  String? _myUserId;

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Call this from the "Play Online" button.
  /// [userId] and [name] are the current user's id and display name.
  Future<void> findOrCreateGame({
    required String userId,
    required String name,
  }) async {
    _myUserId = userId;
    _setStatus(ChessOnlineStatus.searching);
    _clearError();

    // Register all listeners before emitting so we never miss the server reply.
    _registerListeners();

    try {
      await _api.emitChessFindOrCreateGame(userId: userId, name: name);
      _logger.i('♟ Chess: findOrCreateGame emitted for userId=$userId');
    } catch (e) {
      _logger.e('♟ Chess: emitChessFindOrCreateGame error: $e');
      _setError('Failed to connect. Please try again.');
    }
  }

  /// Call when the user makes a move on the board.
  void makeMove({
    required List<int> from,
    required List<int> to,
    String? promotion,
  }) {
    if (_roomId == null || _myUserId == null) return;
    if (!_isMyTurn) {
      _logger.w('♟ Chess: makeMove called but it is not my turn');
      return;
    }
    _api.emitChessMakeMove(
      roomId: _roomId!,
      userId: _myUserId!,
      from: from,
      to: to,
      promotion: promotion,
    );
  }

  /// Resign the current game.
  void resign() {
    if (_roomId == null || _myUserId == null) return;
    _api.emitChessResign(roomId: _roomId!, userId: _myUserId!);
  }

  /// Call on widget dispose to clean up all socket listeners.
  void leaveAndCleanup() {
    if (_roomId != null && _myUserId != null) {
      _api.emitChessLeaveRoom(roomId: _roomId!, userId: _myUserId!);
    }
    _api.offAllChessListeners();
    _reset();
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  void _registerListeners() {
    // roomJoined ─ server confirms the room
    _api.onChessRoomJoined((data) {
      _logger.i('♟ Chess [roomJoined]: $data');
      if (data is! Map) return;

      _roomId = data['roomId']?.toString();
      _turnPlayerId = data['turnPlayerId']?.toString();
      _players = data['players'] is List ? data['players'] as List : [];
      _isMyTurn = _turnPlayerId == _myUserId;

      // If only one player → waiting; if two → playing
      _setStatus(
        _players.length >= 2
            ? ChessOnlineStatus.playing
            : ChessOnlineStatus.waitingForOpponent,
      );
    });

    // waitingForOpponent ─ optional event some backends emit while waiting
    _api.onChessWaitingForOpponent((data) {
      _logger.i('♟ Chess [waitingForOpponent]: $data');
      _setStatus(ChessOnlineStatus.waitingForOpponent);
    });

    // moveMade ─ a move was played (by either player)
    _api.onChessMoveMade((data) {
      _logger.i('♟ Chess [moveMade]: $data');
      if (data is! Map) return;

      _lastMove = Map<String, dynamic>.from(data);
      _turnPlayerId = data['turnPlayerId']?.toString();
      _isMyTurn = _turnPlayerId == _myUserId;
      notifyListeners();
    });

    // gameOver
    _api.onChessGameOver((data) {
      _logger.i('♟ Chess [gameOver]: $data');
      _gameOverData =
          data is Map ? Map<String, dynamic>.from(data) : {};
      _setStatus(ChessOnlineStatus.gameOver);
    });

    // checkmate — same terminal state as gameOver for UI
    _api.onChessCheckmate((data) {
      _logger.i('♟ Chess [checkmate]: $data');
      _gameOverData =
          data is Map ? Map<String, dynamic>.from(data) : {};
      _setStatus(ChessOnlineStatus.gameOver);
    });

    _api.onChessDraw((data) {
      _logger.i('♟ Chess [draw]: $data');
      _gameOverData =
          data is Map ? Map<String, dynamic>.from(data) : {};
      _setStatus(ChessOnlineStatus.gameOver);
    });

    _api.onChessCheck((data) {
      _logger.i('♟ Chess [check]: $data');
    });

    // opponentLeft
    _api.onChessOpponentLeft((data) {
      _logger.i('♟ Chess [opponentLeft]: $data');
      _setStatus(ChessOnlineStatus.opponentLeft);
    });
  }

  void _setStatus(ChessOnlineStatus s) {
    _status = s;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _status = ChessOnlineStatus.error;
    notifyListeners();
  }

  void _clearError() => _errorMessage = null;

  void _reset() {
    _status = ChessOnlineStatus.idle;
    _roomId = null;
    _turnPlayerId = null;
    _players = [];
    _isMyTurn = false;
    _lastMove = null;
    _gameOverData = null;
    _errorMessage = null;
    _myUserId = null;
  }

  @override
  void dispose() {
    leaveAndCleanup();
    super.dispose();
  }
}
