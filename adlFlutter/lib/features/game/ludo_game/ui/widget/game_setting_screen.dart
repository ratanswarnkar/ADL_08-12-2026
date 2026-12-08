import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/audio/audio_service.dart';
import '../../constant/game_helper/game_helper.dart';
import '../../constant/model/player.dart';
import '../../res/const_text.dart';
import '../../shared_common_widget/game_setting_toggle_btn_widget.dart';
import '../ludo_home_screen.dart';

// ════════════════════════════════════════════════════════════════
// GameSettingScreen — Full page (offline game ke liye)
//
// CALL KAISE KARO:
//   Navigator.push(context,
//     MaterialPageRoute(builder: (_) => const GameSettingScreen()));
// ════════════════════════════════════════════════════════════════

class GameSettingScreen extends StatefulWidget {
  const GameSettingScreen({super.key});

  @override
  State<GameSettingScreen> createState() => _GameSettingScreenState();
}

class _GameSettingScreenState extends State<GameSettingScreen> {
  final _audio = AudioService.instance;

  @override
  Widget build(BuildContext context) {
    // final game = context.watch<OfflineGameProvider>();
    // final activePlayers = game.players
    //     .where((p) => !p.hasLeft && !p.hasWon)
    //     .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E88E5).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.settings_rounded,
                color: Color(0xFF64B5F6),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const ConstText(
              text: 'Game Settings',
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Players Section ──
            // if (activePlayers.isNotEmpty) ...[
            //   _sectionLabel('PLAYERS IN GAME'),
            //   const SizedBox(height: 12),
            //   ...activePlayers
            //       .map((p) => _PlayerLeaveCard(player: p, game: game)),
            //   const SizedBox(height: 24),
            //   _divider(),
            //   const SizedBox(height: 24),
            // ],

            // ── Sound Section ──
            _sectionLabel('SOUND'),
            const SizedBox(height: 12),

            _SettingCard(
              child: Column(
                children: [
                  AudioToggleTile(
                    icon: _audio.bgMusicEnabled
                        ? Icons.music_note_rounded
                        : Icons.music_off_rounded,
                    iconColor: const Color(0xFF7C6AF7),
                    label: 'Background Music',
                    isEnabled: _audio.bgMusicEnabled,
                    onToggle: () async {
                      AudioService.instance.playButtonSound();
                      await _audio.toggleBgMusic();
                      setState(() {});
                    },
                  ),
                  _innerDivider(),
                  AudioToggleTile(
                    icon: _audio.soundEnabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    iconColor: const Color(0xFF4CAF50),
                    label: 'Sound Effects',
                    isEnabled: _audio.soundEnabled,
                    onToggle: () async {
                      if (!_audio.soundEnabled) {
                        await _audio.toggleSound();
                        AudioService.instance.playButtonSound();
                      } else {
                        AudioService.instance.playButtonSound();
                        await Future.delayed(const Duration(milliseconds: 150));
                        await _audio.toggleSound();
                      }
                      setState(() {});
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _divider(),
            const SizedBox(height: 24),

            // ── Actions Section ──
            _sectionLabel('GAME ACTIONS'),
            const SizedBox(height: 12),

            _SettingCard(
              child: Column(
                children: [
                  // _ActionRow(
                  //   icon: Icons.restart_alt_rounded,
                  //   label: 'Restart Game',
                  //   color: const Color(0xFF42A5F5),
                  //   onTap: () => _confirmRestart(context,),
                  // ),
                  _innerDivider(),
                  _ActionRow(
                    icon: Icons.home_rounded,
                    label: 'Exit to Home',
                    color: Colors.redAccent,
                    onTap: () => _confirmExit(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _divider(),
            const SizedBox(height: 24),

            // ── Game Info ──
            _sectionLabel('GAME INFO'),
            const SizedBox(height: 12),
            // _SettingCard(
            //   child: Column(
            //     children: [
            //       _InfoRow(
            //         label: 'Total Players',
            //         value: '${game.players.length}',
            //         icon: Icons.people_rounded,
            //       ),
            //       _innerDivider(),
            //       _InfoRow(
            //         label: 'Active Players',
            //         value: '${activePlayers.length}',
            //         icon: Icons.sports_esports_rounded,
            //       ),
            //       _innerDivider(),
            //       _InfoRow(
            //         label: 'Game Mode',
            //         value: 'Offline',
            //         icon: Icons.wifi_off_rounded,
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => ConstText(
    text: text,
    color: Colors.white.withOpacity(0.4),
    fontSize: 11,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.8,
  );

  Widget _divider() =>
      Container(height: 1, color: Colors.white.withOpacity(0.06));

  Widget _innerDivider() => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: Colors.white.withOpacity(0.06),
  );

  void _confirmRestart(BuildContext ctx, game) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: const Color(0xFF42A5F5).withOpacity(0.3)),
        ),
        title: const ConstText(
          text: '🔄 Restart Game?',
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
        content: const ConstText(
          text: 'All progress will be lost. Start fresh?',
          color: Colors.white60,
          fontSize: 13,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const ConstText(text: 'Cancel', color: Colors.white54),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(ctx);
              game.resetGame();
            },
            child: const ConstText(
              text: 'Restart',
              color: Color(0xFF42A5F5),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmExit(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.red.withOpacity(0.3)),
        ),
        title: const ConstText(
          text: '🏠 Exit Game?',
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
        content: const ConstText(
          text: 'Are you sure you want to exit to home?',
          color: Colors.white60,
          fontSize: 13,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const ConstText(text: 'Cancel', color: Colors.white54),
          ),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                ctx,
                CupertinoPageRoute(builder: (_) => const LudoHomeScreen()),
                (_) => false,
              );
            },
            child: const ConstText(
              text: 'Exit',
              color: Colors.redAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Setting Card wrapper ──
class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: child,
    );
  }
}

// ── Player Leave Card ──
// class _PlayerLeaveCard extends StatelessWidget {
//   final Player player;
//   const _PlayerLeaveCard({required this.player,);
//
//   @override
//   Widget build(BuildContext context) {
//     final color = GameHelper.uiColorFromPlayerColor(player.color);
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.04),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: color.withOpacity(0.25)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 12,
//             height: 12,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: color,
//               boxShadow: [
//                 BoxShadow(
//                     color: color.withOpacity(0.5), blurRadius: 6)
//               ],
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: ConstText(
//               text: player.name,
//               color: Colors.white,
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(context);
//               game.playerLeave(player.color);
//             },
//             child: Container(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
//               decoration: BoxDecoration(
//                 color: Colors.red.withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(20),
//                 border:
//                 Border.all(color: Colors.red.withOpacity(0.4)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: const [
//                   Icon(Icons.exit_to_app_rounded,
//                       color: Colors.redAccent, size: 14),
//                   SizedBox(width: 5),
//                   ConstText(
//                     text: 'Leave',
//                     color: Colors.redAccent,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// ── Action Row ──
class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: ConstText(
                text: label,
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withOpacity(0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Info Row ──
class _InfoRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.4), size: 18),
          const SizedBox(width: 14),
          Expanded(
            child: ConstText(
              text: label,
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
          ConstText(
            text: value,
            color: const Color(0xFFFFD700),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ],
      ),
    );
  }
}
