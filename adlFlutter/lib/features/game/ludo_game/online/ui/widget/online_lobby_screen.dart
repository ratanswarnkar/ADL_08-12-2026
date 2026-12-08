// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant/enum/enum.dart';
import '../../../helper/ludo_navigation_helper.dart';
import '../../../res/const_text.dart';
import '../../../shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import '../../provider/online_game_provider.dart';
import '../../provider/online_lobby_provider.dart';
import '../ludo_online_screen.dart';
import 'ludo_package_chip.dart';
import 'online_common_widget.dart';

class OnlineLobbyScreen extends StatefulWidget {
  final bool isCreator;
  final int entryAmount;

  const OnlineLobbyScreen({
    super.key,
    required this.isCreator,
    this.entryAmount = 0,
  });

  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _glowCtrl;
  late OnlineGameProvider _gameProvider;
  bool _isExiting = false;
  bool _roomClosedDialogShown = false;
  /// True after we've seen a live (non-closed) lobby this visit.
  bool _hadValidLobby = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnlineGameProvider>().addListener(_onStateChange);
      _onStateChange();
    });
  }

  void _onStateChange() {
    if (!mounted || _isExiting) return;
    final game = context.read<OnlineGameProvider>();

    // Ignore stale/partial room while join is still in progress.
    if (game.state == OnlineProviderState.loading ||
        game.state == OnlineProviderState.idle) {
      return;
    }

    final room = game.room;

    if (room != null &&
        !room.isClosed &&
        game.state == OnlineProviderState.inLobby) {
      _hadValidLobby = true;
    }

    // Only show when the room was open and then closed (host closed while waiting).
    if (room?.isClosed == true &&
        _hadValidLobby &&
        !_roomClosedDialogShown &&
        game.state == OnlineProviderState.inLobby) {
      _roomClosedDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isExiting) return;
        _showRoomClosedDialog();
      });
      return;
    }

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    _gameProvider = context.read<OnlineGameProvider>();
  }

  @override
  void dispose() {
    _gameProvider.removeListener(_onStateChange);
    _pulseCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  void _showRoomClosedDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CommonPopUp(
        title: 'Room Closed',
        message: 'The host has closed the room. Returning to home...',
        primaryLabel: 'OK',
        primaryIcon: Icons.check,
        onPrimary: () {
          Navigator.of(context, rootNavigator: true).pop();
          _leaveRoom();
        },
      ),
    );
  }

  void _leaveRoom() {
    if (_isExiting) return;
    setState(() => _isExiting = true);

    final game = context.read<OnlineGameProvider>();
    final userId = game.localPlayer?.id ?? game.players.firstOrNull?.id;
    game.leaveRoom(userId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      exitLudoToAppHome(context);
    });
  }

  void _showExitPopup() {
    if (_isExiting) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CommonPopUp(
        title: "Exit Game",
        message: "Are you sure you want to leave the game?",
        primaryLabel: "Yes",
        primaryIcon: Icons.exit_to_app,
        onPrimary: () {
          Navigator.of(context, rootNavigator: true).pop(); // dialog close
          _leaveRoom(); // actual exit
        },
        secondaryLabel: "Cancel",
        secondaryIcon: Icons.close,
        onSecondary: () {
          Navigator.of(context, rootNavigator: true).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final lobby = context.watch<OnlineLobbyProvider>();
    final shownRoomCode = game.roomCode.isNotEmpty
        ? game.roomCode
        : (lobby.apiRoomCode ?? '');

    return PopScope(
      canPop: _isExiting,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _isExiting) return;
        _showExitPopup();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF3E0000),
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.3),
              radius: 1.4,
              colors: [Color(0xFFB71C1C), Color(0xFF3E0000)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // ── Top Bar ──────────────────────────────────
                OnlineTopBar(
                  onBack: _showExitPopup,
                  isConnected: game.isConnected,
                  pulseAnim: _pulseCtrl,
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),

                        // ── ROOM CODE — AnimatedSwitcher ──────
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, -0.1),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: shownRoomCode.isNotEmpty
                              ? OnlineRoomCodeBox(
                                  key: ValueKey(shownRoomCode),
                                  roomCode: shownRoomCode,
                                )
                              : _RoomCodeLoading(
                                  key: const ValueKey('loading'),
                                  isCreator: widget.isCreator,
                                ),
                        ),

                        const SizedBox(height: 10),

                        // ── Title — AnimatedShimmerText ───────
                        AnimatedShimmerText(
                          text: 'ONLINE MULTIPLAYER',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            fontFamily: "Poppins",
                          ),
                        ),
                        const SizedBox(height: 10),

                        // ── Game Mode row (compact) ───────────
                        _buildGameModeRow(),
                        const SizedBox(height: 15),

                        // ── My Avatar — AnimatedFloat ─────────
                        AnimatedFloat(
                          duration: const Duration(milliseconds: 2400),
                          offset: 6,
                          child: OnlinePlayerAvatar(
                            player: game.localPlayer,
                            fallbackName: 'You',
                            glowAnim: _glowCtrl,
                            size: 92,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── VS ────────────────────────────────
                        ShaderMask(
                          shaderCallback: (b) => const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFF6500)],
                          ).createShader(b),
                          child: ConstText(
                            text: 'VS',
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // ── Treasure Chest — AnimatedFloat ────
                        AnimatedFloat(
                          duration: const Duration(milliseconds: 1800),
                          offset: 5,
                          child: OnlineTreasureChest(anim: _pulseCtrl),
                        ),
                        const SizedBox(height: 12),

                        // ── Other Player Slots ────────────────
                        _buildOtherSlots(game),
                        const SizedBox(height: 12),

                        // ── AutoTicker waiting messages ───────
                        AutoTicker(
                          messages: const [
                            '⏳  Waiting for players...',
                            '📢  Share room code with friends!',
                            '🎲  Get ready to play Ludo!',
                            '🏆  Winner takes all!',
                          ],
                          style: TextStyle(
                            color: const Color(0xFFFFD700).withOpacity(0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            fontFamily: "Poppins",
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Players joined indicator ──────────
                        OnlineWaitingIndicator(
                          joinedCount: game.players.length,
                          totalCount: 4,
                          pulseAnim: _pulseCtrl,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // ── Bottom Button — PremiumPressEffect ────────
                _buildBottomButton(game),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 15),
              ],
            ),
          ),
        ),
        // floatingActionButton: FloatingActionButton(,onPressed: (){),
      ),
    );
  }

  // ── Game mode compact row ─────────────────────────────────────
  Widget _buildGameModeRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ConstText(text: '🏆', fontSize: 14),
          const SizedBox(width: 6),
          ConstText(
            text: 'Classic  ›  Entry : ',
            color: Colors.white60,
            fontSize: 13,
          ),
          LudoPackageEntryLabel(
            amount: widget.entryAmount,
            fontSize: 13,
          ),
        ],
      ),
    );
  }

  // ── Other player slots ────────────────────────────────────────
  Widget _buildOtherSlots(OnlineGameProvider game) {
    final others = game.players.where((p) => !p.isLocalPlayer).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          3,
          (i) => OnlinePlayerSlot(
            player: i < others.length ? others[i] : null,
            size: 82,
            roomCode: game.roomCode,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton(OnlineGameProvider game) {
    final isHost = game.isLocalPlayerHost;
    final showHostControls = widget.isCreator || isHost;
    final canStart = (game.players.length >= 2);
    final isReady = game.localPlayer?.isReady ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: showHostControls
          ? PremiumPressEffect(
              onTap: canStart
                  ? () {
                      if (!isHost) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Only host can start the game'),
                            backgroundColor: Colors.red.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      final myId =
                          game.localPlayer?.id ??
                          game.players.firstOrNull?.id ??
                          '';
                      if (myId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Host id not ready yet. Try again.',
                            ),
                            backgroundColor: Colors.orange.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      game.startGame(myId);
                    }
                  : () {},
              glowColor: isReady
                  ? Colors.green.withOpacity(0.6)
                  : const Color(0xFF1E88E5),
              child: _StartBtn(canStart: canStart),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _RoomCodeLoading extends StatelessWidget {
  final bool isCreator;
  const _RoomCodeLoading({super.key, required this.isCreator});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFFFD700),
              ),
            ),
            const SizedBox(width: 10),
            ConstText(
              text: isCreator ? 'Creating room...' : 'Joining room...',
              color: Colors.white60,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}

class _StartBtn extends StatelessWidget {
  final bool canStart;
  const _StartBtn({required this.canStart});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 54,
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

        borderRadius: BorderRadius.circular(14),

        /// 🔥 SHADOW FIX
        boxShadow: canStart
            ? [
                BoxShadow(
                  color: Colors.green.withOpacity(0.5),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : [], // ❌ disabled me shadow remove
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.play_arrow_rounded,
            color: canStart ? Colors.black : Colors.white70,
            size: 26,
          ),
          const SizedBox(width: 8),

          /// 🔥 TEXT FIX
          ConstText(
            text: canStart ? 'START GAME' : 'Waiting for players',
            color: canStart ? Colors.black : Colors.white70,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ],
      ),
    );
  }
}
