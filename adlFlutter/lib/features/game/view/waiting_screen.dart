import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/features/game/view/game_screen.dart';
import 'package:grandMastii/features/game/services/game_services.dart';
import 'package:grandMastii/features/game/widgets/searching_animation.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:provider/provider.dart' hide Consumer;
import 'chess_room_joined_parser.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../shared/widgets/app_bar_back_button.dart';

class WaitingScreen extends StatefulWidget {
  final String roomId;
  final String myUserId;
  final String myName;
  final String? myImage;
  final List<Map<String, dynamic>> initialPlayers;
  final bool initialIsMyTurn;
  final String? initialTurnPlayerId;
  final bool isChessLobbyCreator;

  /// From `roomJoined` when opening via go_router / first payload.
  final bool? initialRoomIsWhiteTurn;

  const WaitingScreen({
    super.key,
    this.roomId = '',
    this.myUserId = '',
    this.myName = 'Player',
    this.myImage,
    this.initialPlayers = const [],
    this.initialIsMyTurn = false,
    this.initialTurnPlayerId,
    this.isChessLobbyCreator = false,
    this.initialRoomIsWhiteTurn,
  });

  @override
  State<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends State<WaitingScreen>
    with TickerProviderStateMixin {
  static const String _kPlaceholderOpponentId = '__chess_opponent_pending__';

  late AnimationController animationController;
  final ApiClient _api = ApiClient.instance;

  List<Map<String, dynamic>> players = [];
  bool isMyTurn = false;
  String? turnPlayerId;
  bool _isGameStarted = false;
  bool _isOpponentLeft = false;
  bool _dialogShown = false;
  bool _matchReadyFromServer = false;
  Map<String, dynamic> _lastChessPayload = {};

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _lastChessPayload = flattenChessRoomJoinedPayload(_initialRoomJoinedMap());
    players = _resolvePlayersFromPayload(_lastChessPayload);
    isMyTurn = widget.initialIsMyTurn;
    turnPlayerId = widget.initialTurnPlayerId;

    _setupSocketListeners();

    WidgetsBinding.instance.addPostFrameCallback((_) => _tryNavigateIfReady());
  }

  Map<String, dynamic> _initialRoomJoinedMap() => {
    if (widget.initialPlayers.isNotEmpty) 'players': widget.initialPlayers,
    'turnPlayerId': widget.initialTurnPlayerId,
    'roomId': widget.roomId,
    if (widget.initialRoomIsWhiteTurn != null)
      'isWhiteTurn': widget.initialRoomIsWhiteTurn,
  };

  void _tryNavigateIfReady() {
    if (!mounted || _isGameStarted) return;
    if (!_shouldNavigateToGame(_lastChessPayload, players)) return;
    _isGameStarted = true;
    _navigateToGameScreen({
      'roomId': widget.roomId,
      'turnPlayerId': turnPlayerId,
      'players': players,
      'isWhiteTurn': _lastChessPayload['isWhiteTurn'] ?? true,
    });
  }

  /// Two real users from payload, or server says ≥2 in room / ready to play.
  bool _shouldNavigateToGame(
    Map<String, dynamic> raw,
    List<Map<String, dynamic>> resolved,
  ) {
    if (_distinctUserCount(resolved) >= 2) return true;
    if (_serverRosterCount(raw) >= 2) return true;
    if (_matchReadyFromServer) return true;
    return false;
  }

  int _serverRosterCount(Map<String, dynamic> raw) {
    final flat = flattenChessRoomJoinedPayload(raw);
    int max = 0;
    final p = flat['players'];
    if (p is List && p.length > max) max = p.length;
    for (final key in [
      'userIds',
      'playerIds',
      'participantIds',
      'participants',
    ]) {
      final v = flat[key];
      if (v is List && v.length > max) max = v.length;
    }
    for (final key in [
      'playerCount',
      'playersCount',
      'participantCount',
      'memberCount',
    ]) {
      final v = flat[key];
      final n = v is int
          ? v
          : (v is num ? v.toInt() : int.tryParse(v?.toString() ?? ''));
      if (n != null && n > max) max = n;
    }
    if (flat['whitePlayer'] is Map && flat['blackPlayer'] is Map) {
      max = max > 2 ? max : 2;
    }
    if (flat['opponent'] is Map) max = max > 1 ? max : 2;
    if (flat['opponentId'] != null ||
        flat['opponentUserId'] != null ||
        flat['joinedUserId'] != null) {
      max = max > 1 ? max : 2;
    }
    return max;
  }

  List<Map<String, dynamic>> _displayRoster() {
    final ro = players.map((e) => Map<String, dynamic>.from(e)).toList();
    final needGuest =
        widget.isChessLobbyCreator &&
        _distinctUserCount(ro) < 2 &&
        (_serverRosterCount(_lastChessPayload) >= 2 || _matchReadyFromServer);
    if (needGuest) {
      ro.add({'userId': _kPlaceholderOpponentId, 'name': 'Opponent'});
    }
    return ro;
  }

  void _setupSocketListeners() {
    _api.onChessRoomJoined((data) {
      if (!mounted) return;
      final flat = flattenChessRoomJoinedPayload(data);
      if (flat.isEmpty) return;

      _lastChessPayload = flat;
      final resolved = _resolvePlayersFromPayload(flat);
      final newTurnPlayerId = flat['turnPlayerId']?.toString();

      setState(() {
        players = resolved;
        turnPlayerId = newTurnPlayerId;
        isMyTurn =
            newTurnPlayerId != null &&
            newTurnPlayerId.toString().trim() == widget.myUserId.trim();
      });

      if (_shouldNavigateToGame(flat, resolved) && !_isGameStarted) {
        _isGameStarted = true;
        final forNav = Map<String, dynamic>.from(flat);
        forNav['players'] = resolved;
        _navigateToGameScreen(forNav);
      }
    });

    _api.onChessWaitingForOpponent((data) {
      if (!mounted || _isGameStarted) return;
      var ready = false;
      if (data is Map) {
        final m = Map<String, dynamic>.from(data);
        final w = m['waiting'];
        final r = m['ready'];
        if (w == false || w == 0 || w == 'false') ready = true;
        if (r == true || r == 1 || r == 'true') ready = true;
        final s = m['status']?.toString().toLowerCase();
        if (s == 'ready' || s == 'playing' || s == 'started') ready = true;
      }
      if (!ready) return;
      setState(() => _matchReadyFromServer = true);
      final flat = flattenChessRoomJoinedPayload(_lastChessPayload);
      final resolved = _resolvePlayersFromPayload(flat);
      if (_shouldNavigateToGame(flat, resolved) && !_isGameStarted) {
        _isGameStarted = true;
        _navigateToGameScreen({
          ...flat,
          'turnPlayerId': turnPlayerId ?? flat['turnPlayerId'],
          'players': resolved,
        });
      }
    });

    // Opponent disconnected while waiting
    _api.onChessOpponentLeft((data) {
      if (!mounted || _isOpponentLeft) return;
      setState(() => _isOpponentLeft = true);
      _showOpponentLeftDialog();
    });
  }

  void _navigateToGameScreen(Map<String, dynamic> roomData) {
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      final rid = roomData['roomId']?.toString() ?? widget.roomId;
      final tp = roomData['turnPlayerId']?.toString() ?? turnPlayerId;
      var list = _resolvePlayersFromPayload(
        Map<String, dynamic>.from(roomData),
      );
      list.removeWhere((p) => _playerId(p) == _kPlaceholderOpponentId);
      if (_distinctUserCount(list) < 2) {
        list = _dedupeByUserId([
          _mergeLocalIfMe(_syntheticSelf()),
          {'userId': '0', 'name': 'Opponent'},
        ]);
      }
      var initialWhiteTurn = true;
      final iwt = roomData['isWhiteTurn'];
      if (iwt is bool) {
        initialWhiteTurn = iwt;
      } else if (iwt is num) {
        initialWhiteTurn = iwt != 0;
      }
      var p1 = widget.myName;
      var p2 = 'Opponent';
      for (final p in list) {
        final id = p['userId']?.toString() ?? '';
        final n = p['name']?.toString() ?? 'Player';
        if (id == widget.myUserId) {
          p1 = n;
        } else if (id.isNotEmpty && id != '0') {
          p2 = n;
        }
      }
      final game = GameController();
      game.configureSocketOnlineSession(
        roomId: rid,
        myUserId: widget.myUserId,
        players: list,
        initialIsWhiteTurn: initialWhiteTurn,
        initialTurnPlayerId: tp,
        iCreatedLobby: widget.isChessLobbyCreator,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider<GameController>.value(
            value: game,
            child: DashBoardScreen(player1: p1, player2: p2),
          ),
        ),
      );
    });
  }

  void _showOpponentLeftDialog() {
    if (!mounted || _dialogShown) return;
    _dialogShown = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Opponent Left'),
        content: const Text('Your opponent has left the room.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    animationController.dispose();
    _api.offChessRoomJoined();
    _api.offChessWaitingForOpponent();
    _api.offChessOpponentLeft();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: ScreenSize.width,
        height: ScreenSize.height,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 15),
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.25),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppBarBackButton(),
            // Players section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPlayerAvatar(hostSlot: true),
                Image.asset(
                  Assets.assets.images.voiceParty.vsPk.path,
                  scale: 3,
                ),
                _buildPlayerAvatar(hostSlot: false),
              ],
            ),

            const SizedBox(height: 60),
            const Center(child: PlayerSearchingAnimation()),

            const Spacer(),
            Center(
              child: AppText(
                _isGameStarted
                    ? 'Game starting...'
                    : 'Looking for your opponent...',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColor.white,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            SizedBox(height: AppSpacing.xl),

            // Room code — share this with your friend (voice / copy). We do not
            // auto-post to group chat because the server rejects chat after chess join.
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        AppText(
                          'Room Code',
                          fontSize: 12,
                          color: AppColor.white.withValues(alpha: 0.8),
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          widget.roomId.isEmpty ? '—' : widget.roomId,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColor.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: widget.roomId.isEmpty
                        ? null
                        : () async {
                            await Clipboard.setData(
                              ClipboardData(text: widget.roomId),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Room code copied'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                    icon: const Icon(
                      Icons.copy,
                      color: Colors.white70,
                      size: 18,
                    ),
                    label: AppText(
                      'Copy code',
                      color: Colors.white.withValues(alpha: 0.95),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: AppText(
                      'Tell your friend this code — they tap Game → Chess and enter it to join.',
                      fontSize: 12,
                      color: AppColor.white.withValues(alpha: 0.7),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  /// Server `players` / id lists / `turnPlayerId` vs me (joiner sees host id).
  List<Map<String, dynamic>> _resolvePlayersFromPayload(
    Map<String, dynamic> raw,
  ) {
    final flat = flattenChessRoomJoinedPayload(raw);
    final src = flat.isNotEmpty ? flat : raw;
    final my = widget.myUserId.trim();
    final merged = <Map<String, dynamic>>[];

    void extendFromKey(String key) {
      final slice = src[key];
      if (slice == null) return;
      for (final m in _normalizePlayerList(slice)) {
        merged.add(_flattenPlayerMap(Map<String, dynamic>.from(m)));
      }
    }

    for (final key in ['players', 'playerList', 'members', 'roomPlayers']) {
      extendFromKey(key);
    }

    for (final key in [
      'userIds',
      'playerIds',
      'participantIds',
      'participants',
    ]) {
      final v = src[key];
      if (v is! List) continue;
      for (final e in v) {
        final id = e?.toString().trim() ?? '';
        if (id.isNotEmpty) {
          merged.add(_flattenPlayerMap({'userId': id}));
        }
      }
    }

    for (final key in [
      'opponentId',
      'otherPlayerId',
      'joinedUserId',
      'opponentUserId',
    ]) {
      final v = src[key];
      if (v == null) continue;
      final id = v.toString().trim();
      if (id.isEmpty) continue;
      merged.add(_flattenPlayerMap({'userId': id}));
    }

    final opp = src['opponent'];
    if (opp is Map) {
      merged.add(_flattenPlayerMap(Map<String, dynamic>.from(opp)));
    }

    for (final key in ['whitePlayer', 'blackPlayer', 'white', 'black']) {
      final v = src[key];
      if (v is Map) {
        merged.add(_flattenPlayerMap(Map<String, dynamic>.from(v)));
      }
    }

    final tp = src['turnPlayerId']?.toString().trim();
    if (my.isNotEmpty &&
        tp != null &&
        tp.isNotEmpty &&
        !_sameChessUserId(tp, my)) {
      if (!merged.any((p) => _sameChessUserId(_playerId(p), my))) {
        merged.add(_flattenPlayerMap(_mergeLocalIfMe({'userId': my})));
      }
      if (!merged.any((p) => _sameChessUserId(_playerId(p), tp))) {
        merged.add(_flattenPlayerMap({'userId': tp}));
      }
    }

    return _dedupeByUserId(
      merged.map((e) => _mergeLocalIfMe(Map<String, dynamic>.from(e))).toList(),
    );
  }

  List<Map<String, dynamic>> _dedupeByUserId(List<Map<String, dynamic>> items) {
    final map = <String, Map<String, dynamic>>{};
    for (final e in items) {
      final id = _playerId(e);
      if (id.isEmpty) continue;
      final key = _canonicalUserKeyForDedup(id);
      final prev = map[key];
      map[key] = prev == null
          ? Map<String, dynamic>.from(e)
          : _mergePreferRicher(prev, Map<String, dynamic>.from(e));
    }
    return map.values.toList();
  }

  /// e.g. `77116` and `user_77116` collapse to same roster row.
  String _canonicalUserKeyForDedup(String raw) {
    final n = _normalizeChessUserId(raw).replaceAll(RegExp(r'[^\d]'), '');
    if (n.isNotEmpty) return n;
    return _normalizeChessUserId(raw).toLowerCase();
  }

  Map<String, dynamic> _mergePreferRicher(
    Map<String, dynamic> a,
    Map<String, dynamic> b,
  ) {
    final out = Map<String, dynamic>.from(a);
    final pa = _playerId(out);
    final pb = _playerId(b);
    if (pa.isEmpty && pb.isNotEmpty) {
      out['userId'] ??= b['userId'] ?? b['user_id'] ?? b['id'];
    }
    for (final e in b.entries) {
      final k = e.key;
      if (k == 'userId' || k == 'user_id' || k == 'id') continue;
      final existing = out[k];
      final incoming = e.value;
      if (_mergeFieldIsEmpty(existing) && !_mergeFieldIsEmpty(incoming)) {
        out[k] = incoming;
      }
    }
    return out;
  }

  bool _mergeFieldIsEmpty(dynamic v) =>
      v == null || (v is String && v.trim().isEmpty);

  String _normalizeChessUserId(String? raw) {
    if (raw == null) return '';
    var s = raw.toString().trim();
    if (s.toLowerCase().startsWith('user_')) {
      s = s.substring(5);
    }
    return s.trim();
  }

  bool _sameChessUserId(String a, String b) {
    final na = _normalizeChessUserId(a);
    final nb = _normalizeChessUserId(b);
    if (na.isEmpty || nb.isEmpty) return false;
    if (na == nb) return true;
    final ia = int.tryParse(na.replaceAll(RegExp(r'[^\d]'), ''));
    final ib = int.tryParse(nb.replaceAll(RegExp(r'[^\d]'), ''));
    return ia != null && ib != null && ia == ib;
  }

  int? _profileIntFromChessUserId(String raw) {
    final digits = _normalizeChessUserId(raw).replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  Map<String, dynamic> _enrichPlayerFromUserData(
    Map<String, dynamic> base,
    UserData user,
  ) {
    final m = Map<String, dynamic>.from(base);
    final needName =
        _mergeFieldIsEmpty(m['name']) &&
        _mergeFieldIsEmpty(m['username']) &&
        _mergeFieldIsEmpty(m['user_name']);
    if (needName) {
      final n = user.name?.trim().isNotEmpty == true
          ? user.name!.trim()
          : user.username?.trim() ?? '';
      if (n.isNotEmpty) m['name'] = n;
    }
    final au = user.avatarUrl?.trim();
    if (_avatarFromMap(m) == null &&
        au != null &&
        au.isNotEmpty &&
        au != 'null') {
      m['avatarUrl'] = au;
    }
    return m;
  }

  /// Parses raw socket `players` ([], list, single map, nested `user`).
  List<Map<String, dynamic>> _normalizePlayerList(dynamic raw) {
    if (raw == null) return [];
    if (raw is Map) {
      final one = _flattenPlayerMap(Map<String, dynamic>.from(raw));
      if (_playerId(one).isEmpty && !_hasReadableName(one)) return [];
      return [one];
    }
    if (raw is! List) return [];
    final out = <Map<String, dynamic>>[];
    for (final e in raw) {
      if (e is Map) {
        final m = _flattenPlayerMap(Map<String, dynamic>.from(e));
        if (_playerId(m).isNotEmpty || _hasReadableName(m)) {
          out.add(m);
        }
      }
    }
    return out;
  }

  Map<String, dynamic> _flattenPlayerMap(Map<String, dynamic> m) {
    final map = Map<String, dynamic>.from(m);
    final nested =
        map['user'] ?? map['player'] ?? map['profile'] ?? map['member'];
    if (nested is Map) {
      final u = Map<String, dynamic>.from(nested);
      map['userId'] ??= u['userId'] ?? u['user_id'] ?? u['id'];
      map['name'] ??= u['name'] ?? u['user_name'] ?? u['username'];
      map['avatarUrl'] ??=
          u['avatarUrl'] ?? u['avatar_url'] ?? u['avatar'] ?? u['userImage'];
    }
    return map;
  }

  bool _hasReadableName(Map<String, dynamic> m) {
    final n = (m['name'] ?? m['user_name'] ?? m['username'])?.toString().trim();
    return n != null && n.isNotEmpty;
  }

  int _distinctUserCount(List<Map<String, dynamic>> list) {
    final keys = <String>{};
    for (final p in list) {
      final id = _playerId(p);
      if (id.isEmpty) continue;
      keys.add(_canonicalUserKeyForDedup(id));
    }
    if (keys.length >= 2) return keys.length;
    if (list.length >= 2) return list.length;
    return keys.length;
  }

  /// Backend payloads vary; ids + nested user are normalized first.
  static String _playerId(Map<String, dynamic>? p) {
    if (p == null || p.isEmpty) return '';
    final v = p['userId'] ?? p['user_id'] ?? p['id'] ?? p['uid'];
    return v?.toString().trim() ?? '';
  }

  static String? _avatarFromMap(Map<String, dynamic>? p) {
    if (p == null) return null;
    final a =
        p['avatarUrl'] ?? p['avatar_url'] ?? p['userImage'] ?? p['avatar'];
    final s = a?.toString();
    return (s != null && s.isNotEmpty) ? s : null;
  }

  static String _nameFromMap(Map<String, dynamic>? p) {
    if (p == null) return '—';
    final n = p['name'] ?? p['user_name'] ?? p['username'];
    return n?.toString().isNotEmpty == true ? n.toString() : 'Player';
  }

  /// Merge local profile when server entry is slim but ids match current user.
  Map<String, dynamic> _mergeLocalIfMe(Map<String, dynamic> raw) {
    final copy = Map<String, dynamic>.from(raw);
    final pid = _playerId(copy);
    final my = widget.myUserId.trim();
    if (pid.isNotEmpty && _sameChessUserId(pid, my)) {
      if (_mergeFieldIsEmpty(copy['name']) && widget.myName.isNotEmpty) {
        copy['name'] = widget.myName;
      }
      if (_mergeFieldIsEmpty(copy['avatarUrl']) && widget.myImage != null) {
        copy['avatarUrl'] = widget.myImage;
      }
    }
    return copy;
  }

  Map<String, dynamic> _syntheticSelf() {
    return {
      'userId': widget.myUserId,
      'name': widget.myName,
      'avatarUrl': widget.myImage,
    };
  }

  /// Host / guest columns: use user ids, not array index (socket order varies).
  Map<String, dynamic>? _hostProfile() {
    final roster = _displayRoster()
        .map((e) => _mergeLocalIfMe(Map<String, dynamic>.from(e)))
        .toList();
    final my = widget.myUserId.trim();

    if (widget.isChessLobbyCreator) {
      final mine = roster.where((p) => _sameChessUserId(_playerId(p), my));
      if (mine.isNotEmpty) return mine.first;
      return _mergeLocalIfMe(_syntheticSelf());
    }

    // Joiner: host = any entry that is not me (ids may be missing on some APIs).
    for (final p in roster) {
      final id = _playerId(p);
      if (id.isNotEmpty && !_sameChessUserId(id, my)) return p;
    }
    if (roster.length == 1) {
      final only = roster.first;
      if (!_sameChessUserId(_playerId(only), my)) return only;
      if (_playerId(only).isEmpty) return only;
    }
    return null;
  }

  Map<String, dynamic>? _guestProfile() {
    final roster = _displayRoster()
        .map((e) => _mergeLocalIfMe(Map<String, dynamic>.from(e)))
        .toList();
    final my = widget.myUserId.trim();

    if (widget.isChessLobbyCreator) {
      final notMe = roster.where((p) => !_sameChessUserId(_playerId(p), my));
      if (notMe.isNotEmpty) return notMe.first;
      return null;
    }

    final mine = roster.where((p) => _sameChessUserId(_playerId(p), my));
    if (mine.isNotEmpty) return mine.first;
    return _mergeLocalIfMe(_syntheticSelf());
  }

  /// Host (created) vs guest — not raw [0]/[1] index.
  Widget _buildPlayerAvatar({required bool hostSlot}) {
    final merged = hostSlot ? _hostProfile() : _guestProfile();
    final hasPlayer = merged != null;
    final pid = _playerId(merged);
    final myId = widget.myUserId.trim();
    final isYou = hasPlayer && pid.isNotEmpty && _sameChessUserId(pid, myId);

    if (hasPlayer && !isYou) {
      final uidInt = _profileIntFromChessUserId(pid);
      if (uidInt != null) {
        return Consumer(
          builder: (context, ref, _) {
            final asyncProfile = ref.watch(visitedUserProfileProvider(uidInt));
            return asyncProfile.when(
              data: (user) => _playerAvatarColumn(
                merged: user != null
                    ? _enrichPlayerFromUserData(merged, user)
                    : merged,
                hasPlayer: true,
                isYou: false,
                hostSlot: hostSlot,
                loadingProfile: false,
              ),
              loading: () => _playerAvatarColumn(
                merged: merged,
                hasPlayer: true,
                isYou: false,
                hostSlot: hostSlot,
                loadingProfile: _avatarFromMap(merged) == null,
              ),
              error: (_, __) => _playerAvatarColumn(
                merged: merged,
                hasPlayer: true,
                isYou: false,
                hostSlot: hostSlot,
                loadingProfile: false,
              ),
            );
          },
        );
      }
    }

    return _playerAvatarColumn(
      merged: merged,
      hasPlayer: hasPlayer,
      isYou: isYou,
      hostSlot: hostSlot,
      loadingProfile: false,
    );
  }

  Widget _playerAvatarColumn({
    required Map<String, dynamic>? merged,
    required bool hasPlayer,
    required bool isYou,
    required bool hostSlot,
    required bool loadingProfile,
  }) {
    final String displayName = hasPlayer ? _nameFromMap(merged) : 'Waiting...';
    final String? displayImage = hasPlayer ? _avatarFromMap(merged) : null;

    final bool isJoined = hasPlayer;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: ScreenSize.height / 6,
              width: ScreenSize.height / 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isJoined
                      ? Colors.green.withValues(alpha: 0.4)
                      : Colors.white30,
                  width: 2,
                ),
              ),
            ),
            Container(
              height: ScreenSize.height / 7.5,
              width: ScreenSize.height / 7.5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isJoined ? Colors.green : Colors.white38,
                  width: 3,
                ),
                image:
                    (displayImage != null &&
                        displayImage.isNotEmpty &&
                        !loadingProfile)
                    ? DecorationImage(
                        image: displayImage.startsWith('http')
                            ? NetworkImage(displayImage) as ImageProvider
                            : AssetImage(displayImage),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child:
                  (displayImage == null ||
                      displayImage.isEmpty ||
                      loadingProfile)
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        if (!loadingProfile)
                          const Icon(
                            Icons.person,
                            color: Colors.white24,
                            size: 45,
                          ),
                        if (loadingProfile)
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColor.white.withValues(alpha: 0.85),
                            ),
                          ),
                      ],
                    )
                  : null,
            ),
            if (isJoined)
              Positioned(
                bottom: 5,
                right: 5,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (isYou)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const AppText(
                'You',
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        AppText(
          loadingProfile ? '…' : displayName,
          fontSize: 16,
          color: Colors.white,
          fontWeight: isJoined ? FontWeight.bold : FontWeight.normal,
          maxLines: 2,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        AppText(
          hostSlot ? 'Host (created)' : 'Guest',
          fontSize: 11,
          color: AppColor.white.withValues(alpha: 0.65),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
