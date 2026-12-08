import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grandMastii/core/api/services/socket_service.dart' as app;

import '../model/socket_events.dart';

/// Ludo real-time events on the **same** authenticated Socket.IO session as the
/// rest of the app (same pattern as online chess). Do not open a second [IO.io]
/// connection to the API host — that second client never completes handshake
/// while the main socket is already connected.
class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  final app.SocketService _app = app.SocketService();

  final _connectionController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _app.isConnected;

  String? get mySocketId => _app.rawSocket?.id;

  /// Ensures the shared app socket is connected (with JWT headers).
  Future<void> connect() async {
    if (_app.isConnected) {
      _connectionController.add(true);
      debugPrint('🔌 Ludo: already on shared socket (${mySocketId})');
      return;
    }

    debugPrint('🔌 Ludo: connecting shared app socket...');
    try {
      await _app.connect();
      _connectionController.add(_app.isConnected);
      if (_app.isConnected) {
        debugPrint('✅ Ludo: shared socket connected: $mySocketId');
      } else {
        debugPrint('❌ Ludo: shared socket connect finished but not connected');
      }
    } catch (e) {
      _connectionController.add(false);
      debugPrint('❌ Ludo: shared socket connect error: $e');
    }
  }

  void emitWithAck(
    String event,
    dynamic data, {
    required Function(dynamic ackData) callback,
    Duration timeout = const Duration(seconds: 8),
    VoidCallback? onTimeout,
  }) {
    final socket = _app.rawSocket;
    if (socket == null || !_app.isConnected) {
      debugPrint('⚠️ Cannot emitWithAck "$event" — not connected');
      callback(null);
      return;
    }

    debugPrint('📤 EMIT_ACK: $event | $data');

    var ackReceived = false;

    final timer = Timer(timeout, () {
      if (ackReceived) return;
      ackReceived = true;
      debugPrint('⏰ ACK timeout for "$event" — proceeding without ACK');
      onTimeout?.call();
      callback(null);
    });

    socket.emitWithAck(
      event,
      data,
      ack: (dynamic ackData) {
        if (ackReceived) return;
        ackReceived = true;
        timer.cancel();
        debugPrint('✅ ACK received for "$event" | $ackData');
        callback(ackData);
      },
    );
  }

  Future<dynamic> emitWithAckFuture(
    String event,
    dynamic data, {
    Duration timeout = const Duration(seconds: 8),
  }) {
    final completer = Completer<dynamic>();

    emitWithAck(
      event,
      data,
      callback: (ackData) {
        if (!completer.isCompleted) completer.complete(ackData);
      },
      timeout: timeout,
      onTimeout: () {
        if (!completer.isCompleted) completer.complete(null);
      },
    );

    return completer.future;
  }

  void emit(String event, [dynamic data]) {
    final socket = _app.rawSocket;
    if (socket == null || !_app.isConnected) {
      debugPrint('⚠️ Cannot emit "$event" — not connected');
      return;
    }
    debugPrint('📤 EMIT: $event | $data');
    socket.emit(event, data);
  }

  void on(String event, Function(dynamic) handler) {
    _app.rawSocket?.on(event, (data) {
      debugPrint('📥 ON: $event | $data');
      handler(data);
    });
  }

  void off(String event) {
    _app.rawSocket?.off(event);
  }

  void offGameListeners() {
    final gameEvents = [
      SocketEvents.gameStarted,
      SocketEvents.diceRolled,
      SocketEvents.pieceMoved,
      SocketEvents.pieceKilled,
      SocketEvents.turnChanged,
      SocketEvents.gameOver,
      SocketEvents.playerWon,
      SocketEvents.noValidMoves,
      SocketEvents.roomUpdated,
      SocketEvents.playerLeft,
      SocketEvents.playerDisconnected,
      SocketEvents.playerReconnected,
      SocketEvents.roomJoined,
      SocketEvents.roomError,
    ];
    for (final e in gameEvents) {
      _app.rawSocket?.off(e);
    }
    debugPrint('🧹 Game listeners cleared');
  }

  /// Does not tear down the app-wide socket — only clears ludo listeners.
  void disconnect() {
    offGameListeners();
    debugPrint('🔌 Ludo: listeners cleared (shared socket kept alive)');
  }

  void dispose() {
    if (!_connectionController.isClosed) {
      _connectionController.close();
    }
    disconnect();
  }
}
