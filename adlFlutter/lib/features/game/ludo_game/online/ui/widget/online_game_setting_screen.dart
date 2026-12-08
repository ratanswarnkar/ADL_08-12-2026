// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../../../../../core/utils/app_sizing.dart';
import '../../../constant/audio/audio_provider.dart';
import '../../../constant/audio/audio_service.dart';
import '../../../constant/game_helper/game_helper.dart';
import '../../../constant/model/player.dart';
import '../../../helper/ludo_navigation_helper.dart';
import '../../../res/const_text.dart';
import '../../../shared_common_widget/game_setting_toggle_btn_widget.dart';
import '../../../ui/provider/user_provider.dart';
import '../../provider/online_game_provider.dart';

// ─────────────────────────────────────────────
// ONLINE GAME OPTIONS BOTTOM SHEET
// ─────────────────────────────────────────────

class GameOnlineSettingSheet extends StatefulWidget {
  const GameOnlineSettingSheet({super.key});

  @override
  State<GameOnlineSettingSheet> createState() => _GameOnlineSettingSheetState();
}

class _GameOnlineSettingSheetState extends State<GameOnlineSettingSheet> {
  final _audio = AudioService.instance;

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final userid = context.read<UserProvider>().userId;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF162955), Color(0xFF0A1628)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Handle ──
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // ── Title ──
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E88E5).withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.settings_rounded,
                  color: const Color(0xFF64B5F6),
                  size: ScreenSize.width * 0.06,
                ),
              ),
              const SizedBox(width: 12),
              const ConstText(
                text: 'Game Options',
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ],
          ),

          SizedBox(height: ScreenSize.height * 0.01),

          // ── ROOM INFO SECTION ──
          // Online specific: Room code + Players list
          if (game.room != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: ConstText(
                text: 'ROOM',
                color: Colors.white.withAlpha(120),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: ScreenSize.height * 0.01),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.meeting_room_rounded,
                    color: Color(0xFF64B5F6),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  ConstText(
                    text: 'Room: ${game.roomCode ?? "-"}',
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  const Spacer(),
                  // Players count
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E88E5).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ConstText(
                      text: '${game.players.length} players',
                      color: const Color(0xFF64B5F6),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: ScreenSize.height * 0.007),
            // Players in room
            ...game.players.map((p) => _OnlinePlayerRow(player: p)),
            SizedBox(height: ScreenSize.height * 0.007),
            Divider(color: Colors.white.withAlpha(30)),
            SizedBox(height: ScreenSize.height * 0.006),
          ],

          // ── SOUND SECTION — offline jaisa ──
          Align(
            alignment: Alignment.centerLeft,
            child: ConstText(
              text: 'SOUND',
              color: Colors.white.withAlpha(90),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: ScreenSize.height * 0.01),

          // BG Music toggle
          Consumer<AudioProvider>(
            builder: (_, audio, __) {
              return AudioToggleTile(
                icon: audio.bgMusicEnabled
                    ? Icons.music_note_rounded
                    : Icons.music_off_rounded,
                iconColor: const Color(0xFF7C6AF7),
                label: 'Background Music',
                isEnabled: audio.bgMusicEnabled,
                onToggle: () async {
                  audio.playButton();
                  audio.toggleBgMusic();
                },
              );
            },
          ),
          SizedBox(height: ScreenSize.height * 0.01),

          // Sound Effects toggle
          Consumer<AudioProvider>(
            builder: (_, audio, __) {
              return AudioToggleTile(
                icon: audio.soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                iconColor: const Color(0xFF4CAF50),
                label: 'Sound Effects',
                isEnabled: audio.soundEnabled,
                onToggle: () async {
                  if (!audio.soundEnabled) {
                    await audio.toggleSound();
                    audio.playButton();
                  } else {
                    audio.playButton();
                    await Future.delayed(const Duration(milliseconds: 150));
                    await audio.toggleSound();
                  }
                },
              );
            },
          ),
          SizedBox(height: ScreenSize.height * 0.011),
          Divider(color: Colors.white.withAlpha(30)),
          SizedBox(height: ScreenSize.height * 0.006),

          // ── ACTIONS ──
          Align(
            alignment: Alignment.centerLeft,
            child: ConstText(
              text: 'ACTIONS',
              color: Colors.white.withAlpha(90),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: ScreenSize.height * 0.01),

          // ── ONLINE: Leave Game (Restart nahi) ──
          OptionTile(
            icon: Icons.exit_to_app_rounded,
            label: 'Leave Game',
            color: const Color(0xFFEF5350),
            onTap: () {
              Navigator.pop(context); // sheet close
              game.leaveRoom(userid.toString());
              exitLudoToAppHome(context);
            },
          ),

          SizedBox(height: ScreenSize.height * 0.015),

          // Exit to Home
          OptionTile(
            icon: Icons.home_rounded,
            label: 'Exit to Home',
            color: const Color(0xFF42A5F5),
            onTap: () {
              Navigator.pop(context);
              game.leaveRoom(userid.toString());
              exitLudoToAppHome(context);
            },
          ),
        ],
      ),
    );
  }
}

class _OnlinePlayerRow extends StatelessWidget {
  final Player player;
  const _OnlinePlayerRow({required this.player});

  @override
  Widget build(BuildContext context) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          // Color dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstText(
            text: player.name,
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          // Host badge
          if (player.isHost) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: const Color(0xFFFFD700).withOpacity(0.4),
                ),
              ),
              child: const ConstText(
                text: 'HOST',
                color: Color(0xFFFFD700),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ],
          const Spacer(),
          // Connection status
          Icon(
            player.isConnected ? Icons.circle : Icons.circle_outlined,
            color: player.isConnected ? Colors.greenAccent : Colors.red,
            size: 10,
          ),
        ],
      ),
    );
  }
}
