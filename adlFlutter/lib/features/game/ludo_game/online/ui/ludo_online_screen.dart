import 'package:flutter/material.dart';
import 'package:grandMastii/features/game/ludo_game/online/ui/widget/online_game_setting_screen.dart';
import 'package:grandMastii/features/game/ludo_game/online/ui/widget/online_winner_popup.dart';
import 'package:provider/provider.dart';

import '../../../../../generated/assets.dart';
import '../../constant/audio/audio_provider.dart';
import '../../constant/audio/audio_service.dart';
import '../../constant/enum/enum.dart';
import '../../helper/ludo_navigation_helper.dart';
import '../../res/const_text.dart';
import '../../shared_common_widget/common/exit_app_bottom_sheet.dart';
import '../../shared_common_widget/game_setting_toggle_btn_widget.dart';
import '../../../shared/game_emoji/game_emoji_overlay.dart';
import '../../../shared/game_emoji/game_emoji_ui.dart';
import '../provider/online_game_provider.dart';
import 'ludo_board_design/online_ludo_board.dart';

class OnlineLudoScreen extends StatefulWidget {
  const OnlineLudoScreen({super.key});

  @override
  State<OnlineLudoScreen> createState() => _OnlineLudoScreenState();
}

class _OnlineLudoScreenState extends State<OnlineLudoScreen>
    with WidgetsBindingObserver {
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AudioService.instance.bgMusicEnabled) {
      AudioService.instance.playBgMusic();
    }
  }

  void _onBackPressed() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ExitGameBottomSheet(
        onTap: () {
          if (_isExiting) return;
          setState(() => _isExiting = true);

          final game = context.read<OnlineGameProvider>();
          final userId = game.localPlayer?.id ?? game.players.firstOrNull?.id;

          Navigator.of(context).pop(); // close exit sheet
          game.leaveRoom(userId);

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            exitLudoToAppHome(context);
          });
        },
      ),
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: context.read<AudioProvider>(),
          child: const GameOnlineSettingSheet(),
        );
      },
    );
  }

  @override
  void dispose() {
    AudioService.instance.pauseBgMusic();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = AudioService.instance;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      audio.pauseBgMusic();
    }
    if (state == AppLifecycleState.resumed) {
      if (audio.bgMusicEnabled) audio.playBgMusic();
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();

    return PopScope(
      canPop: _isExiting || game.phase == GamePhase.gameOver,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _isExiting || game.phase == GamePhase.gameOver) return;
        _onBackPressed();
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(Assets.assets.ludo.uiImage.ludobg.path),
                fit: BoxFit.fill,
              ),
            ),
            child: Stack(
              alignment: AlignmentGeometry.center,
              children: [
                // ── BOARD ──
                const Center(child: OnlineLudoBoard()),

                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 16,
                  child: GameSettingMenuBtn(
                    onTap: () => _showOptionsMenu(context),
                  ),
                ),

                // ── DISCONNECTED BANNER ──
                if (!game.isConnected)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 60,
                    left: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade700,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          ConstText(
                            text: 'Reconnecting...',
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                    ),
                  ),

                if (game.phase == GamePhase.gameOver) OnlineWinnerPopUp(),

                const Positioned.fill(child: GameEmojiOverlay()),

                if (game.players.length > 1 && game.roomCode.isNotEmpty)
                  Positioned(
                    left: 16,
                    bottom: 24,
                    child: GameEmojiFab(
                      onTap: () => showLudoGameEmojiPicker(context, game),
                    ),
                  ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
