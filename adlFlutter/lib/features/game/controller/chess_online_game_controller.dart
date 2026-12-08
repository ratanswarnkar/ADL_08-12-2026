import 'package:flutter/material.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/features/game/components/piece.dart';
import 'package:grandMastii/features/game/helper/helper_methods.dart';
import 'package:grandMastii/features/game/services/theme_managing_service.dart';

/// Online chess session: local board + [makeMove] / [moveMade] socket (no Firestore).
class ChessOnlineGameController extends ChangeNotifier {
  ChessOnlineGameController({
    required this.roomId,
    required this.myUserId,
    required List<Map<String, dynamic>> players,
    required bool initialIsWhiteTurn,
    required String? initialTurnPlayerId,
  }) {
    final pd = players.map((p) {
      final m = Map<String, dynamic>.from(p);
      final iw = m['isWhite'];
      if (iw is num) m['isWhite'] = iw != 0;
      if (iw is String) {
        final s = iw.toLowerCase();
        m['isWhite'] = s == 'true' || s == '1';
      }
      return m;
    }).toList();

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
      if (e['userId']?.toString().trim() == myUserId.trim()) {
        me = e;
        break;
      }
    }
    me ??= pd.isNotEmpty ? pd.first : null;
    _isWhite = me != null && me['isWhite'] == true;
    isMyTurn = (initialTurnPlayerId ?? '').toString().trim() == myUserId.trim();
  }

  final String roomId;
  final String myUserId;

  late Map<String, dynamic> _liveGameData;
  Map<String, dynamic>? get liveGameData => _liveGameData;

  bool? get isWhite => _isWhite;
  bool? _isWhite;

  bool isMyTurn = false;
  bool isWhiteTurn = true;

  List<List<ChessPiece?>> board = List.generate(
    8,
    (_) => List<ChessPiece?>.filled(8, null),
  );

  ChessPiece? selectedPiece;
  int selectedRow = -1;
  int selectedCol = -1;
  List<List<int>> validMoves = [];
  List<ChessPiece> whitePiecesTaken = [];
  List<ChessPiece> blackPiecesTaken = [];
  List<int> whiteKingPosition = [7, 4];
  List<int> blackKingPosition = [0, 4];

  /// Half-moves since last pawn move or capture (100 ⇒ fifty-move rule).
  int _halfmoveClock = 0;

  /// For UI: same as internal clock (synced with server when `halfmoveClock` is in payloads).
  int get halfmoveClock => _halfmoveClock;

  /// Board fingerprint + side to move history (threefold repetition).
  final List<String> _positionKeyHistory = <String>[];

  /// Set when `gameOver` or `checkmate` socket resolves the match (`winnerId` populated).
  String? terminalEndReason;

  /// Optional subtitle from backend `draw` payload (`reason`, `message`, …).
  String? terminalDrawSubtitle;

  /// Server broadcasts `check` separately; resets on incoming move payloads.
  bool _socketSaysCheck = false;

  /// From `check` socket / optional move hints — victim king `[row,col]`.
  List<int>? _socketCheckedKingSquare;

  /// Squares of pieces delivering check (`[row,col]` each).
  final List<List<int>> _socketCheckingSquares = [];

  List<int>? get socketCheckedKingSquare => _socketCheckedKingSquare;

  List<List<int>> get socketCheckingSquares =>
      List<List<int>>.unmodifiable(_socketCheckingSquares);

  bool highlightsSocketCheckVictim(int row, int col) {
    final k = _socketCheckedKingSquare;
    return k != null && k.length >= 2 && row == k[0] && col == k[1];
  }

  bool highlightsSocketCheckAttacker(int row, int col) =>
      _socketCheckingSquares.any((e) => e.length >= 2 && e[0] == row && e[1] == col);

  void _clearSocketCheckHighlights() {
    _socketCheckedKingSquare = null;
    _socketCheckingSquares.clear();
  }

  void _resetSocketCheckBroadcastState() {
    _socketSaysCheck = false;
    _clearSocketCheckHighlights();
  }

  /// Clears taps, selection dots, and legal-move highlights after game over.
  void _clearBoardInteractionState() {
    selectedPiece = null;
    selectedRow = -1;
    selectedCol = -1;
    validMoves = [];
  }

  /// Parses `checkedKingSquare` / algebraic / `{row,col}` etc. from payloads.
  List<int>? _parseBoardSquare(dynamic v) {
    if (v == null) return null;
    if (v is List && v.length >= 2) {
      final a = int.tryParse(v[0].toString());
      final b = int.tryParse(v[1].toString());
      if (a != null && b != null && isInBoard(a, b)) return [a, b];
    }
    if (v is Map) {
      final r =
          int.tryParse((v['row'] ?? v['r'] ?? v['rank']).toString());
      final c =
          int.tryParse((v['col'] ?? v['c'] ?? v['file']).toString());
      if (r != null && c != null && isInBoard(r, c)) return [r, c];
    }
    if (v is String) {
      final t = v.trim().toUpperCase();
      if (t.length >= 2) return chessAlgebraicToSquare(t);
    }
    return null;
  }

  void _ingestCheckSquaresPayload(Map<String, dynamic> m) {
    _clearSocketCheckHighlights();

    dynamic kRaw = m['checkedKingSquare'] ??
        m['checked_king_square'] ??
        m['checkedKing'] ??
        m['kingInCheckSquare'] ??
        m['checked_king'] ??
        m['victimKing'] ??
        m['kingSquare'];
    _socketCheckedKingSquare = _parseBoardSquare(kRaw);

    dynamic aRaw = m['checkingSquares'] ??
        m['checking_squares'] ??
        m['attackers'] ??
        m['checkingPieces'];

    final added = <String>{};
    void addSq(List<int>? sq) {
      if (sq == null || sq.length < 2) return;
      final k = '${sq[0]}_${sq[1]}';
      if (added.add(k)) {
        _socketCheckingSquares.add([sq[0], sq[1]]);
      }
    }

    if (aRaw is List) {
      for (final el in aRaw) {
        addSq(_parseBoardSquare(el));
      }
    }

    for (final key in [
      'checkingSquare',
      'checking_square',
      'checkerSquare',
      'attackerSquare',
      'checkingPieceSquare',
    ]) {
      addSq(_parseBoardSquare(m[key]));
    }

    addSq(_parseBoardSquare(m['from']));
  }

  bool get terminalHasWinner =>
      (_liveGameData['winnerId']?.toString() ?? '').trim().isNotEmpty;

  /// Banner: backend `check` pulse OR board rules (fallback).
  bool get showCheckBanner =>
      _socketSaysCheck || isKingInCheck(isWhiteTurn);

  /// Popup when match ended (win/loss/checkmate/gameOver OR draw).
  bool get shouldShowEndPopup =>
      terminalHasWinner || terminalEndReason == 'draw';

  bool get didIWinTerminal {
    final w = (_liveGameData['winnerId'] ?? '').toString().trim();
    if (w.isEmpty) return false;
    return _sameSocketUser(w, myUserId);
  }

  bool get didILoseTerminal {
    final l = (_liveGameData['loserId'] ?? '').toString().trim();
    if (l.isNotEmpty && _sameSocketUser(l, myUserId)) return true;
    return terminalHasWinner && !didIWinTerminal && _hasTwoHumans();
  }

  bool _hasTwoHumans() {
    final pd = _liveGameData['playerData'] as List?;
    if (pd == null) return false;
    final ids = <String>{};
    for (final e in pd) {
      if (e is Map) ids.add(e['userId']?.toString().trim() ?? '');
    }
    ids.removeWhere((e) => e.isEmpty);
    return ids.length >= 2;
  }

  Map<String, dynamic>? _unwrapTerminalPayload(dynamic raw) {
    if (raw is! Map) return null;
    var m = Map<String, dynamic>.from(raw);
    for (final k in ['data', 'payload', 'body', 'state']) {
      final v = m[k];
      if (v is Map<String, dynamic>) {
        return {...m, ...v};
      }
      if (v is Map) {
        return {...m, ...Map<String, dynamic>.from(v)};
      }
    }
    return m;
  }

  bool _roomMatchesPayload(Map<String, dynamic> m) {
    final rid = m['roomId'] ?? m['room_id'] ?? m['chessRoomId'];
    if (rid == null || rid.toString().trim().isEmpty) return true;
    return rid.toString().trim() == roomId.trim();
  }

  void _inferLoserIfMissing() {
    final w = (_liveGameData['winnerId'] ?? '').toString().trim();
    if (w.isEmpty) return;
    final lExisting = (_liveGameData['loserId'] ?? '').toString().trim();
    if (lExisting.isNotEmpty) return;
    final pd = _liveGameData['playerData'] as List?;
    if (pd == null) return;
    for (final e in pd) {
      if (e is! Map) continue;
      final uid = e['userId']?.toString().trim() ?? '';
      if (uid.isEmpty || _sameSocketUser(uid, w)) continue;
      _liveGameData['loserId'] = uid;
      return;
    }
  }

  void _applyTerminalOutcome(dynamic raw, String reason) {
    final m = _unwrapTerminalPayload(raw);
    if (m == null || !_roomMatchesPayload(m)) return;

    terminalDrawSubtitle = null;

    final w = m['winnerId'] ??
        m['winner_id'] ??
        m['winner'] ??
        m['winnerUserId'] ??
        m['winner_user_id'];
    final l = m['loserId'] ??
        m['loser_id'] ??
        m['loser'] ??
        m['loserUserId'] ??
        m['loser_user_id'];

    if (w != null) _liveGameData['winnerId'] = w.toString().trim();
    if (l != null) _liveGameData['loserId'] = l.toString().trim();
    _inferLoserIfMissing();
    final winOut = (_liveGameData['winnerId'] ?? '').toString().trim();
    if (winOut.isEmpty) return;

    if (!(reason == 'gameOver' && terminalEndReason == 'checkmate')) {
      terminalEndReason = reason;
    }
    _clearBoardInteractionState();
    notifyListeners();
  }

  void _applyDraw(dynamic raw) {
    final m = _unwrapTerminalPayload(raw);
    if (m == null || !_roomMatchesPayload(m)) return;

    terminalEndReason = 'draw';
    final rs = (m['reason'] ??
            m['drawReason'] ??
            m['message'] ??
            m['cause'] ??
            '')
        .toString()
        .trim();
    terminalDrawSubtitle = rs.isEmpty ? null : rs;

    _liveGameData['winnerId'] = '';
    _liveGameData['loserId'] = '';
    _clearBoardInteractionState();
    notifyListeners();
  }

  void _onCheckFromSocket(dynamic raw) {
    final m = _unwrapTerminalPayload(raw);
    if (m == null || !_roomMatchesPayload(m)) return;
    _socketSaysCheck = true;
    _ingestCheckSquaresPayload(Map<String, dynamic>.from(m));
    notifyListeners();
  }

  /// Optional `check` / `inCheck` plus `checkedKingSquare` / `checkingSquares` on move payloads.
  void _socketCheckHintFromMovePayload(
    Map<String, dynamic> root,
    Map<String, dynamic>? innerMove,
  ) {
    dynamic v =
        root['check'] ?? root['inCheck'] ?? root['isCheck'] ?? root['kingInCheck'];
    if (v == null && innerMove != null) {
      v = innerMove['check'] ??
          innerMove['inCheck'] ??
          innerMove['isCheck'] ??
          innerMove['kingInCheck'];
    }
    if (v == null) {
      final mergedEarly = {...root, ...(innerMove ?? const {})};
      const posKeys = {
        'checkedKingSquare',
        'checked_king_square',
        'checkingSquares',
        'checking_squares',
        'attackers',
      };
      if (posKeys.any(mergedEarly.containsKey)) {
        _socketSaysCheck = true;
        _ingestCheckSquaresPayload(Map<String, dynamic>.from({
          ...root,
          ...(innerMove ?? {}),
        }));
      }
      return;
    }
    if (v is bool) {
      _socketSaysCheck = v;
    } else if (v is num) {
      _socketSaysCheck = v != 0;
    } else {
      final s = v.toString().trim().toLowerCase();
      _socketSaysCheck = s == '1' || s == 'true' || s == 'yes';
    }

    final merged = Map<String, dynamic>.from({...root, ...(innerMove ?? {})});
    if (_socketSaysCheck) {
      _ingestCheckSquaresPayload(merged);
    }
  }

  void _socketTerminalHintsFromMovePayload(
    Map<String, dynamic> root,
    Map<String, dynamic>? innerMove,
  ) {
    final merged = Map<String, dynamic>.from({...root, ...(innerMove ?? {})});

    final drawHint =
        merged['isDraw'] ??
        merged['draw'] ??
        merged['drawDeclared'] ??
        merged['is_draw'];
    if (_boolLoose(drawHint)) {
      _applyDraw(merged);
      return;
    }

    final mateHint =
        merged['isCheckmate'] ??
        merged['checkmate'] ??
        merged['isMate'] ??
        merged['is_checkmate'];
    if (_boolLoose(mateHint)) {
      final winnerHint = merged['winnerId'] ??
          merged['winner_id'] ??
          merged['winner'] ??
          merged['winnerUserId'] ??
          merged['winner_user_id'];
      if (winnerHint != null &&
          winnerHint.toString().trim().isNotEmpty) {
        _applyTerminalOutcome(merged, 'checkmate');
      } else {
        _inferTerminalFromAuthoritativeBoardIfNeeded();
        if (!terminalHasWinner) {
          terminalEndReason = 'checkmate';
          _clearBoardInteractionState();
        }
      }
    }
  }

  /// When the server sends a full board but omits mate/draw flags, derive terminal state locally.
  void _inferTerminalFromAuthoritativeBoardIfNeeded() {
    if (terminalHasWinner || terminalEndReason == 'draw') return;
    if (isStalemate(isWhiteTurn)) {
      _applyDraw({'roomId': roomId, 'reason': 'stalemate'});
      return;
    }
    if (isKingInCheck(isWhiteTurn) && isCheckMate(isWhiteTurn)) {
      final winnerIsWhite = !isWhiteTurn;
      String? winnerId;
      String? loserId;
      final pd = _liveGameData['playerData'] as List?;
      if (pd == null) return;
      for (final e in pd) {
        if (e is! Map) continue;
        final row = Map<String, dynamic>.from(e);
        final iw = _boolLoose(row['isWhite']);
        final uid = row['userId']?.toString().trim() ?? '';
        if (uid.isEmpty) continue;
        if (iw == winnerIsWhite) {
          winnerId = uid;
        } else {
          loserId = uid;
        }
      }
      // Side to move is mated — `turnPlayerId` is the loser when `isWhite` is missing/wrong.
      if (winnerId == null ||
          loserId == null ||
          winnerId.isEmpty ||
          loserId.isEmpty) {
        final turn = (_liveGameData['turnPlayerId'] ?? '').toString().trim();
        if (turn.isNotEmpty) {
          String? w;
          String? l;
          for (final e in pd) {
            if (e is! Map) continue;
            final uid = e['userId']?.toString().trim() ?? '';
            if (uid.isEmpty) continue;
            if (_sameSocketUser(uid, turn)) {
              l = uid;
            } else {
              w = uid;
            }
          }
          if (w != null &&
              l != null &&
              w.isNotEmpty &&
              l.isNotEmpty &&
              !_sameSocketUser(w, l)) {
            winnerId = w;
            loserId = l;
          }
        }
      }
      if (winnerId != null &&
          loserId != null &&
          winnerId.isNotEmpty &&
          loserId.isNotEmpty) {
        _applyTerminalOutcome(
          {'winnerId': winnerId, 'loserId': loserId},
          'checkmate',
        );
      }
    }
  }

  void _syncKingPositionsFromBoard() {
    int? wr, wc, br, bc;
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p?.type != ChessPieceType.king) continue;
        if (p!.isWhite) {
          wr = r;
          wc = c;
        } else {
          br = r;
          bc = c;
        }
      }
    }
    if (wr != null && wc != null) {
      whiteKingPosition = [wr, wc];
    }
    if (br != null && bc != null) {
      blackKingPosition = [br, bc];
    }
  }

  List<int>? _kingSquareOnBoard(bool forWhiteKing) {
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p?.type == ChessPieceType.king && p!.isWhite == forWhiteKing) {
          return [r, c];
        }
      }
    }
    return null;
  }

  final ApiClient _api = ApiClient.instance;

  /// Avoid double-applying identical payloads when server emits moveMade + moveUpdate.
  String? _lastIncomingDedupeKey;

  bool _sameSocketUser(String remoteId, String localId) {
    final ra = remoteId.trim();
    final lb = localId.trim();
    if (ra == lb) return true;
    final ia = int.tryParse(ra.replaceAll(RegExp(r'[^\d]'), ''));
    final ib = int.tryParse(lb.replaceAll(RegExp(r'[^\d]'), ''));
    return ia != null && ib != null && ia == ib;
  }

  static bool _is8x8BoardGrid(dynamic board) {
    if (board is! List || board.length != 8) return false;
    final first = board[0];
    return first is List && first.length == 8;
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

  static bool _boardCellIsVacant(dynamic cell) {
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

  /// Applies full 8×8 from backend (`moveUpdate` / `moveMade`): each cell null or `{ type, isWhite }`.
  /// Optional [syncMeta] may include `halfmoveClock` / `halfMoveClock` to stay in sync server-side.
  void applyAuthoritativeBoardGrid(
    List<dynamic> grid, [
    Map<String, dynamic>? syncMeta,
  ]) {
    if (!_is8x8BoardGrid(grid)) return;
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();

    for (var row = 0; row < 8; row++) {
      final rowList = grid[row];
      if (rowList is! List || rowList.length != 8) return;
      for (var col = 0; col < 8; col++) {
        board[row][col] = null;
        final cell = rowList[col];
        if (_boardCellIsVacant(cell)) continue;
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
    _syncKingPositionsFromBoard();
    selectedPiece = null;
    selectedRow = -1;
    selectedCol = -1;
    validMoves = [];

    int? hc;
    final m = syncMeta;
    if (m != null) {
      final h = m['halfmoveClock'] ?? m['halfMoveClock'];
      if (h is num) hc = h.round().clamp(0, 200);
    }
    _resetDrawTrackingSyncFromAuthority(halfmoveFromSocket: hc);
  }

  List<int>? _parseCoordFlexible(dynamic v) {
    if (v == null) return null;
    if (v is String) {
      final t = v.trim();
      if (t.length >= 2) return chessAlgebraicToSquare(t);
    }
    if (v is List && v.length >= 2) {
      final a = int.tryParse(v[0].toString());
      final b = int.tryParse(v[1].toString());
      if (a != null && b != null && isInBoard(a, b)) return [a, b];
    }
    return null;
  }

  void attachSocketListeners() {
    void handler(dynamic data) => _handleIncomingSocketMove(data);
    _api.onChessMoveUpdate(handler);
    _api.onChessMoveMade(handler);
    _api.onChessGameOver(_onGameOver);
    _api.onChessCheckmate(_onCheckmate);
    _api.onChessDraw(_applyDraw);
    _api.onChessCheck(_onCheckFromSocket);
  }

  void detachSocketListeners() {
    _api.offChessMoveUpdate();
    _api.offChessMoveMade();
    _api.offChessGameOver();
    _api.offChessCheckmate();
    _api.offChessDraw();
    _api.offChessCheck();
  }

  void _handleIncomingSocketMove(dynamic data) {
    _resetSocketCheckBroadcastState();
    if (data is! Map) return;
    final m = Map<String, dynamic>.from(data);
    final rid = m['roomId']?.toString();
    if (rid != null && rid.isNotEmpty && rid != roomId) return;

    _syncTurnFromPayload(m);

    Map<String, dynamic>? innerMove;
    if (m['move'] is Map) {
      innerMove = Map<String, dynamic>.from(m['move'] as Map);
    }

    dynamic rawBoard = m['board'];
    if (rawBoard == null && innerMove != null) {
      rawBoard = innerMove['board'];
    }

    if (rawBoard != null && _is8x8BoardGrid(rawBoard)) {
      applyAuthoritativeBoardGrid(rawBoard as List<dynamic>, m);
      _socketCheckHintFromMovePayload(m, innerMove);
      _socketTerminalHintsFromMovePayload(m, innerMove);
      _inferTerminalFromAuthoritativeBoardIfNeeded();
      notifyListeners();
      return;
    }

    final uid =
        (m['userId'] ?? m['user_id'] ?? m['playerId'])?.toString() ?? '';
    List<int>? from = _parseCoordFlexible(m['from']);
    List<int>? to = _parseCoordFlexible(m['to']);
    if (innerMove != null) {
      from ??= _parseCoordFlexible(innerMove['from']);
      to ??= _parseCoordFlexible(innerMove['to']);
    }

    if (from != null &&
        to != null &&
        uid.isNotEmpty &&
        !_sameSocketUser(uid, myUserId)) {
      final dedupe = '${uid}_${from.join(",")}_${to.join(",")}';
      if (_lastIncomingDedupeKey != dedupe) {
        _lastIncomingDedupeKey = dedupe;
        _applyRemoteMove(from[0], from[1], to[0], to[1]);
      }
    }
    _socketCheckHintFromMovePayload(m, innerMove);
    _socketTerminalHintsFromMovePayload(m, innerMove);
    _inferTerminalFromAuthoritativeBoardIfNeeded();
    notifyListeners();
  }

  /// Empty squares are JSON `null` (correct for empty ranks — not missing data).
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

  void initializeBoard(GameThemeService theme) {
    final white = theme.whitePieces;
    final black = theme.blackPieces;
    final newBoard = List.generate(8, (_) => List<ChessPiece?>.filled(8, null));

    for (var i = 0; i < 8; i++) {
      newBoard[1][i] = ChessPiece(
        type: ChessPieceType.pawn,
        isWhite: false,
        imagePath: black['pawn_b'] as String,
      );
      newBoard[6][i] = ChessPiece(
        type: ChessPieceType.pawn,
        isWhite: true,
        imagePath: white['pawn_w'] as String,
      );
    }

    newBoard[0][0] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: false,
      imagePath: black['rook_b'] as String,
    );
    newBoard[0][7] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: false,
      imagePath: black['rook_b'] as String,
    );
    newBoard[7][0] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: true,
      imagePath: white['rook_w'] as String,
    );
    newBoard[7][7] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: true,
      imagePath: white['rook_w'] as String,
    );

    newBoard[0][1] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: false,
      imagePath: black['knight_b'] as String,
    );
    newBoard[0][6] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: false,
      imagePath: black['knight_b'] as String,
    );
    newBoard[7][1] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: true,
      imagePath: white['knight_w'] as String,
    );
    newBoard[7][6] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: true,
      imagePath: white['knight_w'] as String,
    );

    newBoard[0][2] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: false,
      imagePath: black['bishop_b'] as String,
    );
    newBoard[0][5] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: false,
      imagePath: black['bishop_b'] as String,
    );
    newBoard[7][2] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: true,
      imagePath: white['bishop_w'] as String,
    );
    newBoard[7][5] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: true,
      imagePath: white['bishop_w'] as String,
    );

    newBoard[0][3] = ChessPiece(
      type: ChessPieceType.queen,
      isWhite: false,
      imagePath: black['queen_b'] as String,
    );
    newBoard[7][3] = ChessPiece(
      type: ChessPieceType.queen,
      isWhite: true,
      imagePath: white['queen_w'] as String,
    );

    newBoard[0][4] = ChessPiece(
      type: ChessPieceType.king,
      isWhite: false,
      imagePath: black['king_b'] as String,
    );
    newBoard[7][4] = ChessPiece(
      type: ChessPieceType.king,
      isWhite: true,
      imagePath: white['king_w'] as String,
    );

    board = newBoard;
    _syncKingPositionsFromBoard();
    _halfmoveClock = 0;
    _positionKeyHistory
      ..clear()
      ..add(_boardPositionFingerprint());
    notifyListeners();
  }

  void _onGameOver(dynamic data) =>
      _applyTerminalOutcome(data, 'gameOver');

  void _onCheckmate(dynamic data) =>
      _applyTerminalOutcome(data, 'checkmate');

  void _syncTurnFromPayload(Map<String, dynamic> m) {
    if (m['turnPlayerId'] != null) {
      _liveGameData['turnPlayerId'] = m['turnPlayerId'].toString();
    }
    final v = m['isWhiteTurn'];
    if (v != null) {
      if (v is bool) {
        isWhiteTurn = v;
      } else if (v is num) {
        isWhiteTurn = v != 0;
      } else if (v is String) {
        final s = v.toLowerCase().trim();
        isWhiteTurn =
            s == 'true' || s == '1' || s == 'white' || s == 'yes';
      }
      _liveGameData['isWhiteTurn'] = isWhiteTurn;
    } else if (m['turnPlayerId'] != null ||
        (_liveGameData['turnPlayerId']?.toString().trim().isNotEmpty ?? false)) {
      final tp = (_liveGameData['turnPlayerId'] ?? m['turnPlayerId'])
          .toString();
      try {
        final pd = _liveGameData['playerData'];
        if (pd is List) {
          for (final e in pd) {
            if (e is! Map) continue;
            final row = Map<String, dynamic>.from(e);
            if (_sameSocketUser(row['userId']?.toString() ?? '', tp)) {
              final iw = row['isWhite'];
              if (iw is bool) {
                isWhiteTurn = iw;
              } else if (iw is num) {
                isWhiteTurn = iw != 0;
              } else if (iw is String) {
                final s = iw.toString().toLowerCase();
                isWhiteTurn = s == 'true' || s == '1';
              }
              _liveGameData['isWhiteTurn'] = isWhiteTurn;
              break;
            }
          }
        }
      } catch (_) {}
    }
    isMyTurn =
        _liveGameData['turnPlayerId'].toString().trim() == myUserId.trim();
  }

  void _advanceTurnLocal() {
    isWhiteTurn = !isWhiteTurn;
    final pd = List<Map<String, dynamic>>.from(
      _liveGameData['playerData'] as List,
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
      _liveGameData['turnPlayerId'] = next['userId']?.toString() ?? '';
    }
    _liveGameData['isWhiteTurn'] = isWhiteTurn;
    isMyTurn =
        _liveGameData['turnPlayerId'].toString().trim() == myUserId.trim();
  }

  void pieceSelected(int row, int col, BuildContext context) {
    if (selectedPiece == null && board[row][col] != null) {
      if (board[row][col]!.isWhite == isWhiteTurn) {
        selectedPiece = board[row][col];
        selectedRow = row;
        selectedCol = col;
      }
    } else if (selectedPiece != null &&
        board[row][col] != null &&
        board[row][col]!.isWhite == selectedPiece!.isWhite) {
      selectedPiece = board[row][col];
      selectedRow = row;
      selectedCol = col;
    } else if (selectedPiece != null &&
        validMoves.any((e) => e[0] == row && e[1] == col)) {
      movePiece(row, col, context);
    } else if (selectedPiece != null &&
        (board[row][col] == null || board[row][col]!.isWhite != isWhiteTurn)) {
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];
    }

    validMoves = calculateRealValidMoves(
      selectedRow,
      selectedCol,
      selectedPiece,
      true,
    );
    notifyListeners();
  }

  List<List<int>> calculateRawValidMoves(int row, int col, ChessPiece? piece) {
    final candidateMoves = <List<int>>[];
    if (piece == null) return candidateMoves;
    final direction = piece.isWhite ? -1 : 1;
    switch (piece.type) {
      case ChessPieceType.pawn:
        if (isInBoard(row + direction, col) &&
            board[row + direction][col] == null) {
          candidateMoves.add([row + direction, col]);
        }
        if ((row == 1 && !piece.isWhite) || (row == 6 && piece.isWhite)) {
          if (isInBoard(row + 2 * direction, col) &&
              board[row + 2 * direction][col] == null &&
              board[row + direction][col] == null) {
            candidateMoves.add([row + 2 * direction, col]);
          }
        }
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
        for (final d in [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
        ]) {
          var i = 1;
          while (true) {
            final newRow = row + i * d[0];
            final newCol = col + i * d[1];
            if (!isInBoard(newRow, newCol)) break;
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break;
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;
      case ChessPieceType.knight:
        for (final move in [
          [-2, -1],
          [-2, 1],
          [-1, -2],
          [-1, 2],
          [1, -2],
          [1, 2],
          [2, -1],
          [2, 1],
        ]) {
          final newRow = row + move[0];
          final newCol = col + move[1];
          if (!isInBoard(newRow, newCol)) continue;
          if (board[newRow][newCol] != null) {
            if (board[newRow][newCol]!.isWhite != piece.isWhite) {
              candidateMoves.add([newRow, newCol]);
            }
            continue;
          }
          candidateMoves.add([newRow, newCol]);
        }
        break;
      case ChessPieceType.bishop:
        for (final d in [
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ]) {
          var i = 1;
          while (true) {
            final newRow = row + i * d[0];
            final newCol = col + i * d[1];
            if (!isInBoard(newRow, newCol)) break;
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break;
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;
      case ChessPieceType.queen:
        for (final d in [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ]) {
          var i = 1;
          while (true) {
            final newRow = row + i * d[0];
            final newCol = col + i * d[1];
            if (!isInBoard(newRow, newCol)) break;
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break;
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;
      case ChessPieceType.king:
        for (final d in [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ]) {
          final newRow = row + d[0];
          final newCol = col + d[1];
          if (!isInBoard(newRow, newCol)) continue;
          if (board[newRow][newCol] != null) {
            if (board[newRow][newCol]!.isWhite != piece.isWhite) {
              candidateMoves.add([newRow, newCol]);
            }
            continue;
          }
          candidateMoves.add([newRow, newCol]);
        }
        break;
    }
    return candidateMoves;
  }

  List<List<int>> calculateRealValidMoves(
    int row,
    int col,
    ChessPiece? piece,
    bool checkSimulation,
  ) {
    final candidateMoves = calculateRawValidMoves(row, col, piece);
    if (!checkSimulation) return candidateMoves;
    final real = <List<int>>[];
    for (final move in candidateMoves) {
      if (simulatedMoveIsSafe(piece!, row, col, move[0], move[1])) {
        real.add(move);
      }
    }
    return real;
  }

  bool simulatedMoveIsSafe(
    ChessPiece piece,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
  ) {
    final originalDestinationPiece = board[endRow][endCol];
    List<int>? originalKingPosition;
    if (piece.type == ChessPieceType.king) {
      originalKingPosition = piece.isWhite
          ? [...whiteKingPosition]
          : [...blackKingPosition];
      if (piece.isWhite) {
        whiteKingPosition = [endRow, endCol];
      } else {
        blackKingPosition = [endRow, endCol];
      }
    }
    board[endRow][endCol] = piece;
    board[startRow][startCol] = null;
    final kingInCheck = isKingInCheck(piece.isWhite);
    board[startRow][startCol] = piece;
    board[endRow][endCol] = originalDestinationPiece;
    if (piece.type == ChessPieceType.king) {
      if (piece.isWhite) {
        whiteKingPosition = originalKingPosition!;
      } else {
        blackKingPosition = originalKingPosition!;
      }
    }
    return !kingInCheck;
  }

  bool isKingInCheck(bool isWhiteKing) {
    final kingPosition = _kingSquareOnBoard(isWhiteKing);
    if (kingPosition == null) return false;
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        if (board[i][j] == null || board[i][j]!.isWhite == isWhiteKing) {
          continue;
        }
        final pieceValidMoves = calculateRealValidMoves(
          i,
          j,
          board[i][j],
          false,
        );
        if (pieceValidMoves.any(
          (move) => move[0] == kingPosition[0] && move[1] == kingPosition[1],
        )) {
          return true;
        }
      }
    }
    return false;
  }

  /// Pieces ([row,col]) that attack [whiteKingAttacked]'s king (pseudo-legal), for socket hints.
  List<List<int>> _collectSquaresAttackingKing(bool whiteKingAttacked) {
    final kp = _kingSquareOnBoard(whiteKingAttacked);
    if (kp == null) return [];
    final out = <List<int>>[];
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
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

  /// Side to move has no legal moves and is not in check.
  bool isStalemate(bool whiteToMove) {
    if (isKingInCheck(whiteToMove)) return false;
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        if (board[i][j] == null || board[i][j]!.isWhite != whiteToMove) {
          continue;
        }
        final pieceValidMoves = calculateRealValidMoves(
          i,
          j,
          board[i][j],
          true,
        );
        if (pieceValidMoves.isNotEmpty) return false;
      }
    }
    return true;
  }

  /// No possible checkmate remaining (subset of FIDE dead-position-style rules).
  bool _boardHasInsufficientMatingMaterial() {
    bool anyPawnRookQueen = false;
    int whiteKnights = 0;
    int blackKnights = 0;
    int whiteLBishops = 0;
    int whiteDBishops = 0;
    int blackLBishops = 0;
    int blackDBishops = 0;

    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p == null) continue;
        switch (p.type) {
          case ChessPieceType.pawn:
          case ChessPieceType.rook:
          case ChessPieceType.queen:
            anyPawnRookQueen = true;
            break;
          case ChessPieceType.knight:
            if (p.isWhite) {
              whiteKnights++;
            } else {
              blackKnights++;
            }
            break;
          case ChessPieceType.bishop:
            final lightSq = ((r + c) % 2) == 0;
            if (p.isWhite) {
              if (lightSq) {
                whiteLBishops++;
              } else {
                whiteDBishops++;
              }
            } else if (lightSq) {
              blackLBishops++;
            } else {
              blackDBishops++;
            }
            break;
          case ChessPieceType.king:
            break;
        }
      }
    }

    if (anyPawnRookQueen) return false;

    final wMinors =
        whiteKnights + whiteLBishops + whiteDBishops;
    final bMinors =
        blackKnights + blackLBishops + blackDBishops;
    final totalMinor = wMinors + bMinors;

    if (totalMinor == 0) return true;
    if (totalMinor == 1) return true;

    if (wMinors <= 1 && bMinors <= 1) {
      if (totalMinor == 2) {
        if (whiteKnights == 1 && blackKnights == 1) return true;
        if ((whiteKnights == 1 && blackKnights == 1)) return true;
        if (whiteKnights != 0 && blackKnights != 0) return true;

        final wBishopOnly = whiteLBishops + whiteDBishops;
        final bBishopOnly = blackLBishops + blackDBishops;

        if (wBishopOnly == 1 &&
            whiteKnights == 0 &&
            bBishopOnly == 1 &&
            blackKnights == 0) {
          if ((whiteLBishops > 0 && blackLBishops > 0) ||
              (whiteDBishops > 0 && blackDBishops > 0)) {
            return true;
          }
        }
      }
      return totalMinor <= 3;
    }
    return false;
  }

  String _boardPositionFingerprint() {
    final sb = StringBuffer(isWhiteTurn ? 'W;' : 'B;');
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        final p = board[i][j];
        if (p == null) {
          sb.write('.');
          continue;
        }
        late String letter;
        switch (p.type) {
          case ChessPieceType.king:
            letter = 'k';
          case ChessPieceType.queen:
            letter = 'q';
          case ChessPieceType.rook:
            letter = 'r';
          case ChessPieceType.bishop:
            letter = 'b';
          case ChessPieceType.knight:
            letter = 'n';
          case ChessPieceType.pawn:
            letter = 'p';
        }
        sb.write(p.isWhite ? letter.toUpperCase() : letter);
      }
      sb.write('|');
    }
    return sb.toString();
  }

  void _tickHalfmoveAfterPly(bool wasCaptureOrEnPassant, bool pawnMoved) {
    if (wasCaptureOrEnPassant || pawnMoved) {
      _halfmoveClock = 0;
    } else {
      _halfmoveClock++;
      if (_halfmoveClock > 150) _halfmoveClock = 150;
    }
  }

  void _appendPositionFingerprintToHistory() {
    _positionKeyHistory.add(_boardPositionFingerprint());
    if (_positionKeyHistory.length > 400) {
      _positionKeyHistory.removeRange(
        0,
        _positionKeyHistory.length - 300,
      );
    }
  }

  bool _tripleRepetitionReached() {
    if (_positionKeyHistory.isEmpty) return false;
    final k = _positionKeyHistory.last;
    final n =
        _positionKeyHistory.fold<int>(
          0,
          (a, e) => a + (e == k ? 1 : 0),
        );
    return n >= 3;
  }

  void _resetDrawTrackingSyncFromAuthority({int? halfmoveFromSocket}) {
    if (halfmoveFromSocket != null) {
      _halfmoveClock = halfmoveFromSocket.clamp(0, 200);
    } else {
      _halfmoveClock = 0;
    }
    _positionKeyHistory
      ..clear()
      ..add(_boardPositionFingerprint());
  }

  /// Returns socket-friendly draw reason slug if the game ends in a draw on this ply.
  String? _consumeAutomaticDrawIfApplicable() {
    if (terminalHasWinner || terminalEndReason == 'draw') return null;

    final side = isWhiteTurn;

    if (isStalemate(side)) {
      _applyAutomaticDrawEnding(
        'Stalemate',
        'stalemate',
      );
      return 'stalemate';
    }
    if (_boardHasInsufficientMatingMaterial()) {
      _applyAutomaticDrawEnding(
        'Draw — insufficient material',
        'insufficient_material',
      );
      return 'insufficient_material';
    }
    if (_halfmoveClock >= 100) {
      _applyAutomaticDrawEnding(
        'Draw — fifty-move rule',
        'fifty_moves',
      );
      return 'fifty_moves';
    }
    if (_tripleRepetitionReached()) {
      _applyAutomaticDrawEnding(
        'Draw — threefold repetition',
        'threefold_repetition',
      );
      return 'threefold_repetition';
    }
    return null;
  }

  void _applyAutomaticDrawEnding(String subtitle, String socketReason) {
    terminalEndReason = 'draw';
    terminalDrawSubtitle = subtitle;
    _liveGameData['winnerId'] = '';
    _liveGameData['loserId'] = '';
    _clearBoardInteractionState();
  }

  bool isCheckMate(bool isWhiteKing) {
    if (!isKingInCheck(isWhiteKing)) return false;
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        if (board[i][j] == null || board[i][j]!.isWhite != isWhiteKing) {
          continue;
        }
        final pieceValidMoves = calculateRealValidMoves(
          i,
          j,
          board[i][j],
          true,
        );
        if (pieceValidMoves.isNotEmpty) return false;
      }
    }
    return true;
  }

  Future<void> movePiece(int newRow, int newCol, BuildContext context) async {
    try {
      final fr = selectedRow;
      final fc = selectedCol;
      final moving = selectedPiece;
      if (moving == null || fr < 0) return;

      final preyOnDest = board[newRow][newCol];
      final wasCapture = preyOnDest != null;
      if (preyOnDest != null) {
        if (preyOnDest.isWhite) {
          whitePiecesTaken.add(preyOnDest);
        } else {
          blackPiecesTaken.add(preyOnDest);
        }
      }
      if (moving.type == ChessPieceType.king) {
        if (moving.isWhite) {
          whiteKingPosition = [newRow, newCol];
        } else {
          blackKingPosition = [newRow, newCol];
        }
      }

      board[newRow][newCol] = moving;
      board[fr][fc] = null;
      _syncKingPositionsFromBoard();

      final oppKingIsWhite = !moving.isWhite;
      List<int>? emitCheckedKingSq;
      List<List<int>> emitCheckingSquares = [];
      final emitIsCheck = isKingInCheck(oppKingIsWhite);
      final emitIsCheckmate =
          emitIsCheck ? isCheckMate(oppKingIsWhite) : false;
      if (emitIsCheck) {
        emitCheckedKingSq = _kingSquareOnBoard(oppKingIsWhite);
        emitCheckingSquares = _collectSquaresAttackingKing(oppKingIsWhite);
      }

      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];

      _advanceTurnLocal();
      _resetSocketCheckBroadcastState();

      /// Mirror emitted check coords locally so banner + attacker highlights appear
      /// before relay; echoed `move`/ `check` payloads replace this.
      if (emitCheckedKingSq != null && emitCheckedKingSq.length >= 2) {
        _socketSaysCheck = true;
        _socketCheckedKingSquare = List<int>.from(emitCheckedKingSq);
        for (final e in emitCheckingSquares) {
          if (e.length >= 2) _socketCheckingSquares.add([e[0], e[1]]);
        }
      }

      _tickHalfmoveAfterPly(wasCapture, moving.type == ChessPieceType.pawn);
      _appendPositionFingerprintToHistory();
      final drawSlug = _consumeAutomaticDrawIfApplicable();
      final emitIsDraw = drawSlug != null;

      _inferTerminalFromAuthoritativeBoardIfNeeded();

      notifyListeners();

      _api.emitChessMakeMove(
        roomId: roomId,
        userId: myUserId,
        from: [fr, fc],
        to: [newRow, newCol],
        board: _boardGridSnapshotForSocket(),
        checkedKingSquare: emitCheckedKingSq,
        checkingSquares: emitCheckingSquares.isEmpty ? null : emitCheckingSquares,
        declareDrawReason: drawSlug,
        halfmoveClock: _halfmoveClock,
        isCheck: emitIsCheck,
        isCheckmate: emitIsCheckmate,
        isDraw: emitIsDraw,
      );
      if (drawSlug != null) {
        _api.emitChessDraw(
          roomId: roomId,
          userId: myUserId,
          reason: drawSlug,
        );
      }
    } catch (e) {
      debugPrint('ChessOnline movePiece: $e');
    }
  }

  void _applyRemoteMove(int fromRow, int fromCol, int toRow, int toCol) {
    if (board[fromRow][fromCol] == null) return;
    final piece = board[fromRow][fromCol];
    final capturedPiece = board[toRow][toCol];
    final wasCapture = capturedPiece != null;
    final pawnMoved = piece!.type == ChessPieceType.pawn;

    board[toRow][toCol] = piece;
    board[fromRow][fromCol] = null;
    if (capturedPiece != null) {
      if (capturedPiece.isWhite) {
        whitePiecesTaken.add(capturedPiece);
      } else {
        blackPiecesTaken.add(capturedPiece);
      }
    }
    if (piece.type == ChessPieceType.king) {
      if (piece.isWhite) {
        whiteKingPosition = [toRow, toCol];
      } else {
        blackKingPosition = [toRow, toCol];
      }
    }
    _syncKingPositionsFromBoard();
    selectedPiece = null;
    selectedRow = -1;
    selectedCol = -1;
    validMoves = [];

    _tickHalfmoveAfterPly(wasCapture, pawnMoved);
    _appendPositionFingerprintToHistory();
    _consumeAutomaticDrawIfApplicable();
  }

  void updateBoardFromServer(
    List<dynamic> boardData, {
    List<dynamic>? whiteCapturedData,
    List<dynamic>? blackCapturedData,
  }) {
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        board[r][c] = null;
      }
    }
    whitePiecesTaken.clear();
    blackPiecesTaken.clear();

    ChessPieceType parseType(String type) {
      switch (type) {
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

    for (final pieceData in boardData) {
      if (pieceData is! Map) continue;
      final m = Map<String, dynamic>.from(pieceData);
      final rowRaw = m['row'];
      final colRaw = m['col'];
      final row = rowRaw is int
          ? rowRaw
          : int.tryParse(rowRaw?.toString() ?? '');
      final col = colRaw is int
          ? colRaw
          : int.tryParse(colRaw?.toString() ?? '');
      if (row == null || col == null) continue;
      final type = m['type']?.toString().split('.').last ?? 'pawn';
      final iw = m['isWhite'];
      final isW = iw is bool ? iw : (iw is num ? iw != 0 : true);
      final imagePath = m['imagePath']?.toString() ?? '';
      final pieceType = parseType(type);
      board[row][col] = ChessPiece(
        type: pieceType,
        isWhite: isW,
        imagePath: imagePath,
      );
      if (pieceType == ChessPieceType.king) {
        if (isW) {
          whiteKingPosition = [row, col];
        } else {
          blackKingPosition = [row, col];
        }
      }
    }

    void addCaptured(List<dynamic>? list, bool toWhiteList) {
      if (list == null) return;
      for (final pieceData in list) {
        if (pieceData is! Map) continue;
        final m = Map<String, dynamic>.from(pieceData);
        final type = m['type']?.toString().split('.').last ?? 'pawn';
        final iw = m['isWhite'];
        final isW = iw is bool ? iw : (iw is num ? iw != 0 : true);
        final imagePath = m['imagePath']?.toString() ?? '';
        final p = ChessPiece(
          type: parseType(type),
          isWhite: isW,
          imagePath: imagePath,
        );
        if (toWhiteList) {
          whitePiecesTaken.add(p);
        } else {
          blackPiecesTaken.add(p);
        }
      }
    }

    addCaptured(whiteCapturedData, true);
    addCaptured(blackCapturedData, false);
    notifyListeners();
  }

  Future<void> setBoardCase(int row, int col, BuildContext context) async {
    if (shouldShowEndPopup) return;
    if (!isMyTurn) return;
    if (liveGameData?['turnPlayerId']?.toString().trim() != myUserId.trim()) {
      return;
    }
    if (selectedPiece == null && board[row][col] != null) {
      if (board[row][col]!.isWhite == isWhiteTurn) {
        pieceSelected(row, col, context);
      }
    } else if (selectedPiece != null &&
        validMoves.any((move) => move[0] == row && move[1] == col)) {
      await movePiece(row, col, context);
    } else if (selectedPiece != null &&
        selectedRow == row &&
        selectedCol == col) {
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];
      notifyListeners();
    } else if (selectedPiece != null &&
        board[row][col] != null &&
        board[row][col]!.isWhite == isWhiteTurn) {
      pieceSelected(row, col, context);
    } else if (selectedPiece != null &&
        (board[row][col] == null || board[row][col]!.isWhite != isWhiteTurn)) {
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];
      notifyListeners();
    } else {
      pieceSelected(row, col, context);
    }
  }

  String whitePlayerName() {
    final pd = _liveGameData['playerData'] as List?;
    if (pd == null) return 'White';
    for (final e in pd) {
      if (e is Map && e['isWhite'] == true) {
        return e['name']?.toString() ?? 'White';
      }
    }
    return 'White';
  }

  String blackPlayerName() {
    final pd = _liveGameData['playerData'] as List?;
    if (pd == null) return 'Black';
    for (final e in pd) {
      if (e is Map && e['isWhite'] == false) {
        return e['name']?.toString() ?? 'Black';
      }
    }
    return 'Black';
  }
}
