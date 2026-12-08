import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_controller.dart';
import 'package:grandMastii/features/game/components/piece.dart';
import 'package:grandMastii/features/game/helper/helper_methods.dart';
import 'package:grandMastii/features/game/services/theme_managing_service.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:provider/provider.dart';

void _gameSnack(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(message)));
}

Future<String?> _legacyGameUserId() async {
  final u = await AuthLocalDataSource().getCurrentUser();
  return u?.id.toString();
}

class GameController extends ChangeNotifier {
  final TextEditingController codeController = TextEditingController();
  String gameName = "Chess Game";
  String? _gameRoomId;
  Map<String, dynamic>? _liveGameData;
  Map<String, dynamic>? get liveGameData => _liveGameData;
  int _status = 0;
  int? selectedGameType;
  bool _isLoading = false;
  bool? _isWhite;
  bool _showCopyIcon = false;
  bool _isReadOnly = false;
  ChessAI? computerOpponent;
  BuildContext? context;

  final ApiClient _socketApi = ApiClient.instance;
  bool _socketOnlineMode = false;
  String _socketMyUserId = '';
  bool _socketListenersAttached = false;
  String? _lastSocketRemoteApplyKey;

  /// Prevents firing [onWinnerDetected] twice for the same online match.
  bool _socketOutcomeNotified = false;

  bool get isSocketOnline => _socketOnlineMode;
  String get socketMyUserId => _socketMyUserId;

  // Add callback for winner/loser detection
  Function(String winnerId, String loserId, String winnerName)?
  onWinnerDetected;

  int _gameTypeId = 0;
  int get gameTypeId => _gameTypeId;

  setGameTypeId(int id) {
    _gameTypeId = id;
    notifyListeners();
  }

  /// Socket chess after [WaitingScreen]: no Firestore board/turn writes.
  void configureSocketOnlineSession({
    required String roomId,
    required String myUserId,
    required List<Map<String, dynamic>> players,
    required bool initialIsWhiteTurn,
    required String? initialTurnPlayerId,
    required bool iCreatedLobby,
  }) {
    final my = myUserId.trim();
    final pd = players.map((p) {
      final m = Map<String, dynamic>.from(p);
      final uid = m['userId']?.toString().trim() ?? '';
      final iw = m['isWhite'];
      if (iw is num) m['isWhite'] = iw != 0;
      if (iw is String) {
        final s = iw.toLowerCase();
        m['isWhite'] = s == 'true' || s == '1';
      }
      if (m['isWhite'] == null) {
        m['isWhite'] = iCreatedLobby ? (uid == my) : (uid != my);
      }
      return m;
    }).toList();

    _socketOnlineMode = true;
    _socketMyUserId = my;
    _socketListenersAttached = false;
    _lastSocketRemoteApplyKey = null;
    _socketOutcomeNotified = false;
    _gameRoomId = roomId;
    selectedGameType = 1;
    _liveGameData = {
      'playerData': pd,
      'isWhiteTurn': initialIsWhiteTurn,
      'turnPlayerId': (initialTurnPlayerId ?? '').toString(),
      'winnerId': '',
      'loserId': '',
      'status': 1,
    };
    isWhiteTurn = initialIsWhiteTurn;
    Map<String, dynamic>? me;
    for (final e in pd) {
      if (e['userId']?.toString().trim() == _socketMyUserId) {
        me = e;
        break;
      }
    }
    me ??= pd.isNotEmpty ? pd.first : null;
    _isWhite = me != null && me['isWhite'] == true;
    isMyTurn = (initialTurnPlayerId ?? '').toString().trim() == _socketMyUserId;
    if (_gameRoomId != null && _gameRoomId!.isNotEmpty && _socketMyUserId.isNotEmpty) {
      GameEmojiController.instance.bindSession(
        gameId: _gameRoomId!,
        myUserId: _socketMyUserId,
      );
    }
    notifyListeners();
  }

  Future<void> attachSocketChessListeners() async {
    if (!_socketOnlineMode || _socketListenersAttached) return;
    _socketListenersAttached = true;
    try {
      await _socketApi.connectSocket();
    } catch (_) {}
    // Listen: `moveUpdate` (pair with emit `makeMove` below). If your server only
    // sends `moveMade`, add: _socketApi.onChessMoveMade(_handleSocketMovePacket);
    _socketApi.onChessMoveUpdate(_handleSocketMovePacket);
    _socketApi.onChessMoveMade(_handleSocketMovePacket);
    _socketApi.onChessCheck(_handleSocketCheckPacket);
    _socketApi.onChessCheckmate(_handleSocketCheckmatePacket);
    _socketApi.onChessDraw(_handleSocketDrawPacket);
    _socketApi.onChessGameOver(_handleSocketGameOverPacket);
  }

  void detachSocketChessListeners({bool includeGameOver = true}) {
    GameEmojiController.instance.unbindSession();
    if (!_socketListenersAttached) return;
    _socketListenersAttached = false;
    _socketApi.offChessMoveUpdate();
    _socketApi.offChessMoveMade();
    _socketApi.offChessCheck();
    _socketApi.offChessCheckmate();
    _socketApi.offChessDraw();
    if (includeGameOver) {
      _socketApi.offChessGameOver();
    }
  }

  /// Apply game-over from socket even if gameplay listeners were detached.
  void applySocketGameOverFromEvent(Map<String, dynamic> m) {
    final rid = (m['roomId'] ?? m['room_id'] ?? m['chessRoomId'])?.toString();
    if (rid != null &&
        rid.isNotEmpty &&
        _gameRoomId != null &&
        rid != _gameRoomId) {
      return;
    }

    if (_liveGameData == null && _gameRoomId != null) {
      _liveGameData = {
        'playerData': <Map<String, dynamic>>[],
        'isWhiteTurn': isWhiteTurn,
        'turnPlayerId': '',
        'winnerId': '',
        'loserId': '',
        'status': 0,
      };
    }
    if (_liveGameData == null) return;

    final w = m['winnerId'] ?? m['winner_id'];
    final l = m['loserId'] ?? m['loser_id'];
    if (w != null) _liveGameData!['winnerId'] = w.toString();
    if (l != null) _liveGameData!['loserId'] = l.toString();
    _liveGameData!['status'] = 0;
    _socketOutcomeNotified = false;
    notifyListeners();
    _notifySocketTerminalOutcomeIfNeeded();
  }

  /// Clears inline / voice-room chess without ending the match on the server.
  void clearSocketChessSession({bool keepGameOverListener = false}) {
    detachSocketChessListeners(includeGameOver: !keepGameOverListener);
    _socketOnlineMode = false;
    _socketMyUserId = '';
    _socketListenersAttached = false;
    _lastSocketRemoteApplyKey = null;
    _socketOutcomeNotified = false;
    _gameRoomId = null;
    _liveGameData = null;
    selectedGameType = 0;
    selectedPiece = null;
    selectedRow = -1;
    selectedCol = -1;
    validMoves.clear();
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();
    checkStatus = false;
    isWhiteTurn = true;
    _isWhite = true;
    isMyTurn = false;
    board = List.generate(8, (_) => List<ChessPiece?>.filled(8, null));
    whiteKingPosition = [7, 4];
    blackKingPosition = [0, 4];
    notifyListeners();
  }

  void _logSocketPayload(String eventName, dynamic data) {
    try {
      final pretty = const JsonEncoder.withIndent('  ').convert(data);
      debugPrint('Chess socket [$eventName] payload start');
      for (final line in pretty.split('\n')) {
        debugPrint('Chess socket [$eventName] $line');
      }
      debugPrint('Chess socket [$eventName] payload end');
    } catch (_) {
      debugPrint('Chess socket [$eventName] raw: $data');
    }
  }

  void _syncWinnerLoserFromSocketMap(Map<String, dynamic> m) {
    if (_liveGameData == null) return;
    final w = m['winnerId'] ?? m['winner_id'] ?? m['winner'];
    final l = m['loserId'] ?? m['loser_id'] ?? m['loser'];
    if (w != null) _liveGameData!['winnerId'] = w.toString();
    if (l != null) _liveGameData!['loserId'] = l.toString();
  }

  /// When the server sends only [winnerId], derive the other seat for UI / callbacks.
  void _ensureSocketLoserIfWinnerKnown() {
    if (_liveGameData == null) return;
    final w = (_liveGameData!['winnerId'] ?? '').toString().trim();
    var l = (_liveGameData!['loserId'] ?? '').toString().trim();
    if (w.isEmpty || l.isNotEmpty) return;
    final pd = _liveGameData!['playerData'];
    if (pd is! List) return;
    for (final e in pd) {
      if (e is! Map) continue;
      final uid = e['userId']?.toString().trim() ?? '';
      if (uid.isEmpty || _socketUserIdsMatch(uid, w)) continue;
      _liveGameData!['loserId'] = uid;
      return;
    }
  }

  /// Fires [onWinnerDetected] once both IDs are known (inferred or from socket).
  void _notifySocketTerminalOutcomeIfNeeded() {
    if (!_socketOnlineMode || _socketOutcomeNotified || _liveGameData == null) {
      return;
    }
    _ensureSocketLoserIfWinnerKnown();
    final w = (_liveGameData!['winnerId'] ?? '').toString().trim();
    final l = (_liveGameData!['loserId'] ?? '').toString().trim();
    if (w.isEmpty || l.isEmpty) return;
    _socketOutcomeNotified = true;
    var winnerName = 'Opponent';
    try {
      final players = List<Map<String, dynamic>>.from(
        (_liveGameData!['playerData'] as List).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      );
      final winner = players.firstWhere(
        (p) => _socketUserIdsMatch(p['userId']?.toString() ?? '', w),
        orElse: () => <String, dynamic>{},
      );
      winnerName =
          winner['name']?.toString() ??
          winner['userName']?.toString() ??
          winnerName;
    } catch (_) {}
    onWinnerDetected?.call(w, l, winnerName);
  }

  /// Side that just moved delivered mate: [moverIsWhite] is the attacker's color.
  void _setSocketWinnerLoserForMoverColor(bool moverIsWhite) {
    if (_liveGameData == null) return;
    final pd = _liveGameData!['playerData'];
    if (pd is! List) return;
    for (final e in pd) {
      if (e is! Map) continue;
      final row = Map<String, dynamic>.from(e);
      final iw = GameController._boolLoose(row['isWhite']);
      final uid = row['userId']?.toString().trim() ?? '';
      if (uid.isEmpty) continue;
      if (iw == moverIsWhite) {
        _liveGameData!['winnerId'] = uid;
      } else {
        _liveGameData!['loserId'] = uid;
      }
    }
  }

  void _inferWinnerLoserFromBoardCheckmate() {
    if (_liveGameData == null) return;
    final pd = _liveGameData!['playerData'];
    if (pd is! List) return;
    final winnerIsWhite = !isWhiteTurn;
    String? winnerId;
    String? loserId;
    for (final e in pd) {
      if (e is! Map) continue;
      final row = Map<String, dynamic>.from(e);
      final iw = _boolLoose(row['isWhite']);
      final uid = row['userId']?.toString();
      if (uid == null || uid.trim().isEmpty) continue;
      if (iw == winnerIsWhite) {
        winnerId = uid;
      } else {
        loserId = uid;
      }
    }
    if (winnerId != null) _liveGameData!['winnerId'] = winnerId;
    if (loserId != null) _liveGameData!['loserId'] = loserId;
  }

  void _applySocketCheckDrawMateFlags(
    Map<String, dynamic> root,
    Map<String, dynamic>? innerMove,
  ) {
    final merged = <String, dynamic>{...root, ...(innerMove ?? {})};

    final isDraw = _boolLoose(
      merged['isDraw'] ?? merged['draw'] ?? merged['drawDeclared'],
    );
    final isCheckmate = _boolLoose(
      merged['isCheckmate'] ?? merged['checkmate'] ?? merged['isMate'],
    );
    final hasCheckKey =
        merged.containsKey('isCheck') ||
        merged.containsKey('inCheck') ||
        merged.containsKey('check');
    final isCheck = _boolLoose(
      merged['isCheck'] ?? merged['inCheck'] ?? merged['check'],
    );

    if (hasCheckKey) {
      checkStatus = isCheck;
      _syncSocketCheckHighlightsFromBoard();
      debugPrint('Chess socket flags -> isCheck=$isCheck');
    } else {
      // Backend may omit isCheck; infer from board + side-to-move.
      checkStatus = isKingInCheck(isWhiteTurn);
      _syncSocketCheckHighlightsFromBoard();
      debugPrint('Chess socket flags -> inferred isCheck=$checkStatus');
    }
    if (isCheckmate) {
      _syncWinnerLoserFromSocketMap(merged);
      _syncSocketCheckHighlightsFromBoard();
      debugPrint(
        'Chess socket flags -> isCheckmate=true winner=${_liveGameData?['winnerId']} loser=${_liveGameData?['loserId']}',
      );
    } else if (checkStatus && isCheckMate(isWhiteTurn)) {
      // Fallback when backend omits checkmate flag but board state is terminal.
      _inferWinnerLoserFromBoardCheckmate();
      debugPrint(
        'Chess socket flags -> inferred checkmate winner=${_liveGameData?['winnerId']} loser=${_liveGameData?['loserId']}',
      );
    }
    if (isDraw) {
      if (_liveGameData != null) {
        _liveGameData!['winnerId'] = '';
        _liveGameData!['loserId'] = '';
      }
      _clearSocketCheckHighlights();
      debugPrint('Chess socket flags -> isDraw=true');
    }
  }

  void _handleSocketGameOverPacket(dynamic data) {
    if (data is! Map) return;
    _logSocketPayload('gameOver', data);
    if (!_socketOnlineMode && _gameRoomId == null) return;
    applySocketGameOverFromEvent(Map<String, dynamic>.from(data));
  }

  void _handleSocketCheckPacket(dynamic data) {
    if (!_socketOnlineMode || data is! Map) return;
    _logSocketPayload('check', data);
    final m = Map<String, dynamic>.from(data);
    final rid = (m['roomId'] ?? m['room_id'] ?? m['chessRoomId'])?.toString();
    if (rid != null && rid.isNotEmpty && rid != _gameRoomId) return;

    final hasCheckKey =
        m.containsKey('isCheck') ||
        m.containsKey('inCheck') ||
        m.containsKey('check');
    final nowCheck = hasCheckKey
        ? _boolLoose(m['isCheck'] ?? m['inCheck'] ?? m['check'])
        : true;
    checkStatus = nowCheck;
    _syncSocketCheckHighlightsFromBoard();
    debugPrint('Chess socket [check] applied checkStatus=$checkStatus');
    notifyListeners();
  }

  void _handleSocketCheckmatePacket(dynamic data) {
    if (!_socketOnlineMode || data is! Map) return;
    _logSocketPayload('checkmate', data);
    final m = Map<String, dynamic>.from(data);
    final rid = (m['roomId'] ?? m['room_id'] ?? m['chessRoomId'])?.toString();
    if (rid != null && rid.isNotEmpty && rid != _gameRoomId) return;
    _syncWinnerLoserFromSocketMap(m);
    checkStatus = false;
    _clearSocketCheckHighlights();
    notifyListeners();
    _notifySocketTerminalOutcomeIfNeeded();
  }

  void _handleSocketDrawPacket(dynamic data) {
    if (!_socketOnlineMode || data is! Map) return;
    _logSocketPayload('draw', data);
    final m = Map<String, dynamic>.from(data);
    final rid = (m['roomId'] ?? m['room_id'] ?? m['chessRoomId'])?.toString();
    if (rid != null && rid.isNotEmpty && rid != _gameRoomId) return;
    if (_liveGameData != null) {
      _liveGameData!['winnerId'] = '';
      _liveGameData!['loserId'] = '';
    }
    checkStatus = false;
    _clearSocketCheckHighlights();
    notifyListeners();
  }

  void _syncSocketTurnFromPayload(Map<String, dynamic> m) {
    if (_liveGameData == null) return;
    if (m['turnPlayerId'] != null) {
      _liveGameData!['turnPlayerId'] = m['turnPlayerId'].toString();
    }
    final v = m['isWhiteTurn'];
    if (v != null) {
      if (v is bool) {
        isWhiteTurn = v;
      } else if (v is num) {
        isWhiteTurn = v != 0;
      }
      _liveGameData!['isWhiteTurn'] = isWhiteTurn;
    } else if (m['turnPlayerId'] != null ||
        _liveGameData!['turnPlayerId'] != null) {
      final tp = (_liveGameData!['turnPlayerId'] ?? m['turnPlayerId'])
          .toString();
      try {
        final pd = _liveGameData!['playerData'];
        if (pd is List) {
          for (final e in pd) {
            if (e is! Map) continue;
            final row = Map<String, dynamic>.from(e);
            if (_socketUserIdsMatch(row['userId']?.toString() ?? '', tp)) {
              final iw = row['isWhite'];
              if (iw is bool) {
                isWhiteTurn = iw;
              } else if (iw is num) {
                isWhiteTurn = iw != 0;
              }
              _liveGameData!['isWhiteTurn'] = isWhiteTurn;
              break;
            }
          }
        }
      } catch (_) {}
    }
    isMyTurn =
        _liveGameData!['turnPlayerId'].toString().trim() == _socketMyUserId;
  }

  void _advanceTurnLocalSocket() {
    if (_liveGameData == null) return;
    isWhiteTurn = !isWhiteTurn;
    final pd = List<Map<String, dynamic>>.from(
      _liveGameData!['playerData'] as List,
    );
    Map<String, dynamic>? next;
    for (final e in pd) {
      if (e['isWhite'] == isWhiteTurn) {
        next = e;
        break;
      }
    }
    next ??= pd.isNotEmpty ? pd.first : null;
    if (next != null) {
      _liveGameData!['turnPlayerId'] = next['userId']?.toString() ?? '';
    }
    _liveGameData!['isWhiteTurn'] = isWhiteTurn;
    isMyTurn =
        _liveGameData!['turnPlayerId'].toString().trim() == _socketMyUserId;
  }

  List<int>? _parseSocketMoveCoord(dynamic v) {
    if (v == null) return null;
    if (v is String) {
      final t = v.trim();
      if (t.length >= 2) return chessAlgebraicToSquare(t);
    }
    if (v is List && v.length >= 2) {
      final a = int.tryParse(v[0].toString());
      final b = int.tryParse(v[1].toString());
      if (a != null && b != null) return [a, b];
    }
    return null;
  }

  bool _socketUserIdsMatch(String a, String b) {
    final sa = a.trim();
    final sb = b.trim();
    if (sa == sb) return true;
    final ia = int.tryParse(sa.replaceAll(RegExp(r'[^\d]'), ''));
    final ib = int.tryParse(sb.replaceAll(RegExp(r'[^\d]'), ''));
    return ia != null && ib != null && ia == ib;
  }

  static bool _is8x8BoardGrid(dynamic board) {
    if (board is! List || board.length != 8) return false;
    final first = board[0];
    return first is List && first.length == 8;
  }

  static ChessPieceType _pieceTypeFromServer(dynamic v) {
    final s = v?.toString().split('.').last.toLowerCase() ?? 'pawn';
    switch (s) {
      case 'rook':
        return ChessPieceType.rook;
      case 'knight':
        return ChessPieceType.knight;
      case 'bishop':
        return ChessPieceType.bishop;
      case 'queen':
        return ChessPieceType.queen;
      case 'king':
        return ChessPieceType.king;
      default:
        return ChessPieceType.pawn;
    }
  }

  static bool _boolLoose(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.toLowerCase();
      return s == 'true' || s == '1';
    }
    return false;
  }

  /// True when this cell should show no piece (`null` in JSON is normal for empty squares).
  static bool boardCellIsVacant(dynamic cell) {
    if (cell == null) return true;
    if (cell is String && cell.trim().toLowerCase() == 'null') return true;
    if (cell is Map) {
      final map = Map<String, dynamic>.from(cell);
      if (map.isEmpty) return true;
      if (map['empty'] == true) return true;
      if (map['type'] == null) return true;
    }
    return false;
  }

  /// `moveUpdate` board: 8 rows × 8 cells, each cell `null` or `{ type, isWhite }`.
  void applySocketAuthoritativeBoardGrid(List<dynamic> grid) {
    if (!_is8x8BoardGrid(grid)) {
      debugPrint(
        'applySocketAuthoritativeBoardGrid: invalid grid (need 8×8 rows)',
      );
      return;
    }
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();

    for (int row = 0; row < 8; row++) {
      final rowList = grid[row];
      if (rowList is! List || rowList.length != 8) {
        debugPrint('applySocketAuthoritativeBoardGrid: bad row $row');
        return;
      }
      for (int col = 0; col < 8; col++) {
        board[row][col] = null;
        final cell = rowList[col];
        if (boardCellIsVacant(cell)) continue;
        if (cell is! Map) continue;
        final map = Map<String, dynamic>.from(cell);
        final pieceType = _pieceTypeFromServer(map['type']);
        final isW = _boolLoose(map['isWhite']);
        final path = GameThemeService.pieceImagePathForSync(
          map['type']?.toString() ?? 'pawn',
          isW,
        );
        board[row][col] = ChessPiece(
          type: pieceType,
          isWhite: isW,
          imagePath: path,
        );
        if (pieceType == ChessPieceType.king) {
          if (isW) {
            whiteKingPosition = [row, col];
          } else {
            blackKingPosition = [row, col];
          }
        }
      }
    }

    selectedPiece = null;
    selectedRow = -1;
    selectedCol = -1;
    validMoves = [];
    _rebuildCapturedListsFromBoard();
    checkStatus = isKingInCheck(isWhiteTurn);
    _syncSocketCheckHighlightsFromBoard();
    notifyListeners();
  }

  void _rebuildCapturedListsFromBoard() {
    final expected = <ChessPieceType, int>{
      ChessPieceType.pawn: 8,
      ChessPieceType.rook: 2,
      ChessPieceType.knight: 2,
      ChessPieceType.bishop: 2,
      ChessPieceType.queen: 1,
    };
    final whitePresent = <ChessPieceType, int>{};
    final blackPresent = <ChessPieceType, int>{};

    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p == null || !expected.containsKey(p.type)) continue;
        final target = p.isWhite ? whitePresent : blackPresent;
        target[p.type] = (target[p.type] ?? 0) + 1;
      }
    }

    whitePiecesTaken.clear();
    blackPiecesTaken.clear();

    for (final entry in expected.entries) {
      final type = entry.key;
      final needWhiteCaptured = entry.value - (whitePresent[type] ?? 0);
      final needBlackCaptured = entry.value - (blackPresent[type] ?? 0);
      final typeName = type.name;

      for (int i = 0; i < needWhiteCaptured; i++) {
        whitePiecesTaken.add(
          ChessPiece(
            type: type,
            isWhite: true,
            imagePath: GameThemeService.pieceImagePathForSync(typeName, true),
          ),
        );
      }
      for (int i = 0; i < needBlackCaptured; i++) {
        blackPiecesTaken.add(
          ChessPiece(
            type: type,
            isWhite: false,
            imagePath: GameThemeService.pieceImagePathForSync(typeName, false),
          ),
        );
      }
    }
  }

  List<int>? _socketSquareFromRowColMap(
    Map<String, dynamic> mm,
    String prefix,
  ) {
    final rKey = '${prefix}Row';
    final cKey = '${prefix}Col';
    if (!mm.containsKey(rKey) || !mm.containsKey(cKey)) return null;
    final r = int.tryParse(mm[rKey].toString());
    final c = int.tryParse(mm[cKey].toString());
    if (r == null || c == null || !isInBoard(r, c)) return null;
    return [r, c];
  }

  void _handleSocketMovePacket(dynamic data) {
    if (!_socketOnlineMode || data is! Map) return;
    _logSocketPayload('moveUpdate/moveMade', data);
    final m = Map<String, dynamic>.from(data);
    final rid = m['roomId']?.toString();
    if (rid != null && rid.isNotEmpty && rid != _gameRoomId) return;

    _syncSocketTurnFromPayload(m);

    final moveNest = m['move'];
    Map<String, dynamic>? innerMove;
    if (moveNest is Map) innerMove = Map<String, dynamic>.from(moveNest);
    List<int>? from = _parseSocketMoveCoord(m['from']);
    List<int>? to = _parseSocketMoveCoord(m['to']);
    if (innerMove != null) {
      from ??= _parseSocketMoveCoord(innerMove['from']);
      to ??= _parseSocketMoveCoord(innerMove['to']);
      from ??= _socketSquareFromRowColMap(innerMove, 'from');
      to ??= _socketSquareFromRowColMap(innerMove, 'to');
    }
    final captureRaw =
        m['isCapture'] ??
        m['capture'] ??
        innerMove?['isCapture'] ??
        innerMove?['capture'];
    final inferredCapture = _inferCaptureFromCurrentBoard(from, to);
    final captureFlag = captureRaw == null
        ? inferredCapture
        : _boolLoose(captureRaw);
    debugPrint(
      'Chess socket move capture -> isCapture=$captureFlag (broadcast=${captureRaw != null}, inferred=$inferredCapture)',
    );

    dynamic rawBoard = m['board'];
    if (rawBoard == null && innerMove != null) {
      rawBoard = innerMove['board'];
    }
    if (rawBoard != null && _is8x8BoardGrid(rawBoard)) {
      applySocketAuthoritativeBoardGrid(rawBoard as List<dynamic>);
      _setLastMoveHighlight(from, to);
      _applySocketCheckDrawMateFlags(m, innerMove);
      notifyListeners();
      _notifySocketTerminalOutcomeIfNeeded();
      return;
    }

    if (rawBoard != null) {
      updateBoardFromFirebase(
        rawBoard as List<dynamic>,
        whiteCapturedData: m['whitePiecesTaken'] as List<dynamic>?,
        blackCapturedData: m['blackPiecesTaken'] as List<dynamic>?,
      );
      _setLastMoveHighlight(from, to);
      _applySocketCheckDrawMateFlags(m, innerMove);
      notifyListeners();
      _notifySocketTerminalOutcomeIfNeeded();
      return;
    }

    final uid = m['userId']?.toString() ?? m['user_id']?.toString() ?? '';

    if (from != null &&
        to != null &&
        uid.isNotEmpty &&
        !_socketUserIdsMatch(uid, _socketMyUserId)) {
      final dedupe = '$uid:${from[0]},${from[1]}->${to[0]},${to[1]}';
      if (_lastSocketRemoteApplyKey != dedupe) {
        _lastSocketRemoteApplyKey = dedupe;
        executeMoveFromFirebase(from[0], from[1], to[0], to[1]);
      }
    }
    _setLastMoveHighlight(from, to);
    _applySocketCheckDrawMateFlags(m, innerMove);
    notifyListeners();
    _notifySocketTerminalOutcomeIfNeeded();
  }

  /// 8×8 authority snapshot for `makeMove` payloads.
  /// **Empty squares use JSON `null`** — that is correct (middle ranks are often all null).
  List<dynamic> _boardGridSnapshotForSocket() {
    final out = <dynamic>[];
    for (var r = 0; r < 8; r++) {
      final row = <dynamic>[];
      for (var c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p == null) {
          row.add(null);
        } else {
          row.add({'type': p.type.name, 'isWhite': p.isWhite});
        }
      }
      out.add(row);
    }
    return out;
  }

  // Getters
  String? get gameRoomId => _gameRoomId;
  int get status => _status;
  bool get isLoading => _isLoading;
  bool? get isWhite => _isWhite;
  bool get showCopyIcon => _showCopyIcon;
  bool get isReadOnly => _isReadOnly;

  // Setter for isReadOnly
  set isReadOnly(bool value) {
    _isReadOnly = value;
    notifyListeners();
  }

  /// Initialize the game based on the selected type
  Future<void> initGame(int gameType, BuildContext context) async {
    selectedGameType = gameType;
    debugPrint("Initializing game with type: $gameType");

    switch (gameType) {
      case 1:
        // Online game - find or create room
        final roomCode = await findOrCreateGameRoom(context);
        if (roomCode != null) {
          listenToGameRoom(roomCode, context);
        } else {
          debugPrint("Failed to create or find game room");
          _gameSnack(context, "Failed to create or find game room");
        }
        break;
      case 2:
        context.go(RoutePath.home);
        break;
      case 3:
        debugPrint("Navigating to Play with Friend screen");
        context.go(RoutePath.home);
        break;
      default:
        debugPrint("Unknown game type: $gameType");
        break;
    }
  }

  /// Generate random room name
  String generateRandomName() {
    const chars = 'abcdefghijklmnopqrstuvwxyz';
    final rand = Random();
    int length = rand.nextBool() ? 5 : 6;
    return List.generate(
      length,
      (index) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  /// Generate channel code for Agora
  String generateChannelCode() {
    const chars = 'AB23HK';
    final rand = Random();
    return List.generate(
      6,
      (index) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  /// Get user profile data from local auth store.
  Future<Map<String, String>?> _getUserProfileData(BuildContext context) async {
    try {
      final u = await AuthLocalDataSource().getCurrentUser();
      if (u == null) {
        debugPrint("No logged-in user");
        return null;
      }
      final userName = u.username ?? u.name ?? '';
      final userId = u.id.toString();
      if (userName.isEmpty || userId.isEmpty) {
        debugPrint("Username or userId is empty");
        return null;
      }
      return {'userName': userName, 'userId': userId};
    } catch (e) {
      debugPrint("Error getting user profile data: $e");
      return null;
    }
  }

  /// Clean up abandoned rooms (rooms with inactive players)
  Future<void> _cleanupAbandonedRooms() async {
    try {
      final now = DateTime.now();
      final timeoutDuration = Duration(minutes: 5); // 5 minutes timeout

      // Get all rooms that are waiting for players
      QuerySnapshot waitingRooms = await FirebaseFirestore.instance
          .collection('games')
          .where('status', isEqualTo: 0)
          .get();

      for (var roomDoc in waitingRooms.docs) {
        final roomData = roomDoc.data() as Map<String, dynamic>;
        final createdAt = roomData['createdAt'] as Timestamp?;
        final lastActivity = roomData['lastActivity'] as Timestamp?;
        final playerData = List<Map<String, dynamic>>.from(
          roomData['playerData'] ?? [],
        );

        // Check if room is abandoned (no activity for 5 minutes)
        if (createdAt != null) {
          final roomAge = now.difference(createdAt.toDate());
          if (roomAge > timeoutDuration) {
            debugPrint("Cleaning up abandoned room: ${roomDoc.id}");
            await roomDoc.reference.delete();
            continue;
          }
        }

        // Check if room has inactive players
        if (lastActivity != null) {
          final timeSinceLastActivity = now.difference(lastActivity.toDate());
          if (timeSinceLastActivity > timeoutDuration) {
            debugPrint("Cleaning up room with inactive players: ${roomDoc.id}");
            await roomDoc.reference.delete();
            continue;
          }
        }

        // Check if room has only one player for too long
        if (playerData.length == 1) {
          final firstPlayerJoinTime =
              roomData['firstPlayerJoinTime'] as Timestamp?;
          if (firstPlayerJoinTime != null) {
            final timeSinceFirstPlayer = now.difference(
              firstPlayerJoinTime.toDate(),
            );
            if (timeSinceFirstPlayer > timeoutDuration) {
              debugPrint(
                "Cleaning up room with single player for too long: ${roomDoc.id}",
              );
              await roomDoc.reference.delete();
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error cleaning up abandoned rooms: $e");
    }
  }

  /// Update room activity timestamp
  Future<void> _updateRoomActivity(String roomId) async {
    try {
      await FirebaseFirestore.instance.collection('games').doc(roomId).update({
        'lastActivity': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error updating room activity: $e");
    }
  }

  /// Handle player disconnection
  Future<void> handlePlayerDisconnection(String roomId, String userId) async {
    try {
      final roomRef = FirebaseFirestore.instance
          .collection('games')
          .doc(roomId);
      final roomSnapshot = await roomRef.get();

      if (!roomSnapshot.exists) {
        return;
      }

      final roomData = roomSnapshot.data() as Map<String, dynamic>;
      final playerDataList = List<Map<String, dynamic>>.from(
        roomData['playerData'] ?? [],
      );

      // Remove the disconnected player
      playerDataList.removeWhere((player) => player['userId'] == userId);

      if (playerDataList.isEmpty) {
        // No players left, delete the room
        debugPrint("No players left in room, deleting: $roomId");
        await roomRef.delete();
      } else {
        // Update room with remaining players
        await roomRef.update({
          'playerData': playerDataList,
          'status': 0, // Back to waiting
          'lastActivity': FieldValue.serverTimestamp(),
          'disconnectedPlayers': FieldValue.arrayUnion([userId]),
        });
        debugPrint("Updated room after player disconnection: $roomId");
      }
    } catch (e) {
      debugPrint("Error handling player disconnection: $e");
    }
  }

  // /// Check if a player is still active in the room
  // Future<bool> _isPlayerActive(String roomId, String userId) async {
  //   try {
  //     final roomDoc = await FirebaseFirestore.instance
  //         .collection('games')
  //         .doc(roomId)
  //         .get();
  //
  //     if (!roomDoc.exists) {
  //       return false;
  //     }
  //
  //     final roomData = roomDoc.data() as Map<String, dynamic>;
  //     final playerDataList = List<Map<String, dynamic>>.from(
  //       roomData['playerData'] ?? [],
  //     );
  //     final disconnectedPlayers = List<String>.from(
  //       roomData['disconnectedPlayers'] ?? [],
  //     );
  //
  //     // Check if player is in the room and not disconnected
  //     final playerExists = playerDataList.any(
  //       (player) => player['userId'] == userId,
  //     );
  //     final isDisconnected = disconnectedPlayers.contains(userId);
  //
  //     return playerExists && !isDisconnected;
  //   } catch (e) {
  //     debugPrint("Error checking player activity: $e");
  //     return false;
  //   }
  // }

  /// Check if a room is still valid for joining
  Future<bool> _isRoomValidForJoining(String roomId) async {
    try {
      final roomDoc = await FirebaseFirestore.instance
          .collection('games')
          .doc(roomId)
          .get();

      if (!roomDoc.exists) {
        return false;
      }

      final roomData = roomDoc.data() as Map<String, dynamic>;
      final status = roomData['status'] ?? 0;
      final playerData = List<Map<String, dynamic>>.from(
        roomData['playerData'] ?? [],
      );
      final lastActivity = roomData['lastActivity'] as Timestamp?;

      // Check if room is full
      if (playerData.length >= 2) {
        return false;
      }

      // Check if room is inactive (no activity for 3 minutes)
      if (lastActivity != null) {
        final now = DateTime.now();
        final timeSinceLastActivity = now.difference(lastActivity.toDate());
        if (timeSinceLastActivity > Duration(minutes: 3)) {
          debugPrint("Room is inactive: $roomId");
          return false;
        }
      }

      // Check if room status is valid
      if (status != 0) {
        return false;
      }

      return true;
    } catch (e) {
      debugPrint("Error checking room validity: $e");
      return false;
    }
  }

  /// Find or Create a game room with abandoned room cleanup
  Future<String?> findOrCreateGameRoom(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Clean up abandoned rooms first
      await _cleanupAbandonedRooms();

      final userData = await _getUserProfileData(context);
      if (userData == null) {
        debugPrint("Failed to get user profile data");
        return null;
      }

      final userName = userData['userName']!;
      final userId = userData['userId']!;

      // Check for available rooms with validation
      QuerySnapshot availableRooms = await FirebaseFirestore.instance
          .collection('games')
          .where('status', isEqualTo: 0)
          .limit(5) // Check multiple rooms
          .get();

      // Filter valid rooms
      List<QueryDocumentSnapshot> validRooms = [];
      for (var roomDoc in availableRooms.docs) {
        if (await _isRoomValidForJoining(roomDoc.id)) {
          validRooms.add(roomDoc);
        }
      }

      if (validRooms.isNotEmpty) {
        // Join the first valid room
        return await _joinExistingRoom(validRooms.first, userId, userName);
      } else {
        // Create new room
        return await _createNewRoom(context, userId, userName);
      }
    } catch (e) {
      debugPrint("Error finding or creating game room: $e");
      return null;
    } finally {
      if (_gameRoomId != null) {
        listenToGameRoom(_gameRoomId!, context);
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Join an existing room
  Future<String?> _joinExistingRoom(
    QueryDocumentSnapshot roomDoc,
    String userId,
    String userName,
  ) async {
    try {
      String roomId = roomDoc.id;
      var roomData = roomDoc.data() as Map<String, dynamic>;
      List<dynamic> playerDataList = roomData["playerData"] ?? [];

      // Validate room is still valid before joining
      if (!await _isRoomValidForJoining(roomId)) {
        debugPrint("Room is no longer valid for joining: $roomId");
        return null;
      }

      // Check if user is already in this room
      final existingPlayer = playerDataList.firstWhere(
        (player) => player['userId'] == userId,
        orElse: () => {},
      );

      if (existingPlayer.isNotEmpty) {
        debugPrint("User is already in this room - setting existing data");
        _gameRoomId = roomId;
        _isWhite = existingPlayer['isWhite'] ?? false;
        debugPrint("User is white: $_isWhite");
        // Update activity when rejoining
        await _updateRoomActivity(roomId);
        return roomId;
      }

      // Check if room is full
      if (playerDataList.length >= 2) {
        debugPrint("Room is already full");
        return null;
      }

      // Add player to room
      final playerData = {
        'userId': userId,
        'isWhite': false, // Second player is black
        'name': userName,
      };

      playerDataList.add(playerData);

      // Update room with new player and activity
      await FirebaseFirestore.instance.collection('games').doc(roomId).update({
        'playerData': playerDataList,
        'status': 1, // Game ready
        'showRoomCode': roomId,
        'turnPlayerId':
            playerDataList.first['userId'], // Set first player as turn
        'lastActivity': FieldValue.serverTimestamp(),
        'secondPlayerJoinTime': FieldValue.serverTimestamp(),
      });

      _isWhite = false;
      _gameRoomId = roomId;
      debugPrint("Joined existing game room: $roomId");
      debugPrint("is pawn color: $_isWhite");
      notifyListeners();
      return roomId;
    } catch (e) {
      debugPrint("Error joining existing room: $e");
      return null;
    }
  }

  /// Create a new room
  Future<String?> _createNewRoom(
    BuildContext context,
    String userId,
    String userName,
  ) async {
    try {
      final channelCode = generateChannelCode();

      final playerData = {
        'userId': userId,
        'isWhite': true, // First player is white
        'name': userName,
      };

      DocumentReference newGameRoomRef = await FirebaseFirestore.instance
          .collection('games')
          .add({
            'live_chat': {'channel_name': 'chess_$channelCode', 'token': ''},
            'gameName': gameName,
            'gameType': selectedGameType,
            'createdAt': FieldValue.serverTimestamp(),
            'status': 0, // Waiting for players
            'playerData': [playerData],
            'isWhiteTurn': true,
            'turnPlayerId': userId,
            'winnerId': "",
            'loserId': "",
            'showRoomCode': _gameRoomId,
            'moves': {
              "row": "null",
              "col": "null",
              "playerId": userId,
              "timestamp": FieldValue.serverTimestamp(),
            },
            'lastActivity': FieldValue.serverTimestamp(),
            'firstPlayerJoinTime': FieldValue.serverTimestamp(),
          });

      _isWhite = true;
      _gameRoomId = newGameRoomRef.id;
      _status = 0;
      debugPrint("Created new game room: $_gameRoomId");
      notifyListeners();
      return newGameRoomRef.id;
    } catch (e) {
      debugPrint("Error creating new room: $e");
      return null;
    }
  }

  /// Create a game room (for friend mode)
  Future<String?> createGameRoom(BuildContext context) async {
    try {
      debugPrint("Creating game room...");

      final userData = await _getUserProfileData(context);
      if (userData == null) {
        debugPrint("Failed to get user profile data");
        _gameSnack(context, "Failed to load user profile");
        return null;
      }

      final userName = userData['userName']!;
      final userId = userData['userId']!;

      debugPrint("User data - Name: $userName, ID: $userId");

      final channelCode = generateChannelCode();

      debugPrint("Creating Firebase document...");
      DocumentReference newGameRoomRef = await FirebaseFirestore.instance
          .collection('games')
          .add({
            'live_chat': {'channel_name': 'chess_$channelCode', 'token': ''},
            'gameName': gameName,
            'gameType': selectedGameType,
            'createdAt': FieldValue.serverTimestamp(),
            'status': 0, // Waiting for players
            'playerData': [], // Empty initially - players will join separately
            'isWhiteTurn': true,
            'turnPlayerId': "", // Will be set when first player joins
            'winnerId': "",
            'loserId': "",
            'showRoomCode': _gameRoomId,
            'moves': {
              "row": "null",
              "col": "null",
              "playerId": "",
              "timestamp": FieldValue.serverTimestamp(),
            },
          });

      // Set the game room ID for the current game
      _gameRoomId = newGameRoomRef.id;
      _showCopyIcon = true;
      _isReadOnly = true;
      codeController.text = newGameRoomRef.id;
      notifyListeners();

      debugPrint("Game room created successfully: $_gameRoomId");
      debugPrint("Room status: Waiting for players to join");
      return newGameRoomRef.id;
    } catch (e) {
      debugPrint("Error creating game room: $e");
      _gameSnack(context, "Failed to create game room: $e");
      return null;
    }
  }

  /// Join a game room with validation
  Future<bool?> joinGameRoom(String roomId, BuildContext context) async {
    try {
      debugPrint("Attempting to join room: $roomId");

      // Validate room is still valid before attempting to join
      if (!await _isRoomValidForJoining(roomId)) {
        debugPrint("Room is no longer valid for joining: $roomId");
        _gameSnack(
          context,
          "This room is no longer available. Please try creating a new game.",
        );
        return false;
      }

      final roomRef = FirebaseFirestore.instance
          .collection('games')
          .doc(roomId);
      final roomSnapshot = await roomRef.get();

      if (!roomSnapshot.exists) {
        debugPrint("Room not found: $roomId");
        throw Exception("Room not found.");
      }

      final userData = await _getUserProfileData(context);
      if (userData == null) {
        debugPrint("Failed to get user profile data for join");
        return false;
      }

      final userName = userData['userName']!;
      final userId = userData['userId']!;

      debugPrint("User data for join - Name: $userName, ID: $userId");

      final roomData = roomSnapshot.data() as Map<String, dynamic>;
      final playerDataList = List<Map<String, dynamic>>.from(
        roomData['playerData'] ?? [],
      );

      debugPrint("Current players in room: ${playerDataList.length}");

      // Check if room is full
      if (playerDataList.length >= 2) {
        debugPrint("Room is already full");
        throw Exception("Room is already full.");
      }

      // Check if user is already in the room (prevent multiple devices)
      final existingPlayer = playerDataList.firstWhere(
        (player) => player['userId'] == userId,
        orElse: () => {},
      );

      if (existingPlayer.isNotEmpty) {
        debugPrint("User is already in this room - setting existing data");
        _gameRoomId = roomId;
        _isWhite = existingPlayer['isWhite'] ?? false;
        debugPrint("User is white: $_isWhite");
        // Update activity when rejoining
        await _updateRoomActivity(roomId);
        return true;
      }

      // Determine if this player should be white or black
      final isWhite =
          playerDataList.isEmpty; // First player is white, second is black
      final playerData = {
        'userId': userId,
        'isWhite': isWhite,
        'name': userName,
      };

      debugPrint("Adding player to room - isWhite: $isWhite");

      _isWhite = isWhite;
      _gameRoomId = roomId;

      playerDataList.add(playerData);

      // Update the room with the new player and activity
      await roomRef.update({
        'showRoomCode': roomId,
        'playerData': playerDataList,
        'status': playerDataList.length == 2
            ? 1
            : 0, // 1 = game ready, 0 = waiting
        'updatedAt': FieldValue.serverTimestamp(),
        'turnPlayerId':
            playerDataList.first['userId'], // Set first player as turn
        'lastActivity': FieldValue.serverTimestamp(),
        'secondPlayerJoinTime': FieldValue.serverTimestamp(),
      });

      debugPrint(
        "Successfully joined game room: $roomId as ${isWhite ? 'white' : 'black'}",
      );
      debugPrint(
        "Room status updated to: ${playerDataList.length == 2 ? 'ready' : 'waiting'}",
      );
      return true;
    } catch (e) {
      debugPrint("Error joining game room: $e");
      return false;
    }
  }

  bool isMyTurn = false;
  Future<void> updatePlayerTurnFrom() async {
    try {
      print("update player turn");
      isWhiteTurn = !isWhiteTurn;
      print("is White:${(isWhiteTurn)}");
      print("turn updated");
      notifyListeners();
      final nextTurnPlayerId = _liveGameData!['playerData'].firstWhere(
        (e) => e["isWhite"] == isWhiteTurn,
      )['userId'];
      await FirebaseFirestore.instance
          .collection('games')
          .doc(_gameRoomId!)
          .update({
            'isWhiteTurn': isWhiteTurn,
            'turnPlayerId': nextTurnPlayerId,
          });
    } catch (e) {
      debugPrint("Error in updatePlayerTurnFrom: $e");
    }
  }

  bool isWhiteTurn = true;
  bool isNavigated = false;

  void listenToGameRoom(String roomId, BuildContext context) {
    // Validate room ID
    if (roomId.isEmpty) {
      debugPrint("Room ID is empty");
      _gameSnack(context, "Invalid room ID");
      return;
    }

    // Set the game room ID for the current game
    _gameRoomId = roomId;

    Future.microtask(() async {
      final u = await AuthLocalDataSource().getCurrentUser();
      if (!context.mounted) return;
      context.push(
        RoutePath.waitingScreen,
        extra: <String, dynamic>{
          'roomId': roomId,
          'myUserId': u?.id.toString() ?? '',
          'myName': u?.username ?? u?.name ?? 'Player',
          'myImage': u?.avatarUrl,
          'players': const <Map<String, dynamic>>[],
          'isMyTurn': false,
          'isChessLobbyCreator': false,
        },
      );
    });

    // Update room activity when starting to listen
    _updateRoomActivity(roomId);

    FirebaseFirestore.instance.collection('games').doc(roomId).snapshots().listen((
      snapshot,
    ) async {
      try {
        debugPrint("Snapshot received: ${snapshot.data()}");
        if (snapshot.exists) {
          var data = snapshot.data() as Map<String, dynamic>;
          _liveGameData = data;
          isWhiteTurn = data['isWhiteTurn'] ?? true;
          final userId = await _legacyGameUserId();
          notifyListeners();

          var fromRow = data['moves']?['fromRow'];
          var fromCol = data['moves']?['fromCol'];
          var toRow = data['moves']?['toRow'];
          var toCol = data['moves']?['toCol'];

          // Update turn status
          if (liveGameData?["turnPlayerId"].toString() == userId.toString()) {
            isMyTurn = true;
          } else {
            isMyTurn = false;
          }

          // Handle moves from other players
          if (fromRow != null &&
              fromCol != null &&
              toRow != null &&
              toCol != null) {
            // Check if this move was made by the current player
            String movePlayerId = data['moves']?['playerId'] ?? '';
            if (movePlayerId != userId) {
              debugPrint(
                "Move detected from ($fromRow, $fromCol) to ($toRow, $toCol) by player $movePlayerId",
              );
              try {
                executeMoveFromFirebase(
                  int.parse(fromRow.toString()),
                  int.parse(fromCol.toString()),
                  int.parse(toRow.toString()),
                  int.parse(toCol.toString()),
                  context: context,
                );
              } catch (e) {
                debugPrint("Error executing move from Firebase: $e");
              }
            } else {
              debugPrint("Ignoring own move to prevent double update");
            }
          }

          // Update board state from Firebase if available
          if (data['board'] != null) {
            // Only update board from Firebase if it's not our own move
            String movePlayerId = data['moves']?['playerId'] ?? '';
            if (movePlayerId != userId) {
              try {
                updateBoardFromFirebase(
                  data['board'],
                  whiteCapturedData: data['whitePiecesTaken'],
                  blackCapturedData: data['blackPiecesTaken'],
                );
              } catch (e) {
                debugPrint("Error updating board from Firebase: $e");
              }
            }
          }

          // Handle game start when both players are ready
          if (data['playerData'] != null &&
              data['playerData'].length == 2 &&
              data["status"] == 1 &&
              isNavigated == false) {
            try {
              // Initialize board from Firebase if available
              if (data['board'] != null) {
                updateBoardFromFirebase(
                  data['board'],
                  whiteCapturedData: data['whitePiecesTaken'],
                  blackCapturedData: data['blackPiecesTaken'],
                );
              } else {
                // Initialize fresh board if no board data exists
                initializeBoard(context);
                // Send initial board state to Firebase
                if (userId != null) {
                  await sendBoardToFirebase(board, userId);
                }
              }

              // Get player names for display
              final players = List<Map<String, dynamic>>.from(
                data['playerData'],
              );
              final currentPlayer = players.firstWhere(
                (p) => p['userId'].toString() == userId.toString(),
                orElse: () => {},
              );
              final opponentPlayer = players.firstWhere(
                (p) => p['userId'].toString() != userId.toString(),
                orElse: () => {},
              );

              String player1Name = currentPlayer['name'] ?? 'You';
              String player2Name = opponentPlayer['name'] ?? 'Opponent';

              if (context.mounted) {
                context.pushReplacement(
                  RoutePath.chessLegacyDashBoard,
                  extra: <String, dynamic>{
                    'gameController': this,
                    'player1': player1Name,
                    'player2': player2Name,
                  },
                );
              }
              isNavigated = true;
              clearWaitTimer();
              notifyListeners();
            } catch (e) {
              debugPrint("Error during game initialization: $e");
            }
          }

          _status = data['status'] ?? 0;
          notifyListeners();

          // Check for winner/loser data and notify screen via callback
          if (data['winnerId'] != null &&
              data['winnerId'].toString().isNotEmpty &&
              data['loserId'] != null &&
              data['loserId'].toString().isNotEmpty) {
            debugPrint("Winner/Loser data detected in Firebase listener");
            debugPrint("Winner ID: ${data['winnerId']}");
            debugPrint("Loser ID: ${data['loserId']}");

            final winnerId = data['winnerId'].toString();
            final loserId = data['loserId'].toString();

            // Get winner's name from player data
            final players = List<Map<String, dynamic>>.from(data['playerData']);
            final winner = players.firstWhere(
              (p) => p['userId'].toString() == winnerId,
              orElse: () => {},
            );
            final winnerName =
                winner['name'] ?? winner['userName'] ?? 'Opponent';

            // Notify screen via callback
            if (onWinnerDetected != null) {
              onWinnerDetected!(winnerId, loserId, winnerName);
            }
          }
        }
      } catch (e) {
        debugPrint("Error in listenToGameRoom: $e");
      }
    });
  }

  Future<void> validateFirestoreState() async {
    var docSnapshot = await FirebaseFirestore.instance
        .collection('games')
        .doc(_gameRoomId)
        .get();

    if (docSnapshot.exists) {
      var data = docSnapshot.data() as Map<String, dynamic>;
      debugPrint("Current game state: $data");
    } else {
      debugPrint("Error: Game room does not exist.");
    }
  }

  Future<void> sendBoardToFirebase(
    List<List<ChessPiece?>> board,
    String userId,
  ) async {
    List<Map<String, dynamic>> boardData = [];

    // Loop through the chessboard to prepare data for firebase
    for (int row = 0; row < board.length; row++) {
      for (int col = 0; col < board[row].length; col++) {
        ChessPiece? piece = board[row][col];
        if (piece != null) {
          boardData.add({
            'row': row,
            'col': col,
            'type': piece.type.toString().split('.').last,
            'isWhite': piece.isWhite,
            'imagePath': piece.imagePath,
          });
        }
      }
    }

    // Prepare captured pieces data
    List<Map<String, dynamic>> whiteCapturedData = [];
    List<Map<String, dynamic>> blackCapturedData = [];

    for (var piece in whitePiecesTaken) {
      whiteCapturedData.add({
        'type': piece.type.toString().split('.').last,
        'isWhite': piece.isWhite,
        'imagePath': piece.imagePath,
      });
    }

    for (var piece in blackPiecesTaken) {
      blackCapturedData.add({
        'type': piece.type.toString().split('.').last,
        'isWhite': piece.isWhite,
        'imagePath': piece.imagePath,
      });
    }

    try {
      await FirebaseFirestore.instance
          .collection('games')
          .doc(_gameRoomId)
          .update({
            'board': boardData,
            'whitePiecesTaken': whiteCapturedData,
            'blackPiecesTaken': blackCapturedData,
            'playerId': userId,
            'timestamp': FieldValue.serverTimestamp(),
          });
      debugPrint('Board sent successfully to Firebase!');
    } catch (e) {
      debugPrint('Error sending board to Firebase: $e');
    }
  }

  Future<void> sendToFirebase(int row, int col, String userId) async {
    try {
      await FirebaseFirestore.instance
          .collection('games')
          .doc(_gameRoomId)
          .update({
            'moves': {
              "fromRow": selectedRow,
              "fromCol": selectedCol,
              "toRow": row,
              "toCol": col,
              "playerId": userId,
              "timestamp": FieldValue.serverTimestamp(),
            },
          });
    } catch (e) {
      debugPrint("Error sending move to Firebase: $e");
    }
  }

  Future<void> winnerUpdate(
    String gameRoomId,
    String currentPlayerId,
    bool isWhiteTurn,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('games')
          .doc(gameRoomId)
          .update({
            "winnerData": {"winnerId": currentPlayerId, "isWhite": isWhiteTurn},
          });
      debugPrint("Winner data updated successfully in games collection!");
    } catch (e) {
      debugPrint("Error updating winner data: $e");
    }
  }

  Future<void> addGameToHistory(
    BuildContext context,
    int gameType,
    dynamic winnerData,
    dynamic loserData,
  ) async {
    selectedGameType = gameType;
    final userId = await _legacyGameUserId();
    try {
      await FirebaseFirestore.instance.collection('game_history').add({
        'userId': userId,
        'gameType': selectedGameType,
        winnerData['id'].toString(): winnerData,
        loserData['id'].toString(): loserData,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _gameSnack(context, "Game History Created successfully!");
    } catch (e) {
      debugPrint("Error: $e");
      _gameSnack(context, "Failed to create game room: $e");
    }
  }

  Future<String> getUserName(String userId) async {
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        var userData = userDoc.data() as Map<String, dynamic>;
        return "${userData['first_name']} ${userData['last_name']}";
      } else {
        return "Player Not Found";
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching username: $e");
      }
      return "Unknown Player";
    }
  }

  // A 2-dimensional list representing the chessboard
  // with each position possible containing a chess piece
  List<List<ChessPiece?>> board = List.generate(
    8,
    (index) => List.generate(8, (index) => null),
  );

  // The currently selected piece on the chess board,
  // If no piece is selected,this is null.
  ChessPiece? selectedPiece;

  // The row index of the selected piece.
  // Default value -1 indicated no piece is currently selected;
  int selectedRow = -1;

  // The col index of the selected piece
  // Default value -1 indicated no piece is currently selected;
  int selectedCol = -1;

  // A list of valid moves for the currently selected piece
  // each move is represented as a list with 2 element : row and col

  // A list of white pieces that have been taken by the black player
  List<ChessPiece> whitePiecesTaken = [];

  // A list of black pieces that have been taken by the white player
  List<ChessPiece> blackPiecesTaken = [];
  List<List<int>> validMoves = [];

  // initial position of kings (keep track of this to make it easier later to see if king is in check)
  List<int> whiteKingPosition = [7, 4];
  List<int> blackKingPosition = [0, 4];
  bool checkStatus = false;
  List<int>? _socketCheckedKingSquare;
  final List<List<int>> _socketCheckingSquares = [];
  List<int>? _lastMoveFromSquare;
  List<int>? _lastMoveToSquare;

  List<int>? get socketCheckedKingSquare => _socketCheckedKingSquare;
  List<List<int>> get socketCheckingSquares =>
      List<List<int>>.unmodifiable(_socketCheckingSquares);

  bool highlightsSocketCheckVictim(int row, int col) {
    final k = _socketCheckedKingSquare;
    return k != null && k.length >= 2 && k[0] == row && k[1] == col;
  }

  bool highlightsSocketCheckAttacker(int row, int col) => _socketCheckingSquares
      .any((e) => e.length >= 2 && e[0] == row && e[1] == col);

  bool highlightsLastMoveFrom(int row, int col) {
    final s = _lastMoveFromSquare;
    return s != null && s.length >= 2 && s[0] == row && s[1] == col;
  }

  bool highlightsLastMoveTo(int row, int col) {
    final s = _lastMoveToSquare;
    return s != null && s.length >= 2 && s[0] == row && s[1] == col;
  }

  void _setLastMoveHighlight(List<int>? from, List<int>? to) {
    _lastMoveFromSquare = from == null ? null : [from[0], from[1]];
    _lastMoveToSquare = to == null ? null : [to[0], to[1]];
  }

  bool _inferCaptureFromCurrentBoard(List<int>? from, List<int>? to) {
    if (from == null || to == null) return false;
    if (!isInBoard(from[0], from[1]) || !isInBoard(to[0], to[1])) return false;
    final mover = board[from[0]][from[1]];
    final target = board[to[0]][to[1]];
    if (mover == null || target == null) return false;
    return mover.isWhite != target.isWhite;
  }

  void _clearSocketCheckHighlights() {
    _socketCheckedKingSquare = null;
    _socketCheckingSquares.clear();
  }

  List<int>? _kingSquareOnBoard(bool forWhiteKing) {
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p?.type == ChessPieceType.king && p!.isWhite == forWhiteKing) {
          return [r, c];
        }
      }
    }
    return null;
  }

  List<List<int>> _collectSquaresAttackingKing(bool whiteKingAttacked) {
    final kp = _kingSquareOnBoard(whiteKingAttacked);
    if (kp == null) return <List<int>>[];
    final out = <List<int>>[];
    for (int i = 0; i < 8; i++) {
      for (int j = 0; j < 8; j++) {
        final p = board[i][j];
        if (p == null || p.isWhite == whiteKingAttacked) continue;
        final mv = calculateRealValidMoves(i, j, p, false);
        if (mv.any((m) => m[0] == kp[0] && m[1] == kp[1])) {
          out.add([i, j]);
        }
      }
    }
    return out;
  }

  void _syncSocketCheckHighlightsFromBoard() {
    _clearSocketCheckHighlights();
    if (!checkStatus) return;
    final checkedKingIsWhite = isWhiteTurn;
    _socketCheckedKingSquare = _kingSquareOnBoard(checkedKingIsWhite);
    _socketCheckingSquares.addAll(
      _collectSquaresAttackingKing(checkedKingIsWhite),
    );
  }

  // Add timer controller instance
  // Timer controller for circular timer
  // final CircularTimerController timerController = CircularTimerController();

  final ValueNotifier<double> progress = ValueNotifier(
    1.0,
  ); // 1.0 = full, 0.0 = empty
  Timer? _timer;
  int _elapsed = 0;
  int _duration = 1;
  VoidCallback? onComplete;

  void startTimer(int duration, {VoidCallback? onComplete}) {
    _duration = duration;
    _elapsed = duration;
    this.onComplete = onComplete;
    progress.value = 1.0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      _elapsed--;
      progress.value = _elapsed / _duration;

      // Send timer value to Firebase
      if (_gameRoomId != null) {
        try {
          await FirebaseFirestore.instance
              .collection('games')
              .doc(_gameRoomId)
              .update({'timerSecondsLeft': _elapsed});
        } catch (e) {
          debugPrint('Failed to update timer in Firebase: $e');
        }
      } else {
        debugPrint("no data uploade to firebase");
      }

      if (_elapsed <= 0) {
        final userId = await _legacyGameUserId();
        if (liveGameData?["turnPlayerId"].toString() == userId.toString()) {
          final winnerData = liveGameData?["playerData"].firstWhere(
            (player) => player['userId'].toString() != userId,
            orElse: () => {},
          );

          final winnerId = winnerData['userId'];
          await FirebaseFirestore.instance
              .collection('games')
              .doc(_gameRoomId!)
              .update({'loserId': userId, "winnerId": winnerId});

          // update kar dege meri user id as a loose
        } else {}
        _timer?.cancel();
        progress.value = 0.0;
        onComplete?.call();
      }
    });
  }

  // Stops the timer.
  void stopTimer() {
    _timer?.cancel();
  }

  // Resets the timer to full (no ticking).
  void resetTimer() {
    stopTimer();
    _elapsed = _duration;
    progress.value = 1.0;
  }

  void listenToTimerFromFirebase() {
    if (_gameRoomId == null) return;
    FirebaseFirestore.instance
        .collection('games')
        .doc(_gameRoomId)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            final data = snapshot.data();
            if (data != null && data['timerSecondsLeft'] != null) {
              int secondsLeft = data['timerSecondsLeft'];
              // Update local timer/progress
              _elapsed = secondsLeft;
              progress.value = _elapsed / _duration;
              notifyListeners();
            }
          }
        });
  }

  int secondsLeft = 40;
  Timer? _waitingTimer;
  bool _timeoutHandled = false;

  startWaitTimer(BuildContext context) {
    _timeoutHandled = false;
    _waitingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // if (!mounted) return;

      if (secondsLeft > 0) {
        secondsLeft--;
        notifyListeners();
      }
      if (secondsLeft == 0 && !_timeoutHandled) {
        _timeoutHandled = true;
        _waitingTimer?.cancel();
        // Show message
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text('User not found'),
            content: const Text('No player joined within the time limit.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
        // After a short delay, navigate back to game screen
        Future.delayed(const Duration(seconds: 2), () {
          if (context.mounted) context.go(RoutePath.home);
        });
      }
    });
  }

  clearWaitTimer() {
    _waitingTimer!.cancel();
    _timeoutHandled = true;
    secondsLeft = 40;
    notifyListeners();
  }

  void initializeBoard(context) {
    final gameCon = Provider.of<GameThemeService>(context, listen: false);
    final Map<String, String> white = gameCon.whitePieces;
    final Map<String, String> black = gameCon.blackPieces;
    String p(Map<String, String> m, String k) => m[k]!;

    List<List<ChessPiece?>> newBoard = List.generate(
      8,
      (index) => List.generate(8, (index) => null),
    );

    // Place pawns
    for (int i = 0; i < 8; i++) {
      newBoard[1][i] = ChessPiece(
        type: ChessPieceType.pawn,
        isWhite: false,
        imagePath: p(black, 'pawn_b'),
      );
      newBoard[6][i] = ChessPiece(
        type: ChessPieceType.pawn,
        isWhite: true,
        imagePath: p(white, 'pawn_w'),
      );
    }

    // Place rooks
    newBoard[0][0] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: false,
      imagePath: p(black, 'rook_b'),
    );
    newBoard[0][7] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: false,
      imagePath: p(black, 'rook_b'),
    );
    newBoard[7][0] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: true,
      imagePath: p(white, 'rook_w'),
    );
    newBoard[7][7] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: true,
      imagePath: p(white, 'rook_w'),
    );

    // Place knights
    newBoard[0][1] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: false,
      imagePath: p(black, 'knight_b'),
    );
    newBoard[0][6] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: false,
      imagePath: p(black, 'knight_b'),
    );
    newBoard[7][1] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: true,
      imagePath: p(white, 'knight_w'),
    );
    newBoard[7][6] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: true,
      imagePath: p(white, 'knight_w'),
    );

    // Place bishops
    newBoard[0][2] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: false,
      imagePath: p(black, 'bishop_b'),
    );
    newBoard[0][5] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: false,
      imagePath: p(black, 'bishop_b'),
    );
    newBoard[7][2] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: true,
      imagePath: p(white, 'bishop_w'),
    );
    newBoard[7][5] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: true,
      imagePath: p(white, 'bishop_w'),
    );

    // Place queens
    newBoard[0][3] = ChessPiece(
      type: ChessPieceType.queen,
      isWhite: false,
      imagePath: p(black, 'queen_b'),
    );
    newBoard[7][3] = ChessPiece(
      type: ChessPieceType.queen,
      isWhite: true,
      imagePath: p(white, 'queen_w'),
    );

    // Place kings
    newBoard[0][4] = ChessPiece(
      type: ChessPieceType.king,
      isWhite: false,
      imagePath: p(black, 'king_b'),
    );
    newBoard[7][4] = ChessPiece(
      type: ChessPieceType.king,
      isWhite: true,
      imagePath: p(white, 'king_w'),
    );

    board = newBoard;
  }

  // USER SELECTED A PIECE
  void pieceSelected(int row, int col, context) {
    print("row: $row || col: $col");
    // no piece has been selected yet, this is the first selection
    if (selectedPiece == null && board[row][col] != null) {
      // changes first isWhiteTurn Tha False
      print('zz${board[row][col]!.isWhite}');
      print('zz$isWhiteTurn');
      if (board[row][col]!.isWhite == isWhiteTurn) {
        selectedPiece = board[row][col];
        print("selected: ${selectedPiece!.isWhite}");
        selectedRow = row;
        selectedCol = col;
      }
    }
    // There is a piece already selected , but user can selected another one of their pieces
    else if (selectedPiece != null &&
        board[row][col] != null &&
        board[row][col]!.isWhite == selectedPiece!.isWhite) {
      selectedPiece = board[row][col];
      selectedRow = row;
      selectedCol = col;
    }
    // if there is a piece selected and user taps on a square that is valid move,
    else if (selectedPiece != null &&
        validMoves.any((element) => element[0] == row && element[1] == col)) {
      movePiece(row, col, context);
    }
    // If clicking on empty square or enemy piece, clear selection
    else if (selectedPiece != null &&
        (board[row][col] == null || board[row][col]!.isWhite != isWhiteTurn)) {
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];
    }

    // if a piece is selected , calculate it's valid moves
    validMoves = calculateRealValidMoves(
      selectedRow,
      selectedCol,
      selectedPiece,
      true,
    );
    notifyListeners();
  }

  // CALCULATE RAW VALID MOVES
  List<List<int>> calculateRawValidMoves(int row, int col, ChessPiece? piece) {
    List<List<int>> candidateMoves = [];
    if (piece == null) {
      return [];
    }
    //different directions based on their color
    int direction = piece.isWhite ? -1 : 1;
    switch (piece.type) {
      case ChessPieceType.pawn:
        //pawns can move forward if the square is not occupied
        if (isInBoard(row + direction, col) &&
            board[row + direction][col] == null) {
          candidateMoves.add([row + direction, col]);
        }

        //pawns can move 2 squares forward if they are their initial position
        if ((row == 1 && !piece.isWhite) || (row == 6 && piece.isWhite)) {
          if (isInBoard(row + 2 * direction, col) &&
              board[row + 2 * direction][col] == null &&
              board[row + direction][col] == null) {
            candidateMoves.add([row + 2 * direction, col]);
          }
        }
        // pawns can kill diagonally
        if (isInBoard(row + direction, col - 1) &&
            board[row + direction][col - 1] != null &&
            board[row + direction][col - 1]!.isWhite != piece.isWhite) {
          candidateMoves.add([row + direction, col - 1]);
        }
        if (isInBoard(row + direction, col + 1) &&
            board[row + direction][col + 1] != null &&
            board[row + direction][col + 1]!.isWhite != piece.isWhite) {
          candidateMoves.add([row + direction, col + 1]);
        }
        break;
      case ChessPieceType.rook:
        // horizontal and vertical direction
        var directions = [
          [-1, 0], //up
          [1, 0], //down
          [0, -1], //left
          [0, 1], //right
        ];
        for (var direction in directions) {
          var i = 1;
          while (true) {
            var newRow = row + i * direction[0];
            var newCol = col + i * direction[1];
            if (!isInBoard(newRow, newCol)) {
              break;
            }
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]); //kill
              }
              break; // blocked
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;
      case ChessPieceType.knight:
        // all eight possible L shapes the knight can move
        var knightMoves = [
          [-2, -1], // up 2 left 1
          [-2, 1], // up 2 right 1
          [-1, -2], //up 1 left 2
          [-1, 2], // up 1 right 2
          [1, -2], // down 1 left 2
          [1, 2], // down 1 right 2
          [2, -1], //down 2 left 1
          [2, 1], // down 2 right 1
        ];

        for (var move in knightMoves) {
          var newRow = row + move[0];
          var newCol = col + move[1];
          if (!isInBoard(newRow, newCol)) {
            continue;
          }
          if (board[newRow][newCol] != null) {
            if (board[newRow][newCol]!.isWhite != piece.isWhite) {
              candidateMoves.add([newRow, newCol]); // capture
            }
            continue; // blocked
          }
          candidateMoves.add([newRow, newCol]);
        }
        break;
      case ChessPieceType.bishop:
        // diagonal direction
        var directions = [
          [-1, -1], // up left
          [-1, 1], // up right
          [1, -1], // down left
          [1, 1], // down right
        ];
        for (var direction in directions) {
          var i = 1;
          while (true) {
            var newRow = row + i * direction[0];
            var newCol = col + i * direction[1];
            if (!isInBoard(newRow, newCol)) {
              break;
            }
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break; //block
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;
      case ChessPieceType.queen:
        // all eight directions : left,right,up,down,and 4 diagonals

        var directions = [
          [-1, 0], //up
          [1, 0], // down
          [0, -1], //left
          [0, 1], //right
          [-1, -1], //up left
          [-1, 1], //up right
          [1, -1], // down left
          [1, 1], // down right
        ];
        for (var direction in directions) {
          var i = 1;
          while (true) {
            var newRow = row + i * direction[0];
            var newCol = col + i * direction[1];
            if (!isInBoard(newRow, newCol)) {
              break;
            }
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]); //capture
              }
              break; //blocked
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;
      case ChessPieceType.king:
        // all eight directions
        var directions = [
          [-1, 0], //up
          [1, 0], // down
          [0, -1], //left
          [0, 1], //right
          [-1, -1], //up left
          [-1, 1], //up right
          [1, -1], // down left
          [1, 1], // down right
        ];
        for (var direction in directions) {
          var newRow = row + direction[0];
          var newCol = col + direction[1];
          if (!isInBoard(newRow, newCol)) {
            continue;
          }
          if (board[newRow][newCol] != null) {
            if (board[newRow][newCol]!.isWhite != piece.isWhite) {
              candidateMoves.add([newRow, newCol]); //capture
            }
            continue; // blocked
          }
          candidateMoves.add([newRow, newCol]);
        }
        notifyListeners();
        break;
    }
    return candidateMoves;
  }

  // CALCULATE REAL VALID MOVES
  List<List<int>> calculateRealValidMoves(
    int row,
    int col,
    ChessPiece? piece,
    bool checkSimulation,
  ) {
    List<List<int>> realValidMoves = [];
    List<List<int>> candidateMoves = calculateRawValidMoves(row, col, piece);

    // after generating all candidates moves, filter out any that would result in a check
    if (checkSimulation) {
      for (var move in candidateMoves) {
        int endRow = move[0];
        int endCol = move[1];
        //this will simulate the future move to see if it's safe
        if (simulatedMoveIsSafe(piece!, row, col, endRow, endCol)) {
          realValidMoves.add(move);
        }
      }
    } else {
      realValidMoves = candidateMoves;
    }
    notifyListeners();
    return realValidMoves;
  }

  // MOVE PIECE

  Future<void> movePiece(int newRow, int newCol, context) async {
    try {
      final fr = selectedRow;
      final fc = selectedCol;
      final wasCapture = board[newRow][newCol] != null;
      // if the new spot has an enemy piece

      // Computer makes move after player
      if (selectedGameType == 2 && !isWhiteTurn) {
        await computerOpponent?.makeMove();
      }

      if (board[newRow][newCol] != null) {
        // add the capture piece to the appropriate list
        var capturedPiece = board[newRow][newCol];
        if (capturedPiece!.isWhite) {
          whitePiecesTaken.add(capturedPiece);
        } else {
          blackPiecesTaken.add(capturedPiece);
        }
      }
      //check if the piece being moved in a king
      if (selectedPiece!.type == ChessPieceType.king) {
        // update the appropriate king pos
        if (selectedPiece!.isWhite) {
          whiteKingPosition = [newRow, newCol];
        } else {
          blackKingPosition = [newRow, newCol];
        }
      }

      // move the piece and clear the old spot
      board[newRow][newCol] = selectedPiece;
      board[selectedRow][selectedCol] = null;

      // see if any kings are under attack
      final emitIsCheck = isKingInCheck(!isWhiteTurn);
      checkStatus = emitIsCheck;
      _syncSocketCheckHighlightsFromBoard();
      final emitIsCheckmate = emitIsCheck && isCheckMate(!isWhiteTurn);
      _setLastMoveHighlight([fr, fc], [newRow, newCol]);

      // clear selection
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];

      // check if it's Checkmate
      if (emitIsCheckmate) {
        if (_socketOnlineMode && _gameRoomId != null && fr >= 0 && fc >= 0) {
          // [isWhiteTurn] is still the attacker's color — mate ends the game; do not advance turn.
          _setSocketWinnerLoserForMoverColor(isWhiteTurn);
          notifyListeners();
          final wid = _liveGameData!['winnerId']?.toString();
          final lid = _liveGameData!['loserId']?.toString();
          debugPrint(
            'Chess socket emit (checkmate) from=${chessSquareToAlgebraic(fr, fc)} to=${chessSquareToAlgebraic(newRow, newCol)} isCapture=$wasCapture isCheck=$emitIsCheck isCheckmate=$emitIsCheckmate isDraw=false',
          );
          _socketApi.emitChessMakeMoveAlgebraic(
            roomId: _gameRoomId!,
            userId: _socketMyUserId,
            from: chessSquareToAlgebraic(fr, fc),
            to: chessSquareToAlgebraic(newRow, newCol),
            board: _boardGridSnapshotForSocket(),
            isCheck: emitIsCheck,
            isCheckmate: emitIsCheckmate,
            isDraw: false,
            isCapture: wasCapture,
            winnerId: wid,
            loserId: lid,
          );
          _notifySocketTerminalOutcomeIfNeeded();
          return;
        }
        final authUserId = await _legacyGameUserId();
        final userId = _socketOnlineMode ? _socketMyUserId : authUserId;
        String winnerName = isWhiteTurn ? "White" : "Black";
        final winnerId = _liveGameData!['playerData'].firstWhere(
          (e) => e['isWhite'] == isWhiteTurn,
        )['userId'];
        final looserId = _liveGameData!['playerData'].firstWhere(
          (e) => e['isWhite'] != isWhiteTurn,
        )['userId'];
        var loserDisplayName = 'Player';
        if (_socketOnlineMode) {
          try {
            final pd = (_liveGameData!['playerData'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final winnerEntry = pd.firstWhere(
              (e) => e['isWhite'] == isWhiteTurn,
            );
            winnerName =
                winnerEntry['name']?.toString() ??
                winnerEntry['userName']?.toString() ??
                winnerName;
            final loserEntry = pd.firstWhere(
              (e) => e['isWhite'] != isWhiteTurn,
            );
            loserDisplayName =
                loserEntry['name']?.toString() ??
                loserEntry['userName']?.toString() ??
                loserDisplayName;
          } catch (_) {}
        }
        final winnerData = {
          'id': winnerId,
          'name': _socketOnlineMode
              ? winnerName
              : await getUserName(winnerId.toString()),
          'status': 'Win',
        };
        final looserData = {
          'id': looserId,
          'name': _socketOnlineMode
              ? loserDisplayName
              : await getUserName(looserId.toString()),
          'status': 'Loss',
        };
        if (!_socketOnlineMode) {
          if (winnerId == userId) {
            winnerUpdate(gameRoomId!, winnerId, isWhiteTurn);
            addGameToHistory(
              context,
              selectedGameType!,
              winnerData,
              looserData,
            );
          }

          await FirebaseFirestore.instance
              .collection('games')
              .doc(gameRoomId!)
              .update({'winnerId': winnerId, 'loserId': looserId});
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.transparent,
            title: const Text(
              textAlign: TextAlign.center,
              "CHECK MATE!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColor.tealColor, AppColor.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image(
                    image: AssetImage(Assets.assets.icons.crown.path),
                    height: 100,
                  ),
                  const SizedBox(height: 8),
                  const Image(
                    image: AssetImage("assets/winner.gif"),
                    height: 60,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "$winnerName Wins!",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  if (selectedGameType == 1) {
                    context.go(RoutePath.home);
                  } else {
                    resetGame();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColor.tealColor, AppColor.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    "Play Again",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        notifyListeners();
        return;
      }

      if (_socketOnlineMode && _gameRoomId != null && fr >= 0 && fc >= 0) {
        _advanceTurnLocalSocket();
        notifyListeners();
        debugPrint(
          'Chess socket emit move from=${chessSquareToAlgebraic(fr, fc)} to=${chessSquareToAlgebraic(newRow, newCol)} isCapture=$wasCapture isCheck=$emitIsCheck isCheckmate=$emitIsCheckmate isDraw=false',
        );
        _socketApi.emitChessMakeMoveAlgebraic(
          roomId: _gameRoomId!,
          userId: _socketMyUserId,
          from: chessSquareToAlgebraic(fr, fc),
          to: chessSquareToAlgebraic(newRow, newCol),
          board: _boardGridSnapshotForSocket(),
          isCheck: emitIsCheck,
          isCheckmate: emitIsCheckmate,
          isDraw: false,
          isCapture: wasCapture,
        );
        return;
      }

      // change turns
      updatePlayerTurnFrom();

      // Send updated board state to Firebase for online games
      if (selectedGameType == 1 || selectedGameType == 3) {
        final userId = await _legacyGameUserId();
        if (userId != null) {
          await sendBoardToFirebase(board, userId);
        }
      }
    } catch (e) {
      debugPrint("Error in movePiece: $e");
    }
  }

  //IS KING IN CHECK?
  bool isKingInCheck(bool isWhiteKing) {
    // Get the position of the king
    List<int> kingPosition = isWhiteKing
        ? whiteKingPosition
        : blackKingPosition;
    // check if any enemy piece can attack the king
    for (int i = 0; i < 8; i++) {
      for (int j = 0; j < 8; j++) {
        // Skip empty squares and piece of the same color as the king
        if (board[i][j] == null || board[i][j]!.isWhite == isWhiteKing) {
          continue;
        }
        List<List<int>> pieceValidMoves = calculateRealValidMoves(
          i,
          j,
          board[i][j],
          false,
        );

        // check if the king's position is in this piece's valid moves
        if (pieceValidMoves.any(
          (move) => move[0] == kingPosition[0] && move[1] == kingPosition[1],
        )) {
          return true;
        }
      }
    }
    notifyListeners();
    return false;
  }

  // SIMULATE A FUTURE MOVE TO SEE IF IT'S SAFE (DOESN'T PUT YOUR OWN KING UNDER ATTACK!)
  bool simulatedMoveIsSafe(
    ChessPiece piece,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
  ) {
    // save the current board state
    ChessPiece? originalDestinationPiece = board[endRow][endCol];

    //if the piece is the king ,save it's current position and update to the new

    List<int>? originalKingPosition;
    if (piece.type == ChessPieceType.king) {
      originalKingPosition = piece.isWhite
          ? whiteKingPosition
          : blackKingPosition;

      // update the king position
      if (piece.isWhite) {
        whiteKingPosition = [endRow, endCol];
      } else {
        blackKingPosition = [endRow, endCol];
      }
    }
    //simulate the move
    board[endRow][endCol] = piece;
    board[startRow][startCol] = null;

    //check if our own king is under attack
    bool kingInCheck = isKingInCheck(piece.isWhite);

    //restore board to original state
    board[startRow][startCol] = piece;
    board[endRow][endCol] = originalDestinationPiece;

    // if the piece was the king , restore it original position
    if (piece.type == ChessPieceType.king) {
      if (piece.isWhite) {
        whiteKingPosition = originalKingPosition!;
      } else {
        blackKingPosition = originalKingPosition!;
      }
    }
    notifyListeners();
    // if king is in check = true,means it's not a safe move.safe move = false
    return !kingInCheck;
  }

  // IS IT CHECK MATE
  bool isCheckMate(bool isWhiteKing) {
    // if the king is not in check, then it's  not checkmate
    if (!isKingInCheck(isWhiteKing)) {
      return false;
    }
    //if there is at least one legal move for any of the player's piece, then it's not checkmate
    for (int i = 0; i < 8; i++) {
      for (int j = 0; j < 8; j++) {
        // skip empty squares and pieces of the other color
        if (board[i][j] == null || board[i][j]!.isWhite != isWhiteKing) {
          continue;
        }
        List<List<int>> pieceValidMoves = calculateRealValidMoves(
          i,
          j,
          board[i][j],
          true,
        );

        // if this piece has any valid moves , then it's not checkmate
        if (pieceValidMoves.isNotEmpty) {
          return false;
        }
      }
    }
    notifyListeners();
    // if none of the above conditions are met, then there are no legal moves left to make
    //it's check mate!
    return true;
  }

  // RESET TO NEW GAME
  void resetGame() {
    initializeBoard(context);
    checkStatus = false;
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();
    whiteKingPosition = [7, 4];
    blackKingPosition = [0, 4];
    validMoves = [];
    notifyListeners();
  }

  // Reset winner popup flag - call this when starting a new game
  void resetWinnerPopupFlag() {
    // This will be called from the screen to reset the popup flag
    notifyListeners();
  }

  // Clean up game resources
  @override
  void dispose() {
    if (_socketOnlineMode) {
      detachSocketChessListeners();
      if (_gameRoomId != null && _socketMyUserId.isNotEmpty) {
        _socketApi.emitChessLeaveRoom(
          roomId: _gameRoomId!,
          userId: _socketMyUserId,
        );
      }
    } else if (_gameRoomId != null) {
      AuthLocalDataSource().getCurrentUser().then((u) {
        final id = u?.id.toString();
        if (id != null) {
          handlePlayerDisconnection(_gameRoomId!, id);
        }
      });
    }

    // Clear any listeners or subscriptions
    _isLoading = false;
    _socketOnlineMode = false;
    _socketMyUserId = '';
    _gameRoomId = null;
    _liveGameData = null;
    selectedPiece = null;
    selectedRow = -1;
    selectedCol = -1;
    validMoves.clear();
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();
    _timer?.cancel();
    progress.dispose();

    notifyListeners();
    super.dispose();
  }

  /// Start periodic cleanup of abandoned rooms
  void startPeriodicCleanup() {
    Timer.periodic(Duration(minutes: 2), (timer) async {
      await _cleanupAbandonedRooms();
    });
  }

  // Debug method to print current board state
  void debugPrintBoard() {
    debugPrint("Current Board State:");
    for (int row = 0; row < 8; row++) {
      String rowStr = "";
      for (int col = 0; col < 8; col++) {
        if (board[row][col] == null) {
          rowStr += ".";
        } else {
          String piece = board[row][col]!.type
              .toString()
              .split('.')
              .last[0]
              .toUpperCase();
          rowStr += board[row][col]!.isWhite ? piece : piece.toLowerCase();
        }
        rowStr += " ";
      }
      debugPrint("Row $row: $rowStr");
    }
    debugPrint("White King Position: $whiteKingPosition");
    debugPrint("Black King Position: $blackKingPosition");
    debugPrint("Is White Turn: $isWhiteTurn");
  }

  // Debug method to print selection state
  void debugPrintSelection() {
    debugPrint("Selection State:");
    debugPrint("Selected Piece: ${selectedPiece?.type}");
    debugPrint("Selected Position: ($selectedRow, $selectedCol)");
    debugPrint("Valid Moves Count: ${validMoves.length}");
    debugPrint("Is White Turn: $isWhiteTurn");
  }

  // Method to handle connection issues
  void handleConnectionIssue(BuildContext context) {
    debugPrint("Connection issue detected");
    // You can show a dialog or notification to the user
    _gameSnack(
      context,
      "Connection issue detected. Please check your internet connection.",
    );
  }

  // Method to validate game state
  bool validateGameState() {
    try {
      if (_liveGameData == null) {
        debugPrint("Game data is null");
        return false;
      }

      if (_gameRoomId == null) {
        debugPrint("Game room ID is null");
        return false;
      }

      if (board.isEmpty) {
        debugPrint("Board is empty");
        return false;
      }

      return true;
    } catch (e) {
      debugPrint("Error validating game state: $e");
      return false;
    }
  }

  // Execute move received from Firebase (other player's move)
  void executeMoveFromFirebase(
    int fromRow,
    int fromCol,
    int toRow,
    int toCol, {
    BuildContext? context,
  }) async {
    debugPrint(
      "Executing move from Firebase: ($fromRow, $fromCol) to ($toRow, $toCol)",
    );
    // Execute the move that was made by the other player
    if (board[fromRow][fromCol] != null) {
      // Move the piece from fromRow,fromCol to toRow,toCol
      ChessPiece? piece = board[fromRow][fromCol];

      // Check if there's a piece at the destination (capture)
      ChessPiece? capturedPiece = board[toRow][toCol];

      // Move the piece
      board[toRow][toCol] = piece;
      board[fromRow][fromCol] = null;

      // Handle captured pieces
      if (capturedPiece != null) {
        if (capturedPiece.isWhite) {
          whitePiecesTaken.add(capturedPiece);
        } else {
          blackPiecesTaken.add(capturedPiece);
        }
      }

      // Update king positions if the moved piece is a king
      if (piece!.type == ChessPieceType.king) {
        if (piece.isWhite) {
          whiteKingPosition = [toRow, toCol];
        } else {
          blackKingPosition = [toRow, toCol];
        }
      }

      // Side to move after this remote move — their king may be in check.
      if (isKingInCheck(isWhiteTurn)) {
        checkStatus = true;
      } else {
        checkStatus = false;
      }
      _syncSocketCheckHighlightsFromBoard();

      // Clear any selected piece
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];

      notifyListeners();
    }
  }

  // Update board state from Firebase data
  void updateBoardFromFirebase(
    List<dynamic> boardData, {
    List<dynamic>? whiteCapturedData,
    List<dynamic>? blackCapturedData,
  }) {
    debugPrint("Updating board from Firebase with ${boardData.length} pieces");
    // Clear the current board
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        board[row][col] = null;
      }
    }

    // Clear captured pieces lists when updating from Firebase
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();

    // Update board with data from Firebase
    for (var pieceData in boardData) {
      int row = pieceData['row'];
      int col = pieceData['col'];
      String type = pieceData['type'];
      bool isWhite = pieceData['isWhite'];
      String imagePath = pieceData['imagePath'];

      ChessPieceType pieceType;
      switch (type) {
        case 'pawn':
          pieceType = ChessPieceType.pawn;
          break;
        case 'rook':
          pieceType = ChessPieceType.rook;
          break;
        case 'knight':
          pieceType = ChessPieceType.knight;
          break;
        case 'bishop':
          pieceType = ChessPieceType.bishop;
          break;
        case 'queen':
          pieceType = ChessPieceType.queen;
          break;
        case 'king':
          pieceType = ChessPieceType.king;
          break;
        default:
          pieceType = ChessPieceType.pawn;
      }

      board[row][col] = ChessPiece(
        type: pieceType,
        isWhite: isWhite,
        imagePath: imagePath,
      );

      // Update king positions
      if (pieceType == ChessPieceType.king) {
        if (isWhite) {
          whiteKingPosition = [row, col];
        } else {
          blackKingPosition = [row, col];
        }
      }
    }

    // Update captured pieces from Firebase data
    if (whiteCapturedData != null) {
      for (var pieceData in whiteCapturedData) {
        String type = pieceData['type'];
        bool isWhite = pieceData['isWhite'];
        String imagePath = pieceData['imagePath'];

        ChessPieceType pieceType;
        switch (type) {
          case 'pawn':
            pieceType = ChessPieceType.pawn;
            break;
          case 'rook':
            pieceType = ChessPieceType.rook;
            break;
          case 'knight':
            pieceType = ChessPieceType.knight;
            break;
          case 'bishop':
            pieceType = ChessPieceType.bishop;
            break;
          case 'queen':
            pieceType = ChessPieceType.queen;
            break;
          case 'king':
            pieceType = ChessPieceType.king;
            break;
          default:
            pieceType = ChessPieceType.pawn;
        }

        whitePiecesTaken.add(
          ChessPiece(type: pieceType, isWhite: isWhite, imagePath: imagePath),
        );
      }
    }

    if (blackCapturedData != null) {
      for (var pieceData in blackCapturedData) {
        String type = pieceData['type'];
        bool isWhite = pieceData['isWhite'];
        String imagePath = pieceData['imagePath'];

        ChessPieceType pieceType;
        switch (type) {
          case 'pawn':
            pieceType = ChessPieceType.pawn;
            break;
          case 'rook':
            pieceType = ChessPieceType.rook;
            break;
          case 'knight':
            pieceType = ChessPieceType.knight;
            break;
          case 'bishop':
            pieceType = ChessPieceType.bishop;
            break;
          case 'queen':
            pieceType = ChessPieceType.queen;
            break;
          case 'king':
            pieceType = ChessPieceType.king;
            break;
          default:
            pieceType = ChessPieceType.pawn;
        }

        blackPiecesTaken.add(
          ChessPiece(type: pieceType, isWhite: isWhite, imagePath: imagePath),
        );
      }
    }

    debugPrint("Board updated from Firebase successfully");
    notifyListeners();
  }

  Future<void> setBoardCase(int row, int col, BuildContext context) async {
    try {
      final userId = await _legacyGameUserId();
      debugPrint("Turn Player ID: ${liveGameData?["turnPlayerId"]}");
      debugPrint("User ID: $userId");
      debugPrint("Selected Game Type: $selectedGameType");
      debugPrint("Is White Turn: $isWhiteTurn");
      debugPrint("Selected Piece: ${selectedPiece?.type}");
      debugPrint("Valid Moves Count: ${validMoves.length}");

      // Debug selection state
      debugPrintSelection();

      if (selectedGameType == 1 || selectedGameType == 3) {
        // For game type 1 (Online game) and 3 (Play with Friend)
        debugPrint("Multiplayer game move");
        final myTurnId = _socketOnlineMode
            ? _socketMyUserId
            : (userId?.toString() ?? '');
        if (liveGameData?["turnPlayerId"].toString() == myTurnId) {
          debugPrint("Valid move initiated");
          if (myTurnId.isNotEmpty) {
            // First, try to select a piece if none is selected
            if (selectedPiece == null && board[row][col] != null) {
              // Check if this piece belongs to the current player
              if (board[row][col]!.isWhite == isWhiteTurn) {
                pieceSelected(row, col, context);
              }
            }
            // If a piece is selected and this is a valid move, make the move
            else if (selectedPiece != null &&
                validMoves.any((move) => move[0] == row && move[1] == col)) {
              if (!_socketOnlineMode && userId != null) {
                await sendToFirebase(row, col, userId);
              }
              await movePiece(row, col, context);
              debugPrint('Move and board updated successfully.');
            }
            // If clicking on the same piece, deselect it
            else if (selectedPiece != null &&
                selectedRow == row &&
                selectedCol == col) {
              selectedPiece = null;
              selectedRow = -1;
              selectedCol = -1;
              validMoves = [];
            }
            // If clicking on a different piece of the same color, select that piece instead
            else if (selectedPiece != null &&
                board[row][col] != null &&
                board[row][col]!.isWhite == isWhiteTurn) {
              pieceSelected(row, col, context);
            }
            // If clicking on an empty square or enemy piece, clear selection
            else if (selectedPiece != null &&
                (board[row][col] == null ||
                    board[row][col]!.isWhite != isWhiteTurn)) {
              selectedPiece = null;
              selectedRow = -1;
              selectedCol = -1;
              validMoves = [];
            }
          }
        } else {
          debugPrint('Not your turn!');
        }
      } else if (selectedGameType == 2) {
        // For game type 2 (Play with Computer)
        if (isWhiteTurn) {
          // Only allow player to move when it's their turn
          debugPrint("Player move against computer");
          pieceSelected(row, col, context);
          // Computer will make move after player
          if (!isWhiteTurn) {
            await Future.delayed(Duration(milliseconds: 500));
            computerOpponent?.makeMove();
          }
        } else {
          debugPrint('Not your turn! Computer is thinking...');
        }
      } else {
        // For other game types (Offline games)
        debugPrint("Offline game move");
        pieceSelected(row, col, context);
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error in setBoardCase: $e");
    }
  }
}

class ChessAI {
  final bool isWhite;
  final GameController gameController;

  ChessAI({required this.isWhite, required this.gameController});

  Future<void> makeMove() async {
    if (!gameController.isWhiteTurn && gameController.selectedGameType == 2) {
      await Future.delayed(Duration(milliseconds: 500)); // Thinking delay

      // Find all computer pieces
      List<Map<String, dynamic>> computerPieces = [];
      for (int row = 0; row < 8; row++) {
        for (int col = 0; col < 8; col++) {
          if (gameController.board[row][col] != null &&
              gameController.board[row][col]!.isWhite == isWhite) {
            computerPieces.add({
              'row': row,
              'col': col,
              'piece': gameController.board[row][col],
            });
          }
        }
      }

      // Try to find a valid move
      computerPieces.shuffle();
      for (var pieceData in computerPieces) {
        var validMoves = gameController.calculateRealValidMoves(
          pieceData['row'],
          pieceData['col'],
          pieceData['piece'],
          true,
        );

        if (validMoves.isNotEmpty) {
          var move = validMoves[Random().nextInt(validMoves.length)];
          gameController.pieceSelected(
            pieceData['row'],
            pieceData['col'],
            gameController.context!,
          );
          await gameController.movePiece(
            move[0],
            move[1],
            gameController.context!,
          );
          return;
        }
      }
    }
  }
}
