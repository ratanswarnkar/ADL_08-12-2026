import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'game_emoji_ids.dart';
import 'game_emoji_models.dart';
import 'game_emoji_position_registry.dart';
import 'game_emoji_socket.dart';

/// In-game emoji flights (Ludo / Chess). Not used for live / PK / voice party gifts.
class GameEmojiController extends ChangeNotifier {
  GameEmojiController._();
  static final GameEmojiController instance = GameEmojiController._();

  GameEmojiFlight? _activeFlight;
  GameEmojiFlight? get activeFlight => _activeFlight;

  String? _gameId;
  String? _myUserId;

  String? get myUserId => _myUserId;

  void bindSession({required String gameId, required String myUserId}) {
    final gid = gameId.trim();
    final me = GameEmojiIds.normalize(myUserId) ?? myUserId.trim();
    if (gid.isEmpty || me.isEmpty) return;
    if (_gameId == gid && _myUserId == me) return;
    _gameId = gid;
    _myUserId = me;
    GameEmojiSocket.instance.attach(
      gameId: gid,
      onReceive: _onReceive,
    );
  }

  void unbindSession() {
    _gameId = null;
    _myUserId = null;
    _activeFlight = null;
    GameEmojiSocket.instance.detach();
    GameEmojiPositionRegistry.instance.clear();
    notifyListeners();
  }

  void sendEmoji({
    required String receiverId,
    required String emojiUrl,
  }) {
    final gid = _gameId;
    final me = _myUserId;
    if (gid == null || me == null) return;
    final target = GameEmojiIds.normalize(receiverId) ?? receiverId.trim();
    final url = emojiUrl.trim();
    if (target.isEmpty || url.isEmpty) return;

    GameEmojiSocket.instance.send(
      gameId: gid,
      senderId: me,
      receiverId: target,
      emojiUrl: url,
    );
    playFlight(
      GameEmojiFlight(
        gameId: gid,
        senderId: me,
        receiverId: target,
        emojiUrl: url,
      ),
    );
  }

  void _onReceive(Map<String, dynamic> map) {
    final flight = GameEmojiFlight.fromMap(map);
    if (flight.emojiUrl.isEmpty) return;
    if (flight.senderId.isEmpty || flight.receiverId.isEmpty) return;
    debugPrint('🎮 [GameEmoji] received ${flight.senderId} → ${flight.receiverId}');
    playFlight(flight);
  }

  void playFlight(GameEmojiFlight flight) {
    if (flight.expireAt != null && DateTime.now().isAfter(flight.expireAt!)) {
      return;
    }
    _activeFlight = GameEmojiFlight(
      gameId: flight.gameId,
      senderId: GameEmojiIds.normalize(flight.senderId) ?? flight.senderId,
      receiverId:
          GameEmojiIds.normalize(flight.receiverId) ?? flight.receiverId,
      emojiUrl: flight.emojiUrl,
      createdAt: flight.createdAt,
      expireAt: flight.expireAt,
    );
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      GameEmojiPositionRegistry.instance.notifyLayoutChanged();
      if (_activeFlight != null) notifyListeners();
    });
  }

  void clearFlight() {
    if (_activeFlight == null) return;
    _activeFlight = null;
    notifyListeners();
  }
}
