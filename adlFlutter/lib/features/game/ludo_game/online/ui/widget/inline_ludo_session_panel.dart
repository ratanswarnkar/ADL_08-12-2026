import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant/enum/enum.dart';
import '../../../res/const_text.dart';
import '../../provider/online_game_provider.dart';
import '../../provider/online_lobby_provider.dart';
import '../../../../shared/game_emoji/game_emoji_ui.dart';
import '../ludo_board_design/online_ludo_board.dart';
import 'online_common_widget.dart';
import 'inline_ludo_winner_popup.dart';

/// In-room Ludo UI: lobby (room code, slots, start) then board — same states as
/// [OnlineLobbyScreen] / [OnlineLudoScreen] in the standalone flow.
class InlineLudoSessionPanel extends StatefulWidget {
  final VoidCallback? onGameExit;

  const InlineLudoSessionPanel({
    super.key,
    this.onGameExit,
  });

  @override
  State<InlineLudoSessionPanel> createState() => _InlineLudoSessionPanelState();
}

class _InlineLudoSessionPanelState extends State<InlineLudoSessionPanel>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final lobby = context.watch<OnlineLobbyProvider>();

    switch (game.state) {
      case OnlineProviderState.playing:
      case OnlineProviderState.gameOver:
        final showEmoji =
            game.players.length > 1 && game.roomCode.trim().isNotEmpty;
        return GameEmojiInlineLayer(
          showFab: showEmoji,
          onOpenPicker: () => showLudoGameEmojiPicker(context, game),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const OnlineLudoBoard(),
              if (game.phase == GamePhase.gameOver)
                InlineLudoWinnerPopUp(
                  roomCodeOverride: game.roomCode,
                  onExit: widget.onGameExit,
                ),
            ],
          ),
        );
      case OnlineProviderState.loading:
      case OnlineProviderState.idle:
        return _loadingBody(lobby: lobby, game: game);
      case OnlineProviderState.inLobby:
        return _lobbyBody(game: game, lobby: lobby);
    }
  }

  Widget _loadingBody({
    required OnlineLobbyProvider lobby,
    required OnlineGameProvider game,
  }) {
    final shownCode = game.roomCode.isNotEmpty
        ? game.roomCode
        : (lobby.apiRoomCode ?? '');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (shownCode.isNotEmpty)
              OnlineRoomCodeBox(roomCode: shownCode)
            else
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: Color(0xFFFFD700)),
              ),
            const SizedBox(height: 8),
            ConstText(
              text: 'Connecting to Ludo server...',
              color: Colors.white70,
              fontSize: 12,
            ),
          ],
        ),
      ),
    );
  }

  Widget _lobbyBody({
    required OnlineGameProvider game,
    required OnlineLobbyProvider lobby,
  }) {
    final shownRoomCode = game.roomCode.isNotEmpty
        ? game.roomCode
        : (lobby.apiRoomCode ?? '');
    final isHost = game.isLocalPlayerHost;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shownRoomCode.isNotEmpty)
              OnlineRoomCodeBox(roomCode: shownRoomCode)
            else
              const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFFFFD700),
                ),
              ),
            const SizedBox(height: 6),
            const OnlineGoldTitle(),
            const SizedBox(height: 8),
            OnlinePlayerAvatar(
              player: game.localPlayer,
              fallbackName: 'You',
              glowAnim: _pulseCtrl,
              size: 64,
            ),
            const SizedBox(height: 4),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF6500)],
              ).createShader(b),
              child: const ConstText(
                text: 'VS',
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 6),
            OnlineTreasureChest(anim: _pulseCtrl),
            const SizedBox(height: 8),
            _otherSlots(game),
            const SizedBox(height: 10),
            if (isHost) _hostStartButton(game),
            if (!isHost)
              const ConstText(
                text: 'Waiting for host to start...',
                color: Colors.white54,
                fontSize: 12,
              ),
          ],
        ),
      ),
    );
  }

  Widget _otherSlots(OnlineGameProvider game) {
    final others = game.players.where((p) => !p.isLocalPlayer).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        3,
        (i) => OnlinePlayerSlot(
          player: i < others.length ? others[i] : null,
          size: 56,
          roomCode: game.roomCode,
        ),
      ),
    );
  }

  Widget _hostStartButton(OnlineGameProvider game) {
    final canStart = game.players.length >= 2;
    final myId =
        game.localPlayer?.id ?? game.players.firstOrNull?.id ?? '';

    return GestureDetector(
      onTap: canStart && myId.isNotEmpty
          ? () => game.startGame(myId)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 44,
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: canStart
              ? const LinearGradient(
                  colors: [Color(0xFF69F0AE), Color(0xFF00C853)],
                )
              : LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.08),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: canStart
              ? [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.45),
                    blurRadius: 10,
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_arrow_rounded,
              color: canStart ? Colors.black : Colors.white70,
              size: 22,
            ),
            const SizedBox(width: 6),
            ConstText(
              text: canStart ? 'START GAME' : 'Waiting for players',
              color: canStart ? Colors.black : Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ],
        ),
      ),
    );
  }
}
