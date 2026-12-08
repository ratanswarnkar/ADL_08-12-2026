import 'package:flutter/material.dart';

import 'game_emoji_position_registry.dart';

/// Registers [playerId] for fly animation start/end (wrap avatar or player card).
class GameEmojiAnchor extends StatefulWidget {
  const GameEmojiAnchor({
    super.key,
    required this.playerId,
    required this.child,
  });

  final String playerId;
  final Widget child;

  @override
  State<GameEmojiAnchor> createState() => _GameEmojiAnchorState();
}

class _GameEmojiAnchorState extends State<GameEmojiAnchor> {
  final GlobalKey _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    GameEmojiPositionRegistry.instance.register(widget.playerId, _key);
  }

  @override
  void didUpdateWidget(GameEmojiAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playerId != widget.playerId) {
      GameEmojiPositionRegistry.instance.unregister(oldWidget.playerId, _key);
      GameEmojiPositionRegistry.instance.register(widget.playerId, _key);
    }
  }

  @override
  void dispose() {
    GameEmojiPositionRegistry.instance.unregister(widget.playerId, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
