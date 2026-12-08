import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';

typedef GameEmojiReceiveHandler = void Function(Map<String, dynamic> data);

/// Socket bridge for `send_game_emoji` / `receive_game_emoji` (Ludo + Chess only).
class GameEmojiSocket {
  GameEmojiSocket._();
  static final GameEmojiSocket instance = GameEmojiSocket._();

  final ApiClient _api = ApiClient.instance;
  GameEmojiReceiveHandler? _handler;
  String? _activeGameId;
  bool _listening = false;

  void attach({
    required String gameId,
    required GameEmojiReceiveHandler onReceive,
  }) {
    final gid = gameId.trim();
    if (gid.isEmpty) return;
    _activeGameId = gid;
    _handler = onReceive;
    if (_listening) return;
    _listening = true;
    _api.socketService.rawSocket?.on(
      ApiConfig.receiveGameEmojiEvent,
      _onRaw,
    );
    debugPrint('🎮 [GameEmoji] listening ${ApiConfig.receiveGameEmojiEvent} gameId=$gid');
  }

  void detach() {
    _handler = null;
    _activeGameId = null;
    if (!_listening) return;
    _listening = false;
    _api.socketService.rawSocket?.off(ApiConfig.receiveGameEmojiEvent);
    debugPrint('🎮 [GameEmoji] listener detached');
  }

  void _onRaw(dynamic data) {
    if (_handler == null) return;
    Map<String, dynamic>? map;
    if (data is Map) {
      map = Map<String, dynamic>.from(data);
    } else if (data is String) {
      return;
    }
    if (map == null) return;

    final gid =
        map['gameId']?.toString() ?? map['game_id']?.toString() ?? '';
    if (_activeGameId != null &&
        _activeGameId!.isNotEmpty &&
        gid.isNotEmpty &&
        gid != _activeGameId) {
      return;
    }
    _handler!(map);
  }

  void send({
    required String gameId,
    required String senderId,
    required String receiverId,
    required String emojiUrl,
  }) {
    final payload = <String, dynamic>{
      'gameId': gameId,
      'senderId': senderId,
      'receiverId': receiverId,
      'emojiUrl': emojiUrl,
    };
    debugPrint('🎮 [GameEmoji] emit ${ApiConfig.sendGameEmojiEvent} $payload');
    _api.socketService.rawSocket?.emit(ApiConfig.sendGameEmojiEvent, payload);
  }
}
