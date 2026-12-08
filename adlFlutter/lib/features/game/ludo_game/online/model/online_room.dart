import 'package:grandMastii/features/game/ludo_game/online/model/socket_events.dart';

import '../../constant/model/player.dart';

enum RoomStatus { waiting, playing, finished, closed }

class OnlineRoom {
  final String roomCode;
  final String hostSocketId;
  final String? myUserId;
  final List<Player> players;
  final RoomStatus status;
  final int maxPlayers;
  final int currentPlayerIndex;

  const OnlineRoom({
    required this.roomCode,
    required this.hostSocketId,
    required this.players,
    this.status = RoomStatus.waiting,
    this.maxPlayers = 4,
    this.currentPlayerIndex = 0,
    this.myUserId,
  });

  // ════════════════════════════════════════════════════════════
  // GETTERS
  // ════════════════════════════════════════════════════════════
  bool get isClosed => status == RoomStatus.closed;
  bool get isFull => players.length >= maxPlayers;

  /// Start should be available as soon as minimum 2 players have joined.
  /// (Current lobby flow does not use an explicit ready toggle.)
  bool get canStart => players.length >= 2;

  int get readyCount => nonHostPlayers.where((p) => p.isReady).length;

  // ── NEW: total non-host players ─────────────────────────────
  int get nonHostCount => nonHostPlayers.length;

  // ── NEW: non-host players list ──────────────────────────────
  List<Player> get nonHostPlayers => players.where((p) => !p.isHost).toList();

  // ── NEW: sirf host player ───────────────────────────────────
  Player? get hostPlayer => players.where((p) => p.isHost).firstOrNull;

  // ── NEW: local player (myUserId ya isLocalPlayer se) ────────
  Player? get localPlayer => players.where((p) => p.isLocalPlayer).firstOrNull;

  // ── NEW: kya sare non-host ready hain ───────────────────────
  bool get allNonHostReady =>
      nonHostPlayers.isNotEmpty && nonHostPlayers.every((p) => p.isReady);

  bool get isGameStarted =>
      status == RoomStatus.playing || status == RoomStatus.finished;

  Player? get currentPlayer =>
      players.isNotEmpty ? players[currentPlayerIndex] : null;

  // ════════════════════════════════════════════════════════════
  // SERIALIZATION — SocketPayloadKeys use karo
  // ════════════════════════════════════════════════════════════

  factory OnlineRoom.fromMap(
    Map<String, dynamic> map, {
    required String mySocketId,
    required String myUserId,
  }) {
    int toInt(dynamic v, [int fallback = 0]) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }
    final hostSocketId =
        map[SocketPayloadKeys.hostSocketId]?.toString() ??
        map['host_socket_id']?.toString() ??
        '';
    var rawStatus =
        (map[SocketPayloadKeys.status] ??
                map['status'] ??
                map['game_status'] ??
                'waiting')
            .toString()
            .trim()
            .toLowerCase();
    final playersRaw =
        (map[SocketPayloadKeys.players] as List?) ??
        (map['player_list'] as List?) ??
        (map['participants'] as List?) ??
        (map['members'] as List?) ??
        (map['users'] as List?) ??
        const [];

    final playersList = playersRaw
        .map(
          (p) => Player.fromMap(
            p as Map<String, dynamic>,
            mySocketId: mySocketId,
            hostSocketId: hostSocketId,
            myUserId: myUserId,
          ),
        )
        .toList();
    // Trust server status only — partial room updates often omit players briefly
    // during join; inferring "closed" from an empty list caused false positives.

    return OnlineRoom(
      roomCode:
          map[SocketPayloadKeys.roomCode]?.toString() ??
          map['room_code']?.toString() ??
          '',
      hostSocketId: hostSocketId,
      players: playersList,
      myUserId: myUserId,
      status: RoomStatus.values.firstWhere(
        (e) => e.name == rawStatus,
        orElse: () => RoomStatus.waiting,
      ),
      maxPlayers:
          toInt(
            map[SocketPayloadKeys.maxPlayers] ?? map['max_players'],
            4,
          ),
      currentPlayerIndex: toInt(
        map[SocketPayloadKeys.currentPlayerIndex] ?? map['current_player_index'],
      ),
    );
  }

  Map<String, dynamic> toMap() => {
    SocketPayloadKeys.roomCode: roomCode,
    SocketPayloadKeys.hostSocketId: hostSocketId,
    SocketPayloadKeys.players: players.map((p) => p.toMap()).toList(),
    SocketPayloadKeys.status: status.name,
    SocketPayloadKeys.maxPlayers: maxPlayers,
    SocketPayloadKeys.currentPlayerIndex: currentPlayerIndex,
  };

  OnlineRoom copyWith({
    String? roomCode,
    String? hostSocketId,
    String? myUserId,
    List<Player>? players,
    RoomStatus? status,
    int? maxPlayers,
    int? currentPlayerIndex,
  }) {
    return OnlineRoom(
      roomCode: roomCode ?? this.roomCode,
      hostSocketId: hostSocketId ?? this.hostSocketId,
      myUserId: myUserId ?? this.myUserId,
      players: players ?? this.players,
      status: status ?? this.status,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
    );
  }

  @override
  String toString() =>
      'OnlineRoom($roomCode | ${players.length}/$maxPlayers | '
      'canStart:$canStart | ready:$readyCount/$nonHostCount)';
}
