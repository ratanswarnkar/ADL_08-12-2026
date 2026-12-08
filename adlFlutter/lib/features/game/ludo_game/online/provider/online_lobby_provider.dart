import 'package:flutter/material.dart';

import '../../constant/enum/enum.dart';
import '../../helper/ludo_voice_room_helper.dart';
import '../../helper/ludo_wallet_guard.dart';
import '../../repo/create_join_repo.dart';
import '../../res/utils.dart';
import '../service/socket_service.dart';
import 'online_game_provider.dart';

class OnlineLobbyProvider extends ChangeNotifier {
  final _socket = SocketService.instance;
  final _createJoinRepo = CreateJoinRepo();

  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  String _enteredRoomCode = '';
  String get enteredRoomCode => _enteredRoomCode;

  String? _apiRoomCode;
  String? get apiRoomCode => _apiRoomCode;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  void setRoomCode(String code) {
    _enteredRoomCode = code.toUpperCase();
    notifyListeners();
  }

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }
  //
  // Future<void> proceed({
  //   required String type,
  //   required OnlineGameProvider gameProvider,
  //   required VoidCallback onSuccess,
  //   String? amount,
  //   String? roomCode,
  //   String? userId,
  // }) async {
  //   _setLoading(true);
  //
  //   try {
  //     String finalRoomCode = '';
  //     // String userId = '';
  //     if (userId == null) {
  //       print("userId is comes to null");
  //       return;
  //     }
  //     if (type == 'create') {
  //       final apiResult = await _createJoinRepo.createRoomApi({
  //         "bet_amount": amount ?? "0",
  //       });
  //       if (!apiResult.isSuccess) {
  //         _setError(apiResult.message);
  //         toastMsg(apiResult.message);
  //         _setLoading(false);
  //         return;
  //       }
  //       print("Join API Data: ${apiResult.data}");
  //       print("Room Code: ${apiResult.data?['room_code']}");
  //       finalRoomCode = apiResult.data?['room_code'];
  //     } else {
  //       // ── JOIN ──
  //       final apiResult = await _createJoinRepo.joinRoomApi({
  //         'room_code': roomCode!.trim(),
  //       });
  //       if (!apiResult.isSuccess) {
  //         _setError(apiResult.message);
  //         toastMsg(apiResult.message);
  //         _setLoading(false);
  //         return;
  //       }
  //       print("Join API Data: ${apiResult.data}");
  //       print("Room Code: ${apiResult.data?['data']?['room_code']}");
  //       print("Room Code: ${apiResult.data?['room_code']}");
  //       // finalRoomCode = apiResult.data?['data']?['room_code'] ?? '';
  //       finalRoomCode = apiResult.data?['room_code'] ?? '';
  //       // userId = apiResult.data?['userId'].toString() ?? '';
  //     }
  //
  //     if (finalRoomCode.isEmpty) {
  //       print("Invalid room code from server");
  //       _setError('Invalid room code from server');
  //       toastMsg("Invalid room code from server");
  //       _setLoading(false);
  //       return;
  //     }
  //
  //     _apiRoomCode = finalRoomCode;
  //
  //     if (!_socket.isConnected) {
  //       _socket.connect();
  //       final connected = await _waitForConnection(timeoutSeconds: 5);
  //       if (!connected) {
  //         print("Invalid room code from server2");
  //         toastMsg("Could not connect to server.");
  //         _setError('Could not connect to server.');
  //         _setLoading(false);
  //         return;
  //       }
  //     }
  //
  //     gameProvider.init();
  //
  //     if (type == 'create') {
  //       gameProvider.createRoom(
  //         roomCode: finalRoomCode,
  //         playerId: userId.toString(),
  //       );
  //     } else {
  //       gameProvider.joinRoom(
  //         roomCode: finalRoomCode,
  //         playerId: userId.toString(),
  //       );
  //       // gameProvider.setState(OnlineProviderState.inLobby);
  //     }
  //     gameProvider.setState(OnlineProviderState.inLobby);
  //
  //     onSuccess();
  //     _setLoading(false);
  //   } catch (e) {
  //     debugPrint('❌ proceed error: $e');
  //     _setLoading(false);
  //     _setError('Something went wrong. Please try again.');
  //   }
  // }

  Future<void> proceed({
    required String type,
    required OnlineGameProvider gameProvider,
    required VoidCallback onSuccess,
    String? amount,
    String? roomCode,
    String? userId,
  }) async {
    if (_sessionExpired) {
      _setError('Session expired. Please login again.');
      return;
    }
    _setLoading(true);

    try {
      String finalRoomCode = '';
      if (userId == null || userId.trim().isEmpty) {
        debugPrint('userId is null or empty');
        _setError('Could not read your user id. Please login and try again.');
        _setLoading(false);
        return;
      }
      if (type == 'create') {
        final betAmount = int.tryParse(amount ?? '0') ?? 0;
        final uid = int.tryParse(userId.trim());
        if (uid == null) {
          _setError('Invalid user id');
          toastMsg('Invalid user id');
          _setLoading(false);
          return;
        }
        final walletBlock = await LudoWalletGuard.blockReasonIfCannotAfford(
          userId: uid,
          betAmount: betAmount,
        );
        if (walletBlock != null) {
          _setError(walletBlock);
          toastMsg(walletBlock);
          _setLoading(false);
          return;
        }
        final apiResult = await _createJoinRepo.createRoomApi({
          'userId': uid,
          'bet_amount': betAmount,
        });
        if (!apiResult.isSuccess) {
          _setError(apiResult.message);
          toastMsg(apiResult.message);
          _setLoading(false);
          return;
        }
        print("Join API Data: ${apiResult.data}");
        finalRoomCode = extractLudoRoomCodeFromApiData(apiResult.data) ?? '';
      } else {
        // ── JOIN ──
        final uid = int.tryParse(userId.trim());
        if (uid == null) {
          _setError('Invalid user id');
          toastMsg('Invalid user id');
          _setLoading(false);
          return;
        }
        final knownBet = int.tryParse(amount ?? '0') ?? 0;
        if (knownBet > 0) {
          final preBlock = await LudoWalletGuard.blockReasonIfCannotAfford(
            userId: uid,
            betAmount: knownBet,
          );
          if (preBlock != null) {
            _setError(preBlock);
            toastMsg(preBlock);
            _setLoading(false);
            return;
          }
        }
        final apiResult = await _createJoinRepo.joinRoomApi({
          'room_code': roomCode!.trim(),
          'userId': uid,
        });
        if (!apiResult.isSuccess) {
          _setError(apiResult.message);
          toastMsg(apiResult.message);
          _setLoading(false);
          return;
        }
        final resolvedBet = () {
          final fromApi =
              LudoWalletGuard.extractBetAmountFromApiData(apiResult.data);
          return fromApi > 0 ? fromApi : knownBet;
        }();
        if (resolvedBet > 0) {
          final postBlock = await LudoWalletGuard.blockReasonIfCannotAfford(
            userId: uid,
            betAmount: resolvedBet,
          );
          if (postBlock != null) {
            _setError(postBlock);
            toastMsg(postBlock);
            _setLoading(false);
            return;
          }
        }
        print("Join API Data: ${apiResult.data}");
        finalRoomCode =
            extractLudoRoomCodeFromApiData(apiResult.data) ?? roomCode.trim();
      }

      if (finalRoomCode.isEmpty) {
        debugPrint('Ludo lobby: API returned no room_code');
        _setError('Invalid room code from server');
        toastMsg('Invalid room code from server');
        _setLoading(false);
        return;
      }

      _apiRoomCode = finalRoomCode;

      await gameProvider.init();

      var socketReady = _socket.isConnected;
      if (!socketReady) {
        await _socket.connect();
        // Room code is fine; this waits for Socket.IO (shared with main app).
        socketReady = await _waitForConnection(timeoutSeconds: 15);
        if (!socketReady) {
          debugPrint(
            'Ludo lobby: socket still disconnected after wait (room=$finalRoomCode). '
            'Check Socket.IO URL/path vs backend.',
          );
          // Non-blocking: room is created successfully on REST.
          toastMsg('Room created. Socket connecting in background...');
        }
      }

      // Always call create/join. OnlineGameProvider now queues pending room
      // and emits join_room automatically when socket reconnects.
      if (type == 'create') {
        gameProvider.createRoom(
          roomCode: finalRoomCode,
          playerId: userId.toString(),
        );
      } else {
        gameProvider.joinRoom(
          roomCode: finalRoomCode,
          playerId: userId.toString(),
        );
        // gameProvider.setState(OnlineProviderState.inLobby);
      }
      // Keep users in lobby until socket is stable and room updates arrive.
      gameProvider.setState(OnlineProviderState.inLobby);

      onSuccess();
      _setLoading(false);
    } catch (e) {
      debugPrint('❌ proceed error: $e');
      _setLoading(false);
      final raw = e.toString();
      if (raw.toLowerCase().contains('session expired') ||
          raw.toLowerCase().contains('unauthorised') ||
          raw.toLowerCase().contains('unauthorized') ||
          raw.toLowerCase().contains('token invalid') ||
          raw.toLowerCase().contains('token expired')) {
        _sessionExpired = true;
        _setError('Session expired. Please login again.');
      } else {
        _setError('Something went wrong. Please try again.');
      }
    }
  }

  bool _isCancelLoading = false;
  bool get isCancelLoading => _isCancelLoading;
  Future<void> cancelRoomAPi(dynamic data) async {
    _isCancelLoading = true;
    notifyListeners();
    try {
      _createJoinRepo.cancelRoomApi({}).then((v) {
        if (v.isSuccess) {
        } else {
          debugPrint(v.message);
        }
        _isCancelLoading = false;
        notifyListeners();
      });
    } catch (e) {
      debugPrint("Error During cancelRoomAPi $e");
      _isCancelLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _enteredRoomCode = '';
    _apiRoomCode = null;
    _errorMsg = null;
    _isLoading = false;
    _sessionExpired = false;
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ════════════════════════════════════════════════════════════════

  /// Waits up to [timeoutSeconds] for Socket.IO `connect` (100ms poll).
  Future<bool> _waitForConnection({required int timeoutSeconds}) async {
    final maxTicks = timeoutSeconds * 10;
    var elapsed = 0;
    while (!_socket.isConnected && elapsed < maxTicks) {
      await Future.delayed(const Duration(milliseconds: 100));
      elapsed++;
    }
    return _socket.isConnected;
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMsg = msg;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      _errorMsg = null;
      notifyListeners();
    });
  }
}
