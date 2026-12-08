import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/features/game/ludo_game/helper/app_exception.dart';
import 'package:grandMastii/features/game/ludo_game/helper/ludo_wallet_guard.dart';
import 'package:grandMastii/features/game/ludo_game/repo/create_join_repo.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';

/// Parses `room_code` from Ludo REST responses (shape varies by backend).
String? extractLudoRoomCodeFromApiData(dynamic data) {
  if (data == null) return null;

  String? fromMap(Map<dynamic, dynamic> map) {
    final direct = map['room_code'] ?? map['roomCode'];
    if (direct != null) {
      final s = direct.toString().trim();
      if (s.isNotEmpty) return s;
    }
    final game = map['game'];
    if (game is Map) {
      final gc = game['room_code'] ?? game['roomCode'];
      if (gc != null) {
        final s = gc.toString().trim();
        if (s.isNotEmpty) return s;
      }
    }
    final nested = map['data'];
    if (nested is Map) {
      return fromMap(nested);
    }
    return null;
  }

  if (data is Map) {
    return fromMap(data);
  }
  return null;
}

String ludoApiErrorMessage(Object error) {
  if (error is AppException) {
    return _messageFromMaybeJson(error.message ?? error.toString());
  }
  return _messageFromMaybeJson(error.toString());
}

String _messageFromMaybeJson(String raw) {
  var text = raw.trim();
  text = text.replaceFirst(
    RegExp(
      r'^(Resource Not Found:|Error During Communication:|Invalid Request:|Unauthorised:)\s*',
    ),
    '',
  );
  final jsonStart = text.indexOf('{');
  if (jsonStart >= 0) {
    try {
      final decoded = jsonDecode(text.substring(jsonStart));
      if (decoded is Map) {
        final msg = decoded['message'] ?? decoded['msg'];
        if (msg != null) {
          final parsed = msg.toString().trim();
          if (parsed.isNotEmpty) return parsed;
        }
      }
    } catch (_) {}
  }
  return text.isNotEmpty ? text : 'Could not join Ludo room.';
}

String? ludoNestedFailureMessage(dynamic data) {
  if (data is! Map) return null;
  final success = data['success'] ?? data['status'];
  if (success == null) return null;
  final failed = success == false ||
      success == 0 ||
      (success is String &&
          (success.toLowerCase() == 'false' ||
              success.toLowerCase() == 'failed' ||
              success.toLowerCase() == 'error'));
  if (!failed) return null;
  final msg = data['message'] ?? data['msg'];
  if (msg == null) return 'Could not join Ludo room.';
  final text = msg.toString().trim();
  return text.isEmpty ? 'Could not join Ludo room.' : text;
}

/// Voice party: create Ludo room on REST.
Future<LudoRoomApiResult> voicePartyLudoCreateRoomApi({
  required int userId,
  int betAmount = 0,
}) async {
  final walletBlock = await LudoWalletGuard.blockReasonIfCannotAfford(
    userId: userId,
    betAmount: betAmount,
  );
  if (walletBlock != null) {
    return LudoRoomApiResult(errorMessage: walletBlock);
  }

  final repo = CreateJoinRepo();
  try {
    final res = await repo.createRoomApi({
      'userId': userId,
      'bet_amount': betAmount,
    });
    if (!res.isSuccess) {
      return LudoRoomApiResult(
        errorMessage: res.message.trim().isEmpty
            ? 'Could not create Ludo room.'
            : res.message,
      );
    }
    final nestedError = ludoNestedFailureMessage(res.data);
    if (nestedError != null) {
      return LudoRoomApiResult(errorMessage: nestedError);
    }
    final code = extractLudoRoomCodeFromApiData(res.data);
    if (code == null || code.isEmpty) {
      return const LudoRoomApiResult(
        errorMessage: 'Invalid room code from server',
      );
    }
    return LudoRoomApiResult(roomCode: code);
  } catch (e) {
    return LudoRoomApiResult(errorMessage: ludoApiErrorMessage(e));
  }
}

/// Voice party: join Ludo room on REST.
Future<LudoRoomApiResult> voicePartyLudoJoinRoomApi({
  required int userId,
  required String roomCode,
  int knownBetAmount = 0,
}) async {
  final code = roomCode.trim();
  if (code.isEmpty) {
    return const LudoRoomApiResult(errorMessage: 'Invalid room code');
  }

  if (knownBetAmount > 0) {
    final preBlock = await LudoWalletGuard.blockReasonIfCannotAfford(
      userId: userId,
      betAmount: knownBetAmount,
    );
    if (preBlock != null) {
      return LudoRoomApiResult(errorMessage: preBlock);
    }
  }

  final repo = CreateJoinRepo();
  try {
    final res = await repo.joinRoomApi({
      'room_code': code,
      'userId': userId,
    });
    if (!res.isSuccess) {
      return LudoRoomApiResult(
        errorMessage: res.message.trim().isEmpty
            ? 'Could not join Ludo room.'
            : res.message,
      );
    }

    final nestedError = ludoNestedFailureMessage(res.data);
    if (nestedError != null) {
      return LudoRoomApiResult(errorMessage: nestedError);
    }

    final betAmount = () {
      final fromApi = LudoWalletGuard.extractBetAmountFromApiData(res.data);
      return fromApi > 0 ? fromApi : knownBetAmount;
    }();
    if (betAmount > 0) {
      final postBlock = await LudoWalletGuard.blockReasonIfCannotAfford(
        userId: userId,
        betAmount: betAmount,
      );
      if (postBlock != null) {
        return LudoRoomApiResult(errorMessage: postBlock);
      }
    }

    final resolved = extractLudoRoomCodeFromApiData(res.data) ?? code;
    return LudoRoomApiResult(roomCode: resolved);
  } catch (e) {
    return LudoRoomApiResult(errorMessage: ludoApiErrorMessage(e));
  }
}

/// Updates local party state and broadcasts so everyone in the voice room gets inline Ludo.
void syncVoicePartyLudoGameToRoom({
  required WidgetRef ref,
  required List<int> userIds,
  required Map<String, dynamic> gameData,
}) {
  final roomId = ref.read(roomSocketProvider).currentRoomId ?? 0;
  final uid = ref.read(roomSocketProvider).currentUserId ?? 0;
  if (roomId <= 0 || uid <= 0) return;
  ref.read(roomSocketProvider.notifier).setRoomGameStatus(
        roomId: roomId,
        userIds: userIds,
        gameData: gameData,
      );
  ApiClient.instance.emitRoomUpdateGameStatus(
    roomId: roomId,
    userId: uid,
    gameData: gameData,
  );
}
