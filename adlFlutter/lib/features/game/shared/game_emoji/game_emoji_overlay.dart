import 'package:flutter/material.dart';

import 'game_emoji_controller.dart';
import 'game_emoji_ids.dart';
import 'game_emoji_position_registry.dart';
import 'game_emoji_pop_on_spot.dart';
import 'game_emoji_throw_animation.dart';

/// Full-screen fly overlay — register anchors with [GameEmojiAnchor] on player tiles.
class GameEmojiOverlay extends StatefulWidget {
  const GameEmojiOverlay({super.key});

  @override
  State<GameEmojiOverlay> createState() => _GameEmojiOverlayState();
}

class _GameEmojiOverlayState extends State<GameEmojiOverlay> {
  final _controller = GameEmojiController.instance;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Offset? _toOverlayLocal(BuildContext context, Offset? global) {
    if (global == null) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return global;
    return box.globalToLocal(global);
  }

  Offset? _resolvePoint(BuildContext context, String playerId) {
    final registry = GameEmojiPositionRegistry.instance;
    final global = registry.globalCenterFor(playerId);
    if (global == null) return null;
    return _toOverlayLocal(context, global);
  }

  @override
  Widget build(BuildContext context) {
    final flight = _controller.activeFlight;
    if (flight == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (size.isEmpty) return const SizedBox.shrink();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() {});
        });

        final isSelf = GameEmojiIds.matches(flight.senderId, flight.receiverId);
        final start = _resolvePoint(context, flight.senderId);
        final end = isSelf
            ? start
            : _resolvePoint(context, flight.receiverId);

        if (start == null || (!isSelf && end == null)) {
          return const SizedBox.shrink();
        }

        return IgnorePointer(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (isSelf)
                GameEmojiPopOnSpot(
                  emojiUrl: flight.emojiUrl,
                  center: start!,
                  onComplete: _controller.clearFlight,
                )
              else
                GameEmojiThrowAnimation(
                  key: ValueKey(
                    '${flight.senderId}_${flight.receiverId}_${flight.emojiUrl}_${flight.createdAt?.millisecondsSinceEpoch ?? 0}',
                  ),
                  emojiUrl: flight.emojiUrl,
                  start: start!,
                  end: end!,
                  onComplete: _controller.clearFlight,
                ),
            ],
          ),
        );
      },
    );
  }
}
