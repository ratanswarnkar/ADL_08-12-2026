import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:provider/provider.dart' as prov;

import '../ludo_game/constant/enum/enum.dart';
import '../ludo_game/online/provider/online_game_provider.dart';
import '../ludo_game/online/provider/online_lobby_provider.dart';
import '../../voice_party/providers/room_socket_provider.dart';

/// Group chat message `type` for ludo lobby broadcast from voice room host.
const String kLudoInviteGroupChatType = 'ludo_invite';

bool isVoiceRoomLudoGame(Map<String, dynamic>? gameData) {
  if (gameData == null || gameData.isEmpty) return false;
  final type =
      (gameData['type'] ?? gameData['gameType'] ?? gameData['game_type'] ?? '')
          .toString()
          .toLowerCase();
  return type == 'ludo';
}

String? ludoRoomCodeFromGameData(Map<String, dynamic>? gameData) {
  if (gameData == null) return null;
  final code = (gameData['roomCode'] ??
          gameData['roomId'] ??
          gameData['ludo_room_id'] ??
          '')
      .toString()
      .trim();
  return code.isEmpty ? null : code;
}

bool isActiveVoiceRoomLudoSession({
  required RoomSocketState roomState,
  OnlineGameProvider? ludoGame,
}) {
  final gameData = roomState.roomGameData;
  final code =
      ludoRoomCodeFromGameData(gameData) ??
      (ludoGame != null && ludoGame.roomCode.isNotEmpty
          ? ludoGame.roomCode
          : null);
  if (code == null || code.isEmpty) return false;

  if (ludoGame != null && ludoGame.state != OnlineProviderState.idle) {
    return true;
  }
  if (ludoGame?.isGameStarted == true) return true;
  return isVoiceRoomLudoGame(gameData);
}

/// Clears voice-room Ludo UI and local provider state.
Future<void> clearVoiceRoomLudoSession({
  required WidgetRef ref,
  OnlineGameProvider? ludoGame,
}) async {
  final roomState = ref.read(roomSocketProvider);
  final voiceRoomId = roomState.currentRoomId ?? 0;
  final userId = roomState.currentUserId ?? 0;
  final ludoCode = ludoRoomCodeFromGameData(roomState.roomGameData) ??
      (ludoGame != null && ludoGame.roomCode.isNotEmpty
          ? ludoGame.roomCode
          : null);

  ludoGame?.leaveRoomForVoicePartyExit(
    userId > 0 ? userId.toString() : null,
    roomCodeOverride: ludoCode,
  );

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

/// Leave Ludo lobby/game when exiting the voice room.
Future<void> handleVoiceRoomLudoOnExit({
  required WidgetRef ref,
  OnlineGameProvider? ludoGame,
}) async {
  final roomState = ref.read(roomSocketProvider);
  if (!isActiveVoiceRoomLudoSession(
    roomState: roomState,
    ludoGame: ludoGame,
  )) {
    return;
  }
  await clearVoiceRoomLudoSession(ref: ref, ludoGame: ludoGame);
}

/// Same backend + socket path as standalone Ludo ([OnlineLobbyProvider.proceed]),
/// then mirrors room state into the voice party so everyone sees the inline panel.
Future<bool> startVoiceRoomLudoSession({
  required BuildContext context,
  required WidgetRef ref,
  required String type,
  required String userId,
  required String userName,
  String? roomCode,
  int betAmount = 0,
  bool sendChatInvite = true,
}) async {
  if (!context.mounted || userId.trim().isEmpty) return false;

  final game = prov.Provider.of<OnlineGameProvider>(context, listen: false);
  final lobby = prov.Provider.of<OnlineLobbyProvider>(context, listen: false);

  await lobby.proceed(
    type: type,
    gameProvider: game,
    userId: userId,
    amount: betAmount.toString(),
    roomCode: roomCode?.trim(),
    onSuccess: () {},
  );

  if (!context.mounted) return false;
  if (lobby.errorMsg != null && lobby.errorMsg!.isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lobby.errorMsg!),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return false;
  }

  final resolvedCode = game.roomCode.isNotEmpty
      ? game.roomCode
      : (lobby.apiRoomCode ?? '').trim();
  if (resolvedCode.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not get Ludo room code from server.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    return false;
  }

  await _broadcastLudoInVoiceRoom(
    ref: ref,
    userId: userId,
    userName: userName,
    ludoRoomCode: resolvedCode,
    sendChatInvite: sendChatInvite && type == 'create',
  );

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          type == 'create'
              ? 'Ludo room created — code $resolvedCode'
              : 'Joined Ludo room $resolvedCode',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  return true;
}

Future<void> joinVoiceRoomLudoWithCode({
  required BuildContext context,
  required WidgetRef ref,
  required String roomCode,
  required String userId,
  required String userName,
  int knownBetAmount = 0,
  void Function(bool busy)? setBusy,
}) async {
  final code = roomCode.trim();
  if (code.isEmpty) return;

  setBusy?.call(true);
  try {
    await startVoiceRoomLudoSession(
      context: context,
      ref: ref,
      type: 'join',
      userId: userId,
      userName: userName,
      roomCode: code,
      betAmount: knownBetAmount,
      sendChatInvite: false,
    );
  } finally {
    setBusy?.call(false);
  }
}

Future<void> _broadcastLudoInVoiceRoom({
  required WidgetRef ref,
  required String userId,
  required String userName,
  required String ludoRoomCode,
  required bool sendChatInvite,
}) async {
  final roomSocket = ref.read(roomSocketProvider.notifier);
  final voiceRoomId =
      int.tryParse(ref.read(roomSocketProvider).currentRoomId.toString()) ?? 0;
  final uidInt = int.tryParse(userId.trim()) ?? 0;

  if (sendChatInvite) {
    final displayName = userName.trim().isEmpty ? 'Host' : userName.trim();
    await roomSocket.sendChatMessage(
      '🎲 $displayName started a Ludo match. Room code: $ludoRoomCode — Tap Join to play!',
      type: kLudoInviteGroupChatType,
      customMessage: jsonEncode({
        'ludo_room_id': ludoRoomCode,
        'kind': 'voice_room_ludo_invite',
      }),
    );
  }

  if (voiceRoomId <= 0) return;

  roomSocket.setRoomGameStatus(
    roomId: voiceRoomId,
    userIds: uidInt > 0 ? [uidInt] : [],
    gameData: {
      'type': 'ludo',
      'roomCode': ludoRoomCode,
      'hostId': userId,
    },
  );
}
