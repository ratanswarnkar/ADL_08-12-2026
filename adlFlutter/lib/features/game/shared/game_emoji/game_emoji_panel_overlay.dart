import 'package:flutter/material.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_models.dart';

import 'game_emoji_controller.dart';
import 'game_emoji_ids.dart';
import 'game_emoji_pop_on_spot.dart';
import 'game_emoji_position_registry.dart';
import 'game_emoji_throw_animation.dart';

/// In-game-panel overlay (voice room inline Ludo/Chess). Uses profile [GlobalKey] centers only.
class GameEmojiPanelOverlay extends StatefulWidget {
  const GameEmojiPanelOverlay({super.key});

  @override
  State<GameEmojiPanelOverlay> createState() => _GameEmojiPanelOverlayState();
}

class _GameEmojiPanelOverlayState extends State<GameEmojiPanelOverlay> {
  final _controller = GameEmojiController.instance;
  final _registry = GameEmojiPositionRegistry.instance;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onFlight);
    _registry.addListener(_onLayout);
  }

  @override
  void dispose() {
    _controller.removeListener(_onFlight);
    _registry.removeListener(_onLayout);
    super.dispose();
  }

  void _onLayout() {
    if (_controller.activeFlight != null) _scheduleShow();
  }

  void _onFlight() {
    _scheduleShow();
  }

  void _scheduleShow() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showActiveFlight();
    });
  }

  Future<void> _showActiveFlight() async {
    final flight = _controller.activeFlight;
    if (flight == null || _running) return;

    final isSelf = GameEmojiIds.matches(flight.senderId, flight.receiverId);
    _running = true;
    ({Offset? start, Offset? end}) resolved;
    try {
      resolved = await _registry.resolveCenters(
        senderId: flight.senderId,
        receiverId: flight.receiverId,
        isSelf: isSelf,
      );
    } finally {
      _running = false;
    }
    if (!mounted || _controller.activeFlight != flight) return;

    final start = resolved.start;
    final end = resolved.end;
    if (start == null) {
      debugPrint(
        '🎮 [GameEmoji] no sender anchor for ${flight.senderId} '
        '(receiver ${flight.receiverId})',
      );
      _registry.debugDumpRegistered();
      _controller.clearFlight();
      return;
    }
    if (!isSelf && end == null) {
      debugPrint(
        '🎮 [GameEmoji] no receiver anchor for ${flight.receiverId}',
      );
      _registry.debugDumpRegistered();
      _controller.clearFlight();
      return;
    }

    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;

    final localStart = box.globalToLocal(start);
    final localEnd = isSelf ? localStart : box.globalToLocal(end!);

    setState(() {
      _start = localStart;
      _end = localEnd;
      _flight = flight;
      _isSelf = isSelf;
    });
  }

  GameEmojiFlight? _flight;
  Offset? _start;
  Offset? _end;
  bool _isSelf = false;

  @override
  Widget build(BuildContext context) {
    final flight = _flight;
    if (flight == null || _start == null || _end == null) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_isSelf)
            GameEmojiPopOnSpot(
              emojiUrl: flight.emojiUrl,
              center: _start!,
              onComplete: _onComplete,
            )
          else
            GameEmojiThrowAnimation(
              key: ValueKey(
                '${flight.senderId}_${flight.receiverId}_${flight.emojiUrl}',
              ),
              emojiUrl: flight.emojiUrl,
              start: _start!,
              end: _end!,
              onComplete: _onComplete,
            ),
        ],
      ),
    );
  }

  void _onComplete() {
    _flight = null;
    _start = null;
    _end = null;
    _controller.clearFlight();
    if (mounted) setState(() {});
  }
}
