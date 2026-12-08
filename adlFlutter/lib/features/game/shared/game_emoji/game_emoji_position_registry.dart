import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'game_emoji_ids.dart';

/// GlobalKey anchors per player id — sender → receiver fly path (gift-style).
class GameEmojiPositionRegistry extends ChangeNotifier {
  GameEmojiPositionRegistry._();
  static final GameEmojiPositionRegistry instance = GameEmojiPositionRegistry._();

  final Map<String, GlobalKey> _keys = {};

  void notifyLayoutChanged() => notifyListeners();

  void register(String playerId, GlobalKey key) {
    registerAliases(key, [playerId]);
  }

  void registerAliases(GlobalKey key, Iterable<String?> rawIds) {
    for (final raw in rawIds) {
      for (final k in GameEmojiIds.lookupKeys(raw)) {
        _keys[k] = key;
      }
    }
  }

  void unregister(String playerId, GlobalKey key) {
    unregisterAliases(key, [playerId]);
  }

  void unregisterAliases(GlobalKey key, Iterable<String?> rawIds) {
    for (final raw in rawIds) {
      for (final k in GameEmojiIds.lookupKeys(raw)) {
        if (identical(_keys[k], key)) {
          _keys.remove(k);
        }
      }
    }
  }

  Offset? globalCenterFor(String playerId) {
    for (final lookup in GameEmojiIds.lookupKeys(playerId)) {
      final anchor = _keys[lookup];
      if (anchor == null) continue;
      final ctx = anchor.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      return box.localToGlobal(box.size.center(Offset.zero));
    }
    return null;
  }

  /// Waits until both profile anchors are laid out (or timeout).
  Future<({Offset? start, Offset? end})> resolveCenters({
    required String senderId,
    required String receiverId,
    required bool isSelf,
    int maxFrames = 24,
  }) async {
    for (var i = 0; i < maxFrames; i++) {
      final start = globalCenterFor(senderId);
      final end = isSelf ? start : globalCenterFor(receiverId);
      if (start != null && (isSelf || end != null)) {
        return (start: start, end: end);
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    return (
      start: globalCenterFor(senderId),
      end: isSelf
          ? globalCenterFor(senderId)
          : globalCenterFor(receiverId),
    );
  }

  void clear() => _keys.clear();

  void debugDumpRegistered() {
    if (!kDebugMode) return;
    debugPrint('🎮 [GameEmoji] anchors: ${_keys.keys.toList()}');
  }
}
