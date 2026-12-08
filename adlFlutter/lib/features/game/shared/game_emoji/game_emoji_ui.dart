import 'package:flutter/material.dart';

import '../../ludo_game/online/provider/online_game_provider.dart';
import 'game_emoji_controller.dart';
import 'game_emoji_ids.dart';
import 'game_emoji_panel_overlay.dart';
import 'game_emoji_picker_sheet.dart';
import 'game_emoji_position_registry.dart';

/// Ludo: open emoji picker for opponents in the current room.
void showLudoGameEmojiPicker(BuildContext context, OnlineGameProvider game) {
  final local = game.localPlayer;
  final me = GameEmojiIds.normalize(local?.userId ?? local?.id) ?? '';
  if (me.isEmpty || game.roomCode.isEmpty) return;

  GameEmojiController.instance.bindSession(gameId: game.roomCode, myUserId: me);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    GameEmojiPositionRegistry.instance.notifyLayoutChanged();
  });

  final targets = <GameEmojiTarget>[
    GameEmojiTarget(
      userId: me,
      displayName: 'You',
      avatarUrl: local?.avatarUrl,
    ),
  ];
  for (final p in game.players) {
    final uid = GameEmojiIds.normalize(p.userId ?? p.id) ?? '';
    if (uid.isEmpty || uid == me) continue;
    targets.add(
      GameEmojiTarget(
        userId: uid,
        displayName: p.isLocalPlayer ? 'You' : p.name,
        avatarUrl: p.avatarUrl,
      ),
    );
  }

  showGameEmojiPickerSheet(context: context, targets: targets);
}

/// Chess: open emoji picker for the opponent in the current socket room.
void showChessGameEmojiPicker({
  required BuildContext context,
  required String gameId,
  required String myUserId,
  required List<Map<String, dynamic>> playerData,
}) {
  final me = GameEmojiIds.normalize(myUserId) ?? myUserId.trim();
  final gid = gameId.trim();
  if (me.isEmpty || gid.isEmpty) return;

  GameEmojiController.instance.bindSession(gameId: gid, myUserId: me);

  final targets = <GameEmojiTarget>[];
  String? myAvatar;
  for (final raw in playerData) {
    final m = Map<String, dynamic>.from(raw);
    final uid = GameEmojiIds.normalize(
          (m['userId'] ?? m['user_id'] ?? m['id'])?.toString(),
        ) ??
        '';
    if (uid.isEmpty) continue;
    final name = (m['userName'] ?? m['name'] ?? m['username'] ?? 'Player')
        .toString();
    final avatar = (m['avatar_url'] ?? m['avatarUrl'] ?? m['avatar'])
        ?.toString();
    if (uid == me) {
      myAvatar = avatar;
      continue;
    }
    targets.add(
      GameEmojiTarget(userId: uid, displayName: name, avatarUrl: avatar),
    );
  }
  targets.insert(
    0,
    GameEmojiTarget(userId: me, displayName: 'You', avatarUrl: myAvatar),
  );
  if (targets.isEmpty) return;

  showGameEmojiPickerSheet(context: context, targets: targets);
}

/// Overlay + optional FAB for inline games (voice room panel, embedded board).
class GameEmojiInlineLayer extends StatelessWidget {
  const GameEmojiInlineLayer({
    super.key,
    required this.child,
    required this.onOpenPicker,
    this.showFab = true,
    this.fabTop = 8,
    this.fabRight = 8,
  });

  final Widget child;
  final VoidCallback onOpenPicker;
  final bool showFab;
  final double fabTop;
  final double fabRight;
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        const Positioned.fill(child: GameEmojiPanelOverlay()),
        if (showFab)
          Positioned(
            right: fabRight,
            bottom: fabTop,
            child: GameEmojiFab(onTap: onOpenPicker),
          ),
      ],
    );
  }
}

/// Floating action used on Ludo / Chess screens.
class GameEmojiFab extends StatelessWidget {
  const GameEmojiFab({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Icon(Icons.emoji_emotions_outlined, color: Colors.white),
        ),
      ),
    );
  }
}
