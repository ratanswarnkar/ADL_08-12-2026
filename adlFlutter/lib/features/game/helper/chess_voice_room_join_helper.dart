import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/features/game/services/game_services.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';

import '../view/chess_room_joined_parser.dart';

/// Group chat message `type` for chess lobby broadcast from voice room host.
const String kChessInviteGroupChatType = 'chess_invite';

bool isVoiceRoomChessGame(Map<String, dynamic>? gameData) {
  if (gameData == null || gameData.isEmpty) return false;
  final type =
      (gameData['type'] ?? gameData['gameType'] ?? gameData['game_type'] ?? '')
          .toString()
          .toLowerCase();
  if (type == 'ludo') return false;
  final chessRoomId = (gameData['chessRoomId'] ?? gameData['roomId'] ?? '')
      .toString()
      .trim();
  return chessRoomId.isNotEmpty || type == 'chess';
}

String? chessRoomIdFromGameData(Map<String, dynamic>? gameData) {
  if (gameData == null) return null;
  final id = (gameData['chessRoomId'] ?? gameData['roomId'] ?? '')
      .toString()
      .trim();
  return id.isEmpty ? null : id;
}

bool _isRealChessPlayerId(String id) {
  final s = id.trim();
  return s.isNotEmpty && !s.startsWith('opponent_waiting');
}

Set<String> _collectChessPlayerIds({
  RoomSocketState? roomState,
  Map<String, dynamic>? gameData,
  GameController? gameController,
}) {
  final ids = <String>{};
  if (roomState != null) {
    for (final id in roomState.roomGameUserIds) {
      final s = id.toString().trim();
      if (_isRealChessPlayerId(s)) ids.add(s);
    }
  }
  void addFromPlayers(dynamic raw) {
    if (raw is! List) return;
    for (final p in raw) {
      if (p is! Map) continue;
      final s = p['userId']?.toString().trim() ?? '';
      if (_isRealChessPlayerId(s)) ids.add(s);
    }
  }

  addFromPlayers(gameData?['players']);
  addFromPlayers(gameController?.liveGameData?['playerData']);
  return ids;
}

/// True when two players are in an in-progress chess match (not just a waiting lobby).
bool isActiveVoiceRoomChessMatch({
  required RoomSocketState roomState,
  GameController? gameController,
}) {
  final gameData = roomState.roomGameData;
  final hasChess =
      isVoiceRoomChessGame(gameData) || (gameController?.isSocketOnline ?? false);
  if (!hasChess) return false;

  final playerIds = _collectChessPlayerIds(
    roomState: roomState,
    gameData: gameData,
    gameController: gameController,
  );
  if (playerIds.length < 2) return false;

  final turnId = (gameData?['turnPlayerId'] ??
          gameController?.liveGameData?['turnPlayerId'] ??
          '')
      .toString()
      .trim();
  if (turnId.isNotEmpty) return true;

  final board = gameData?['board'];
  if (board is List && board.isNotEmpty) return true;

  if (gameController?.isSocketOnline == true &&
      gameController?.liveGameData != null) {
    return true;
  }

  return false;
}

String? resolveChessOpponentUserId({
  required RoomSocketState roomState,
  GameController? gameController,
  required String myUserId,
}) {
  final my = myUserId.trim();
  if (my.isEmpty) return null;
  final ids = _collectChessPlayerIds(
    roomState: roomState,
    gameData: roomState.roomGameData,
    gameController: gameController,
  )..remove(my);
  if (ids.isEmpty) return null;
  return ids.first;
}

/// Clears local chess UI and voice-room game status (no match forfeit).
Future<void> clearVoiceRoomChessSession({
  required WidgetRef ref,
  GameController? gameController,
  bool emitChessLeave = true,
}) async {
  final roomState = ref.read(roomSocketProvider);
  final gameData = roomState.roomGameData;
  final voiceRoomId = roomState.currentRoomId ?? 0;
  final userId = roomState.currentUserId ?? 0;

  var chessRoomId = chessRoomIdFromGameData(gameData);
  if ((chessRoomId == null || chessRoomId.isEmpty) &&
      gameController?.isSocketOnline == true) {
    chessRoomId = gameController?.gameRoomId;
  }

  if (emitChessLeave &&
      chessRoomId != null &&
      chessRoomId.isNotEmpty &&
      userId > 0) {
    ApiClient.instance.emitChessLeaveRoom(
      roomId: chessRoomId,
      userId: userId.toString(),
    );
  }

  gameController?.clearSocketChessSession(keepGameOverListener: true);

  if (voiceRoomId > 0) {
    ref.read(roomSocketProvider.notifier).clearRoomGameStatus();
    if (userId > 0) {
      ApiClient.instance.emitRoomUpdateGameStatus(
        roomId: voiceRoomId,
        userId: userId,
        gameData: null,
      );
    }
  }
}

/// On voice-room exit: forfeit active match (opponent wins) or only clear lobby state.
Future<void> handleVoiceRoomChessOnExit({
  required WidgetRef ref,
  GameController? gameController,
}) async {
  final roomState = ref.read(roomSocketProvider);
  final myId = (roomState.currentUserId ?? 0).toString();
  final voiceRoomCode = roomState.roomState.room?.roomCode;

  if (isActiveVoiceRoomChessMatch(
    roomState: roomState,
    gameController: gameController,
  )) {
    var chessRoomId = chessRoomIdFromGameData(roomState.roomGameData);
    if ((chessRoomId == null || chessRoomId.isEmpty) &&
        gameController?.isSocketOnline == true) {
      chessRoomId = gameController?.gameRoomId;
    }
    final winnerId = resolveChessOpponentUserId(
      roomState: roomState,
      gameController: gameController,
      myUserId: myId,
    );

    if (chessRoomId != null &&
        chessRoomId.isNotEmpty &&
        winnerId != null &&
        myId.isNotEmpty) {
      final api = ApiClient.instance;
      final voiceRoomId = roomState.currentRoomId;
      api.emitChessGameOver(
        roomId: chessRoomId,
        winnerId: winnerId,
        loserId: myId,
        roomCode: voiceRoomCode,
        voiceRoomId: voiceRoomId,
        reason: 'opponent_left_voice_room',
      );
      api.emitChessResign(roomId: chessRoomId, userId: myId);
      api.emitChessLeaveRoom(roomId: chessRoomId, userId: myId);
    }

    await clearVoiceRoomChessSession(
      ref: ref,
      gameController: gameController,
      emitChessLeave: false,
    );
    return;
  }

  await clearVoiceRoomChessSession(
    ref: ref,
    gameController: gameController,
    emitChessLeave: true,
  );
}

/// Join an online chess match using the [roomCode] shared in voice room chat.
/// Matches [joinByRoomId] / [roomJoined] flow used by the game button "Join with code".
Future<void> joinVoiceRoomChessWithCode({
  required WidgetRef ref,
  required BuildContext context,
  required String roomCode,
  void Function(bool busy)? setBusy,
}) async {
  final code = roomCode.trim();
  if (code.isEmpty) return;

  final localUser = ref.read(localUserProvider).asData?.value;
  final userId = localUser?.id.toString() ?? '';
  final userName = localUser?.name ?? 'Player';
  final userImage = localUser?.avatarUrl;

  if (userId.isEmpty || !context.mounted) return;

  final api = ApiClient.instance;
  setBusy?.call(true);

  api.onChessRoomJoined((data) {
    if (!context.mounted) return;
    final flat = flattenChessRoomJoinedPayload(data);
    if (flat.isEmpty) return;

    final rid = flat['roomId']?.toString().trim() ?? '';
    final resolvedRoomId = rid.isNotEmpty ? rid : code;
    final turnPlayerId = flat['turnPlayerId']?.toString();
    final plist = flat['players'];
    final players = plist is List
        ? List<Map<String, dynamic>>.from(
            plist.map(
              (p) =>
                  p is Map ? Map<String, dynamic>.from(p) : <String, dynamic>{},
            ),
          )
        : <Map<String, dynamic>>[];
    final isMyTurn =
        turnPlayerId != null && turnPlayerId.toString().trim() == userId.trim();
    bool? initialWTurn;
    final iw = flat['isWhiteTurn'];
    if (iw is bool) {
      initialWTurn = iw;
    } else if (iw is num) {
      initialWTurn = iw != 0;
    }

    api.offChessRoomJoined();
    setBusy?.call(false);
    if (!context.mounted) return;

    final roomIdInt = ref.read(roomSocketProvider).currentRoomId ?? 0;
    final myUserIdInt = int.tryParse(userId.trim()) ?? 0;
    final userIds = players
        .map((e) => int.tryParse(e['userId']?.toString() ?? ''))
        .whereType<int>()
        .toList();
    ref.read(roomSocketProvider.notifier).setRoomGameStatus(
      roomId: roomIdInt,
      userIds: userIds,
      gameData: {
        'chessRoomId': resolvedRoomId,
        'turnPlayerId': turnPlayerId,
        'isWhiteTurn': initialWTurn ?? true,
        'players': players,
        'isMyTurn': isMyTurn,
        'myUserId': userId,
        'myName': userName,
        'myImage': userImage,
      },
    );
    if (roomIdInt > 0) {
      api.emitRoomUpdateGameStatus(
        roomId: roomIdInt,
        userId: myUserIdInt,
        gameData: {
          'chessRoomId': resolvedRoomId,
          'turnPlayerId': turnPlayerId,
          'isWhiteTurn': initialWTurn ?? true,
          'players': players,
          'isMyTurn': isMyTurn,
          'myUserId': userId,
          'myName': userName,
          'myImage': userImage,
        },
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chess game enabled in room view.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  });

  try {
    await api.emitChessJoinByRoomId(
      userId: userId,
      name: userName,
      roomId: code,
    );
  } catch (_) {
    api.offChessRoomJoined();
    setBusy?.call(false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to join chess game. Check the room code.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
