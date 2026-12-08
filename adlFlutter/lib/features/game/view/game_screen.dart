import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/game/services/game_services.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_ids.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_profile_anchor.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_overlay.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_ui.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:provider/provider.dart';

import '../components/dead_piece.dart';
import '../components/square.dart' show Square;
import '../helper/helper_methods.dart';

class DashBoardScreen extends StatefulWidget {
  const DashBoardScreen({
    super.key,
    this.player1,
    this.player2,
    this.embedWithoutScaffold = false,
  });

  final String? player1;
  final String? player2;
  final bool embedWithoutScaffold;

  @override
  State<DashBoardScreen> createState() => _DashBoardScreenState();
}

class _DashBoardScreenState extends State<DashBoardScreen> {
  bool isLoading = true;
  String lastSpokenText = "";

  bool showTurnText = true;
  bool? lastIsMyTurn;

  bool _hasShownWinnerPopup = false;

  String? _myUserIdStr;
  String? _myAvatarUrl;
  String? _myDisplayName;
  bool _socketChessPrimed = false;

  @override
  void initState() {
    super.initState();
    AuthLocalDataSource().getCurrentUser().then((u) {
      if (!mounted) return;
      setState(() {
        _myUserIdStr = u?.id.toString();
        _myAvatarUrl = u?.avatarUrl;
        _myDisplayName = u?.username ?? u?.name;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => isLoading = false);
    });
  }

  (Map<String, dynamic>?, Map<String, dynamic>?) _splitOwnerAndOpponent(
    GameController gameCon,
  ) {
    final raw = gameCon.liveGameData?['playerData'];
    if (raw is! List || raw.isEmpty) {
      return (null, null);
    }
    final list = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final myId = gameCon.isSocketOnline ? gameCon.socketMyUserId : _myUserIdStr;
    Map<String, dynamic>? ownerMap;
    Map<String, dynamic>? oppMap;
    if (myId != null && myId.isNotEmpty) {
      for (final p in list) {
        if (p['userId']?.toString() == myId) {
          ownerMap = p;
        } else {
          oppMap = p;
        }
      }
    }
    ownerMap ??= list.isNotEmpty ? list.first : null;
    if (oppMap == null && list.length > 1) {
      final oid = ownerMap?['userId']?.toString();
      for (final p in list) {
        if (p['userId']?.toString() != oid) {
          oppMap = p;
          break;
        }
      }
    }
    return (ownerMap, oppMap);
  }

  String? _playerAvatarUrl(Map<String, dynamic>? p) {
    if (p == null) return null;
    for (final k in ['avatar_url', 'avatarUrl', 'avatar', 'image', 'photo']) {
      final v = p[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  // ─── ENHANCED: Player tile with glowing border on active turn ───
  Widget _gamePlayerTile({
    required bool alignEnd,
    required String name,
    required String userId,
    required String? imageUrl,
    required bool highlightTurn,
  }) {
    const avatarSize = 48.0;
    final anchorId = GameEmojiIds.normalize(userId) ?? userId;
    final avatarCore = GameEmojiProfileAnchor(
      playerId: anchorId,
      size: avatarSize,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: avatarSize,
          height: avatarSize,
          child: imageUrl != null && imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.asset(
                    Assets.assets.icons.appIcon.path,
                    fit: BoxFit.cover,
                  ),
                )
              : Image.asset(
                  Assets.assets.icons.appIcon.path,
                  fit: BoxFit.cover,
                ),
        ),
      ),
    );
    final avatar = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlightTurn ? AppColor.primary : Colors.white24,
          width: highlightTurn ? 3 : 1,
        ),
        boxShadow: highlightTurn
            ? [
                BoxShadow(
                  color: AppColor.primary.withValues(alpha: 0.6),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: avatarCore,
    );

    final textBlock = Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: highlightTurn ? Colors.white : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'ID: $userId',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 11,
          ),
        ),
        if (highlightTurn) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: AppText(
              'Your Turn',
              color: AppColor.primary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );

    if (alignEnd) {
      return Row(
        children: [
          Expanded(child: textBlock),
          const SizedBox(width: 8),
          avatar,
        ],
      );
    }
    return Row(
      children: [
        avatar,
        const SizedBox(width: 8),
        Expanded(child: textBlock),
      ],
    );
  }

  @override
  void dispose() {
    final gameCon = Provider.of<GameController>(context, listen: false);
    gameCon.onWinnerDetected = null;
    super.dispose();
  }

  void _handleWinnerDetected(
    String winnerId,
    String loserId,
    String winnerName,
  ) async {
    if (_hasShownWinnerPopup) return;

    final gameCon = Provider.of<GameController>(context, listen: false);
    final currentUserId = gameCon.isSocketOnline
        ? gameCon.socketMyUserId
        : (await AuthLocalDataSource().getCurrentUser())?.id.toString();
    if (currentUserId == null || currentUserId.isEmpty) return;

    if (currentUserId == winnerId || currentUserId == loserId) {
      _hasShownWinnerPopup = true;

      final isWinner = currentUserId == winnerId;
      final popupTitle = isWinner ? "🏆 You Won!" : "😔 You Lost!";
      final popupMessage = isWinner
          ? "Congratulations! You won the game!"
          : "$winnerName won the game!";

      Future.delayed(Duration(milliseconds: 300), () {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => WinnerPopup(
              winnerName: winnerName,
              isWinner: isWinner,
              popupTitle: popupTitle,
              popupMessage: popupMessage,
            ),
          );
        }
      });
    }
  }

  void checkAndShowWinnerPopup() async {
    final gameCon = Provider.of<GameController>(context, listen: false);
    if (gameCon.liveGameData == null) return;

    final winnerId = gameCon.liveGameData!['winnerId']?.toString() ?? '';
    final loserId = gameCon.liveGameData!['loserId']?.toString() ?? '';

    if (winnerId.isNotEmpty && loserId.isNotEmpty && !_hasShownWinnerPopup) {
      final players = List<Map<String, dynamic>>.from(
        gameCon.liveGameData!['playerData'],
      );

      final winner = players.firstWhere(
        (p) => p['userId'].toString() == winnerId,
        orElse: () => {},
      );

      final winnerName = winner['name'] ?? winner['userName'] ?? 'Opponent';

      final currentUserId = gameCon.isSocketOnline
          ? gameCon.socketMyUserId
          : (await AuthLocalDataSource().getCurrentUser())?.id.toString();

      if (currentUserId != null &&
          currentUserId.isNotEmpty &&
          (currentUserId == winnerId || currentUserId == loserId)) {
        _hasShownWinnerPopup = true;

        final isWinner = currentUserId == winnerId;
        final popupTitle = isWinner ? "🏆 You Won!" : "😔 You Lost!";
        final popupMessage = isWinner
            ? "Congratulations! You won the game!"
            : "$winnerName won the game!";

        Future.delayed(Duration(milliseconds: 300), () {
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => WinnerPopup(
                winnerName: winnerName,
                isWinner: isWinner,
                popupTitle: popupTitle,
                popupMessage: popupMessage,
              ),
            );
          }
        });
      }
    }
  }

  void resetWinnerPopupFlag() {
    _hasShownWinnerPopup = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final gameCon = Provider.of<GameController>(context, listen: false);
    gameCon.onWinnerDetected = _handleWinnerDetected;
    lastIsMyTurn ??= gameCon.isMyTurn;

    if (gameCon.isSocketOnline && !_socketChessPrimed) {
      _socketChessPrimed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        gameCon.initializeBoard(context);
        await gameCon.attachSocketChessListeners();
      });
    }

    if (gameCon.liveGameData != null &&
        (gameCon.liveGameData!['winnerId'] == null ||
            gameCon.liveGameData!['winnerId'].toString().isEmpty)) {
      resetWinnerPopupFlag();
    }
  }

  @override
  void didUpdateWidget(covariant DashBoardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gameCon = Provider.of<GameController>(context, listen: false);
    _handleTurnChange(gameCon);
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  void _handleTurnChange(GameController gameCon) {
    if (lastIsMyTurn != null && lastIsMyTurn != gameCon.isMyTurn) {
      setState(() {
        showTurnText = true;
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            showTurnText = false;
          });
        }
      });
    }
    lastIsMyTurn = gameCon.isMyTurn;
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final screenHeight = ScreenSize.height;
    final screenWidth = ScreenSize.width;
    final player1Label = widget.player1 ?? 'You';
    final player2Label = widget.player2 ?? 'Opponent';
    final gameCon = Provider.of<GameController>(context);

    final (ownerMap, opponentMap) = _splitOwnerAndOpponent(gameCon);
    final ownerName =
        ownerMap?['name']?.toString() ??
        ownerMap?['userName']?.toString() ??
        _myDisplayName ??
        player1Label;
    final ownerId = ownerMap?['userId']?.toString() ?? _myUserIdStr ?? '—';
    final ownerAvatar = _playerAvatarUrl(ownerMap) ?? _myAvatarUrl;

    final oppName =
        opponentMap?['name']?.toString() ??
        opponentMap?['userName']?.toString() ??
        player2Label;
    final oppId = opponentMap?['userId']?.toString() ?? '—';
    final oppAvatar = _playerAvatarUrl(opponentMap);

    final myTurn = gameCon.isMyTurn;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAndShowWinnerPopup();
    });

    final gameContent = isLoading
        ? const Center(child: CircularProgressIndicator())
        : Container(
            height: screenHeight,
            width: screenWidth,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0D1117), // near-black top
                  Color(0xFF161B22), // dark mid
                  Color(0xFF0D1117), // near-black bottom
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── TOP PLAYER CARD ──
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    child: _playerHudCard(
                      screenWidth: screenWidth,
                      screenHeight: screenHeight,
                      alignEnd: false,
                      name: ownerName,
                      userId: ownerId,
                      imageUrl: ownerAvatar,
                      highlightTurn: myTurn,
                      showTimer: myTurn,
                      progress: gameCon.progress,
                    ),
                  ),

                  // ── CAPTURED WHITE PIECES ──
                  _capturedPiecesBar(
                    screenHeight: screenHeight,
                    child: playerFirst(),
                  ),

                  // ── CHECK WARNING ──
                  if (gameCon.checkStatus)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColor.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColor.primary,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Check — get out of check!',
                            style: TextStyle(
                              color: AppColor.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ── CHESS BOARD ──
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                    ),
                    child: Container(
                      width: screenWidth,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 1.0, // board = square
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: boardSec(showTurnText: showTurnText),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _capturedPiecesBar(
                    screenHeight: screenHeight,
                    child: playerSec(),
                  ),

                  // ── BOTTOM PLAYER CARD ──
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    child: _playerHudCard(
                      screenWidth: screenWidth,
                      screenHeight: screenHeight,
                      alignEnd: true,
                      name: oppName,
                      userId: oppId,
                      imageUrl: oppAvatar,
                      highlightTurn: !myTurn,
                      showTimer: !myTurn,
                      progress: gameCon.progress,
                      onEmojiTap: _canSendChessEmoji(gameCon)
                          ? () => _openChessGameEmojiPicker(context, gameCon)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          );

    if (widget.embedWithoutScaffold) {
      return _wrapChessEmojiLayer(
        context,
        gameCon,
        _embeddedGameContent(
          context: context,
          screenHeight: screenHeight,
          screenWidth: screenWidth,
          ownerName: ownerName,
          ownerId: ownerId,
          ownerAvatar: ownerAvatar,
          oppName: oppName,
          oppId: oppId,
          oppAvatar: oppAvatar,
          myTurn: myTurn,
          gameCon: gameCon,
        ),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        return await _showExitPopup(context);
      },
      child: Scaffold(
        body: _wrapChessEmojiLayer(context, gameCon, gameContent),
      ),
    );
  }

  bool _canSendChessEmoji(GameController gameCon) {
    return gameCon.isSocketOnline &&
        (gameCon.gameRoomId?.isNotEmpty ?? false) &&
        gameCon.socketMyUserId.isNotEmpty;
  }

  void _openChessGameEmojiPicker(BuildContext context, GameController gameCon) {
    final gid = gameCon.gameRoomId;
    final me = gameCon.socketMyUserId;
    if (gid == null || gid.isEmpty || me.isEmpty) return;
    final raw = gameCon.liveGameData?['playerData'];
    final list = raw is List
        ? raw.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    showChessGameEmojiPicker(
      context: context,
      gameId: gid,
      myUserId: me,
      playerData: list,
    );
  }

  Widget _wrapChessEmojiLayer(
    BuildContext context,
    GameController gameCon,
    Widget child,
  ) {
    final showFab = _canSendChessEmoji(gameCon);
    final topPad = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        child,
        const Positioned.fill(child: GameEmojiOverlay()),
        if (showFab)
          Positioned(
            right: 16,
            top: topPad + 12,
            child: GameEmojiFab(
              onTap: () => _openChessGameEmojiPicker(context, gameCon),
            ),
          ),
      ],
    );
  }

  Widget _embeddedGameContent({
    required BuildContext context,
    required double screenHeight,
    required double screenWidth,
    required String ownerName,
    required String ownerId,
    required String? ownerAvatar,
    required String oppName,
    required String oppId,
    required String? oppAvatar,
    required bool myTurn,
    required GameController gameCon,
  }) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Container(
      height: screenHeight,
      width: screenWidth,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D1117), Color(0xFF161B22), Color(0xFF0D1117)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boardSize = math.min(
            constraints.maxWidth * 0.56,
            constraints.maxHeight * 0.62,
          );
          final sideCardWidth = math.min(120.0, constraints.maxWidth * 0.24);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: sideCardWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _gamePlayerTile(
                        alignEnd: false,
                        name: ownerName,
                        userId: ownerId,
                        imageUrl: ownerAvatar,
                        highlightTurn: myTurn,
                      ),
                      const SizedBox(height: 6),
                      _embeddedCapturedStrip(
                        child: playerFirst(compact: true),
                        alignRight: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: boardSize,
                      height: boardSize,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: boardSec(showTurnText: showTurnText),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: sideCardWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Spacer(),
                      _gamePlayerTile(
                        alignEnd: true,
                        name: oppName,
                        userId: oppId,
                        imageUrl: oppAvatar,
                        highlightTurn: !myTurn,
                      ),
                      const SizedBox(height: 6),
                      _embeddedCapturedStrip(
                        child: playerSec(compact: true),
                        alignRight: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _embeddedCapturedStrip({
    required Widget child,
    required bool alignRight,
  }) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Align(
        alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    );
  }

  // ─── ENHANCED: Unified player HUD card ───
  Widget _playerHudCard({
    required double screenWidth,
    required double screenHeight,
    required bool alignEnd,
    required String name,
    required String userId,
    required String? imageUrl,
    required bool highlightTurn,
    required bool showTimer,
    required ValueNotifier<double> progress,
    VoidCallback? onEmojiTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: highlightTurn
              ? [
                  AppColor.primary.withValues(alpha: 0.15),
                  Colors.white.withValues(alpha: 0.04),
                ]
              : [
                  Colors.white.withValues(alpha: 0.04),
                  Colors.white.withValues(alpha: 0.02),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlightTurn
              ? AppColor.primary.withValues(alpha: 0.4)
              : Colors.white12,
          width: highlightTurn ? 1.5 : 1,
        ),
        boxShadow: highlightTurn
            ? [
                BoxShadow(
                  color: AppColor.primary.withValues(alpha: 0.15),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: SizedBox(
        height: screenHeight * 0.09,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: alignEnd
              ? [
                  if (onEmojiTap != null) ...[
                    IconButton(
                      tooltip: 'Send emoji',
                      onPressed: onEmojiTap,
                      icon: const Icon(
                        Icons.emoji_emotions_outlined,
                        color: AppColor.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  _timerWidget(showTimer: showTimer, progress: progress),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _gamePlayerTile(
                        alignEnd: true,
                        name: name,
                        userId: userId,
                        imageUrl: imageUrl,
                        highlightTurn: highlightTurn,
                      ),
                    ),
                  ),
                ]
              : [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _gamePlayerTile(
                        alignEnd: false,
                        name: name,
                        userId: userId,
                        imageUrl: imageUrl,
                        highlightTurn: highlightTurn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _timerWidget(showTimer: showTimer, progress: progress),
                  if (onEmojiTap != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Send emoji',
                      onPressed: onEmojiTap,
                      icon: const Icon(
                        Icons.emoji_emotions_outlined,
                        color: AppColor.primary,
                      ),
                    ),
                  ],
                ],
        ),
      ),
    );
  }

  Widget _timerWidget({
    required bool showTimer,
    required ValueNotifier<double> progress,
  }) {
    return SizedBox(
      width: 56,
      height: 56,
      child: showTimer
          ? _BoardTimerRing(progress: progress)
          : Icon(Icons.timer, color: Colors.white24, size: 28),
    );
  }

  // ─── ENHANCED: Captured pieces bar ───
  Widget _capturedPiecesBar({
    required double screenHeight,
    required Widget child,
  }) {
    return Container(
      height: screenHeight * 0.05,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: child,
    );
  }

  Widget playerFirst({bool compact = false}) {
    final gameCon = Provider.of<GameController>(context);
    return SizedBox(
      height: compact ? 28 : 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: gameCon.whitePiecesTaken.length,
        itemBuilder: (context, index) {
          final piece = DeadPiece(
            imagePath: gameCon.whitePiecesTaken[index].imagePath,
            isWhite: true,
            type: gameCon.whitePiecesTaken[index].type,
          );
          if (!compact) return piece;
          return SizedBox(width: 18, height: 18, child: piece);
        },
      ),
    );
  }

  Widget playerSec({bool compact = false}) {
    final gameCon = Provider.of<GameController>(context);
    return SizedBox(
      height: compact ? 28 : 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: gameCon.blackPiecesTaken.length,
        itemBuilder: (context, index) {
          final piece = DeadPiece(
            imagePath: gameCon.blackPiecesTaken[index].imagePath,
            isWhite: false,
            type: gameCon.blackPiecesTaken[index].type,
          );
          if (!compact) return piece;
          return SizedBox(width: 18, height: 18, child: piece);
        },
      ),
    );
  }

  Widget boardSec({required bool showTurnText}) {
    final gameCon = Provider.of<GameController>(context);
    return Transform.rotate(
      angle: (gameCon.isWhite ?? true) ? 0 : 3.14,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Stack(
          children: [
            GridView.builder(
              padding: widget.embedWithoutScaffold
                  ? const EdgeInsets.all(4)
                  : EdgeInsets.only(
                      top: ScreenSize.height * 0.02,
                      bottom: ScreenSize.height * 0.02,
                      left: ScreenSize.width * .06,
                      right: ScreenSize.width * 0.057,
                    ),
              itemCount: 8 * 8,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemBuilder: (context, index) {
                int row = index ~/ 8;
                int col = index % 8;
                bool isSelected =
                    gameCon.selectedRow == row && gameCon.selectedCol == col;
                bool isValidMove = gameCon.validMoves.any(
                  (position) => position[0] == row && position[1] == col,
                );
                return Square(
                  isWhitePlayer: gameCon.isWhite,
                  isWhite: isWhite(index),
                  piece: gameCon.board[row][col],
                  isSelected: isSelected,
                  isValidMove: isValidMove,
                  highlightCheckVictim: gameCon.highlightsSocketCheckVictim(
                    row,
                    col,
                  ),
                  highlightCheckAttacker: gameCon.highlightsSocketCheckAttacker(
                    row,
                    col,
                  ),
                  highlightLastMoveFrom: gameCon.highlightsLastMoveFrom(
                    row,
                    col,
                  ),
                  highlightLastMoveTo: gameCon.highlightsLastMoveTo(row, col),
                  onTap: () {
                    gameCon.setBoardCase(row, col, context);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCurrencyBox({required String imagePath, required String value}) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 24,
          width: 80,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/icons/border.png"),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(imagePath, width: 30, height: 30, fit: BoxFit.cover),
            const SizedBox(width: 9),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            Image.asset(
              "assets/icons/plus-upper.png",
              height: ScreenSize.width * 0.093,
            ),
          ],
        ),
      ],
    );
  }

  Widget homeHeader() {
    return FutureBuilder(
      future: AuthLocalDataSource().getCurrentUser(),
      builder: (context, _) {
        const coinsLabel = '—';
        return Container(
          height: ScreenSize.height * 0.09,
          width: ScreenSize.width,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/icons/header.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: ScreenSize.width * 0.04),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {},
                  child: Image(
                    image: const AssetImage("assets/icons/puse_btn.png"),
                    height: ScreenSize.width * 0.09,
                  ),
                ),
                buildCurrencyBox(
                  imagePath: 'assets/icons/coinn.png',
                  value: coinsLabel,
                ),
                GestureDetector(
                  onTap: () {},
                  child: Image(
                    image: const AssetImage("assets/icons/setting.png"),
                    height: ScreenSize.width * 0.09,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _gameHudPillDecoration({double radius = 12}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white24),
    );
  }

  Widget rowImages() {
    return Align(
      alignment: Alignment.topCenter,
      child: Row(
        children: [
          SizedBox(width: ScreenSize.width * 0.05),
          GestureDetector(
            onTap: () {
              context.go(RoutePath.home);
            },
            child: Container(
              height: ScreenSize.height * 0.05,
              width: ScreenSize.width * 0.14,
              decoration: _gameHudPillDecoration(),
              child: const Center(
                child: Icon(Icons.home, color: Colors.white, size: 26),
              ),
            ),
          ),
          SizedBox(width: ScreenSize.width * 0.04),
          Container(
            height: ScreenSize.height * 0.05,
            width: ScreenSize.width * 0.14,
            decoration: _gameHudPillDecoration(radius: 15),
            child: IconButton(
              icon: const Icon(Icons.mic_off, color: Colors.white70, size: 24),
              tooltip: 'Voice chat uses the party room',
              onPressed: () {},
            ),
          ),
          SizedBox(width: ScreenSize.width * 0.04),
          Container(
            height: ScreenSize.height * 0.05,
            width: ScreenSize.width * 0.14,
            decoration: _gameHudPillDecoration(radius: 15),
            child: IconButton(
              icon: const Icon(
                Icons.volume_off,
                color: Colors.white70,
                size: 24,
              ),
              tooltip: 'Voice chat uses the party room',
              onPressed: () {},
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
          SizedBox(width: ScreenSize.width * 0.03),
        ],
      ),
    );
  }

  Future<bool> _showExitPopup(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xff141E30),
                  Color(0xff243B55),
                  Color(0xff0F2027),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// ICON
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.withValues(alpha: .15),
                  ),
                  child: const Icon(
                    Icons.exit_to_app_rounded,
                    color: Colors.redAccent,
                    size: 40,
                  ),
                ),

                const SizedBox(height: 18),

                /// TITLE
                const Text(
                  "Leave Match?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                /// SUBTITLE
                Text(
                  "Are you sure you want to exit this chess match?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .75),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 28),

                /// BUTTONS
                Row(
                  children: [
                    /// CANCEL
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context, false);
                        },
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.white.withValues(alpha: .08),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Center(
                            child: Text(
                              "Stay",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// EXIT
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context, true);
                        },
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [Colors.redAccent, Colors.deepOrange],
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              "Exit",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }
}

/// Turn timer ring for legacy Firebase board UI.
class _BoardTimerRing extends StatelessWidget {
  const _BoardTimerRing({required this.progress});

  final ValueNotifier<double> progress;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, value, _) {
        return SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  value: value.clamp(0.0, 1.0),
                  strokeWidth: 3,
                  backgroundColor: Colors.white12,
                ),
              ),
              Icon(Icons.timer, size: 26, color: AppColor.primary),
            ],
          ),
        );
      },
    );
  }
}

class WinnerPopup extends StatelessWidget {
  final String winnerName;
  final bool isWinner;
  final String popupTitle;
  final String popupMessage;

  const WinnerPopup({
    required this.winnerName,
    required this.isWinner,
    required this.popupTitle,
    required this.popupMessage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.primary.withValues(alpha: 0.95),
                Colors.deepPurple.shade800.withValues(alpha: 0.9),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isWinner ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                color: isWinner ? Colors.yellowAccent : Colors.redAccent,
                size: 64,
              ),
              SizedBox(height: 20),
              AppText(
                popupTitle,
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 10),
              AppText(
                popupMessage,
                textAlign: TextAlign.center,
                color: Colors.grey[700],
                fontSize: 18,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isWinner ? Colors.green : Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go(RoutePath.voicePartyScreen);
                },
                child: AppText("OK", fontSize: 16, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
