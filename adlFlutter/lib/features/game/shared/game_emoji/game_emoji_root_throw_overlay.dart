import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/game/helper/chess_voice_room_join_helper.dart';
import 'package:grandMastii/features/game/helper/ludo_voice_room_helper.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';

import 'game_emoji_controller.dart';
import 'game_emoji_ids.dart';
import 'game_emoji_models.dart';
import 'game_emoji_pop_on_spot.dart';
import 'game_emoji_position_registry.dart';
import 'game_emoji_throw_animation.dart';

/// Fallback full-screen overlay when panel overlay is not in the tree.
class GameEmojiRootThrowOverlay extends ConsumerStatefulWidget {
  const GameEmojiRootThrowOverlay({super.key});

  @override
  ConsumerState<GameEmojiRootThrowOverlay> createState() =>
      _GameEmojiRootThrowOverlayState();
}

class _GameEmojiRootThrowOverlayState
    extends ConsumerState<GameEmojiRootThrowOverlay> {
  final _controller = GameEmojiController.instance;
  final _registry = GameEmojiPositionRegistry.instance;
  OverlayEntry? _overlayEntry;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onFlight);
  }

  @override
  void dispose() {
    _controller.removeListener(_onFlight);
    _removeOverlay();
    super.dispose();
  }

  bool _hasInlineGame() {
    final gd = ref.read(roomSocketProvider).roomGameData;
    if (gd == null || gd.isEmpty) return false;
    return isVoiceRoomChessGame(gd) || isVoiceRoomLudoGame(gd);
  }

  void _onFlight() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  Future<void> _sync() async {
    final flight = _controller.activeFlight;
    if (flight == null || !_hasInlineGame()) {
      _removeOverlay();
      return;
    }
    if (_busy) return;
    _busy = true;

    final isSelf = GameEmojiIds.matches(flight.senderId, flight.receiverId);
    final resolved = await _registry.resolveCenters(
      senderId: flight.senderId,
      receiverId: flight.receiverId,
      isSelf: isSelf,
    );
    _busy = false;

    if (!mounted || _controller.activeFlight != flight) return;
    final start = resolved.start;
    final end = resolved.end;
    if (start == null || (!isSelf && end == null)) {
      _controller.clearFlight();
      return;
    }

    _removeOverlay();
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: isSelf
              ? GameEmojiPopOnSpot(
                  emojiUrl: flight.emojiUrl,
                  center: start,
                  onComplete: () {
                    _controller.clearFlight();
                    _removeOverlay();
                  },
                )
              : GameEmojiThrowAnimation(
                  emojiUrl: flight.emojiUrl,
                  start: start,
                  end: end!,
                  onComplete: () {
                    _controller.clearFlight();
                    _removeOverlay();
                  },
                ),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
