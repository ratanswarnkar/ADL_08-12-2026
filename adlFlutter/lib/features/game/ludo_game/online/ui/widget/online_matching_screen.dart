// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/utils/app_sizing.dart';
import '../../../constant/enum/enum.dart';
import '../../../ui/provider/user_provider.dart';
import '../../provider/online_game_provider.dart';
import '../ludo_online_screen.dart';
import 'online_common_widget.dart';

class OnlineMatchmakingScreen extends StatefulWidget {
  final int entryAmount;
  final String playerName;
  const OnlineMatchmakingScreen({
    super.key,
    required this.entryAmount,
    required this.playerName,
  });

  @override
  State<OnlineMatchmakingScreen> createState() =>
      _OnlineMatchmakingScreenState();
}

class _OnlineMatchmakingScreenState extends State<OnlineMatchmakingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _chestCtrl;
  late final AnimationController _searchBlink;

  Timer? _searchTimer;
  int _secondsElapsed = 0;
  int _selectedPlayers = 4;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _chestCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _searchBlink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _searchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secondsElapsed++);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnlineGameProvider>().addListener(_onStateChange);
    });
  }

  void _onStateChange() {
    if (!mounted) return;
    final game = context.read<OnlineGameProvider>();
    if (game.state == OnlineProviderState.playing) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: game,
            child: const OnlineLudoScreen(),
          ),
        ),
      );
    }
    if (game.errorMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(game.errorMsg!),
          backgroundColor: Colors.red.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    context.read<OnlineGameProvider>().removeListener(_onStateChange);
    _pulseCtrl.dispose();
    _chestCtrl.dispose();
    _searchBlink.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  void _cancel() {
    final userId = context.read<UserProvider>().userId;

    context.read<OnlineGameProvider>().leaveRoom(userId);
    Navigator.pop(context);
  }

  String get _timerText {
    final m = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) => _cancel(),
      child: Scaffold(
        backgroundColor: const Color(0xFF3E0000),
        body: Container(
          height: ScreenSize.height,
          width: ScreenSize.width,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.4),
              radius: 1.5,
              colors: [Color(0xFFB71C1C), Color(0xFF3E0000)],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // ── Top Bar ──────────────────────────
                      OnlineTopBar(
                        onBack: _cancel,
                        isConnected: game.isConnected,
                        pulseAnim: _pulseCtrl,
                      ),

                      const SizedBox(height: 6),

                      const SizedBox(height: 4),

                      // ── Title ────────────────────────────
                      const OnlineGoldTitle(),
                      const SizedBox(height: 12),

                      // ── Game Mode Table ──────────────────
                      OnlineGameModeTable(entryAmount: widget.entryAmount),
                      const SizedBox(height: 14),

                      // ── My Avatar ────────────────────────
                      OnlinePlayerAvatar(
                        player: game.localPlayer,
                        fallbackName: widget.playerName,
                        glowAnim: _pulseCtrl,
                        size: 100,
                      ),
                      const SizedBox(height: 10),

                      // ── Treasure Chest ───────────────────
                      OnlineTreasureChest(anim: _chestCtrl),
                      const SizedBox(height: 18),

                      // ── Opponent Slots ───────────────────
                      _buildOpponentSlots(game),
                      const SizedBox(height: 18),

                      // ── Searching Text ───────────────────
                      OnlineSearchingText(blinkAnim: _searchBlink),
                      const SizedBox(height: 10),

                      // ── Timer ────────────────────────────
                      OnlineTimerBox(timerText: _timerText),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),

                // ── Cancel Button (bottom left) ──────────
                Positioned(
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                  left: 16,
                  child: GestureDetector(
                    onTap: _cancel,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.amber.shade700,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.5),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOpponentSlots(OnlineGameProvider game) {
    final others = game.players.where((p) => !p.isLocalPlayer).toList();
    final maxSlots = _selectedPlayers - 1;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          maxSlots,
          (i) => OnlinePlayerSlot(
            player: i < others.length ? others[i] : null,
            size: 80,
            roomCode: game.roomCode,
          ),
        ),
      ),
    );
  }
}
