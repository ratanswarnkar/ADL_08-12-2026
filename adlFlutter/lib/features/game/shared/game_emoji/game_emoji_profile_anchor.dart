import 'package:flutter/material.dart';

import 'game_emoji_ids.dart';
import 'game_emoji_position_registry.dart';

/// Registers a fixed-size game profile avatar for fly animations (not FAB / icons).
class GameEmojiProfileAnchor extends StatefulWidget {
  const GameEmojiProfileAnchor({
    super.key,
    required this.playerId,
    this.alternateIds = const [],
    required this.size,
    required this.child,
  });

  final String playerId;
  final List<String> alternateIds;
  final double size;
  final Widget child;

  @override
  State<GameEmojiProfileAnchor> createState() => _GameEmojiProfileAnchorState();
}

class _GameEmojiProfileAnchorState extends State<GameEmojiProfileAnchor> {
  final GlobalKey _key = GlobalKey();

  List<String> get _allIds {
    final ids = <String>[widget.playerId, ...widget.alternateIds];
    return ids;
  }

  void _register() {
    GameEmojiPositionRegistry.instance.registerAliases(_key, _allIds);
  }

  void _unregister() {
    GameEmojiPositionRegistry.instance.unregisterAliases(_key, _allIds);
  }

  @override
  void initState() {
    super.initState();
    _register();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _register();
        GameEmojiPositionRegistry.instance.notifyLayoutChanged();
      }
    });
  }

  @override
  void didUpdateWidget(GameEmojiProfileAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playerId != widget.playerId ||
        oldWidget.size != widget.size) {
      _unregister();
      _register();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) GameEmojiPositionRegistry.instance.notifyLayoutChanged();
      });
    }
  }

  @override
  void dispose() {
    _unregister();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _key,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Center(child: widget.child),
      ),
    );
  }
}
