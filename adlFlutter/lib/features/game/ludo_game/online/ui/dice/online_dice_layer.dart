import 'dart:math';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../../constant/board/board_config.dart';
import '../../../constant/enum/enum.dart';
import '../../../constant/game_helper/game_helper.dart';
import '../../../../shared/game_emoji/game_emoji_ids.dart';
import '../../../../shared/game_emoji/game_emoji_profile_anchor.dart';
import '../../provider/online_game_provider.dart';

class OnlineDiceLayer extends StatelessWidget {
  final double boardSize;
  final PlayerColor? localColor;
  final bool shouldSingleDice;

  const OnlineDiceLayer({super.key, required this.boardSize, this.localColor, this.shouldSingleDice=false});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();

    if (!game.isGameStarted) return const SizedBox();

    const positions = {
      PlayerColor.red: Alignment.bottomLeft,
      PlayerColor.green: Alignment.topLeft,
      PlayerColor.yellow: Alignment.topRight,
      PlayerColor.blue: Alignment.bottomRight,
    };

    final screenSize = MediaQuery.of(context).size;
    final shortestSide = screenSize.shortestSide;

    // shouldSingleDice?  Builder(
    //     builder: (context) {
    //       final player= game.players.where((r)=>r.id==game.localPlayer!.id).firstOrNull;
    //       final isActive = game.currentPlayer?.id == player!.id;
    //       final canRoll = game.canRoll(player);
    //       final shouldRoll = game.shouldRoll(player);
    //       final shouldHide = game.shouldHide(player);
    //       final value = GameHelper.safeDiceValue(game.diceValue);
    //       final playerName = GameHelper.getPlayerName(player);
    //       final color = GameHelper.uiColorFromPlayerColor(player.color);
    //       final alignment = GameHelper.getRotatedAlignment(
    //         player.color,
    //         localColor,
    //       );
    //       final isRightSide =
    //           alignment == Alignment.topRight ||
    //               alignment == Alignment.bottomRight;
    //
    //       final isTopSide =
    //           alignment == Alignment.topLeft || alignment == Alignment.topRight;
    //
    //       return GestureDetector(
    //         onTap: canRoll ? () => game.rollDice() : null,
    //         child: OnlineDiceCard(
    //           player: player,
    //           game: game,
    //           value: value,
    //           color: color,
    //           playerName: playerName,
    //           isActive: isActive,
    //           shouldRoll: shouldRoll,
    //           canRoll: canRoll,
    //           showImage: isActive,
    //           isRightSide: isRightSide,
    //           isTopSide: isTopSide,
    //           isLocalPlayer: player.isLocalPlayer,
    //
    //           onRollComplete: () {
    //             if (isActive && game.phase == GamePhase.diceRolling) {
    //               game.onDiceAnimationComplete();
    //             }
    //           },
    //         ),
    //       );
    //     }
    // ):

    return Stack(
      children: game.players.map((player) {
        // final isActive = game.currentPlayer?.id == player.id;
        // final isRanked = game.getRankOf(player.id) != null;
        // final shouldHide = player.hasLeft ||
        //     player.hasWon ||
        //     isRanked ||
        //     game.phase == GamePhase.gameOver;
        final isActive = game.currentPlayer?.id == player.id;
        final canRoll = game.canRoll(player);
        final shouldRoll = game.shouldRoll(player);
        final shouldHide = game.shouldHide(player);

        if (shouldHide) return const SizedBox();
        // final shouldRoll = isActive && game.phase == GamePhase.diceRolling;
        //
        // final canRoll = isActive &&
        //     game.isMyTurn &&   !game.isWaitingForAck &&
        //     game.phase == GamePhase.waitingForDice;

        /// 🎯 HELPER DATA
        final alignment = GameHelper.getRotatedAlignment(
          player.color,
          localColor,
        );
        final padding = BoardConfig.getDicePadding(
          boardSize: boardSize,
          shortestSide: shortestSide,
          alignment: alignment,
        );
        final value = GameHelper.safeDiceValue(game.diceValue);
        final playerName = GameHelper.getPlayerName(player);
        final color = GameHelper.uiColorFromPlayerColor(player.color);

        final isRightSide =
            alignment == Alignment.topRight ||
            alignment == Alignment.bottomRight;

        final isTopSide =
            alignment == Alignment.topLeft || alignment == Alignment.topRight;

        // final value = game.diceValue <= 0 ? 1 : game.diceValue;
        // final color = GameHelper.uiColorFromPlayerColor(player.color);
        // final showImage  = isActive;
        // final playerName = player.isLocalPlayer ? 'You' : player.name;

        if (isActive) {
          debugPrint(
            '🎲 [DICE LAYER] player: ${player.name} | '
            'isActive: $isActive | '
            'shouldRoll: $shouldRoll | '
            'phase: ${game.phase} | '
            'canRoll: $canRoll | '
            'isMyTurn: ${game.isMyTurn}',
          );
        }

        // final alignment = _rotatedAlignment(player.color, localColor);
        // final isRightSide = alignment == Alignment.topRight ||
        //     alignment == Alignment.bottomRight;
        // final isTopSide   = alignment == Alignment.topLeft ||
        //     alignment == Alignment.topRight;
        //
        // EdgeInsets padding;
        // if (alignment == Alignment.bottomLeft) {
        //   padding = EdgeInsets.only(
        //       left: horizontalPadding, bottom: verticalPadding);
        // } else if (alignment == Alignment.topLeft) {
        //   padding = EdgeInsets.only(
        //       left: horizontalPadding, top: verticalPadding);
        // } else if (alignment == Alignment.topRight) {
        //   padding = EdgeInsets.only(
        //       right: horizontalPadding, top: verticalPadding);
        // } else {
        //   // bottomRight
        //   padding = EdgeInsets.only(
        //       right: horizontalPadding, bottom: verticalPadding);
        // }

        return Align(
          // alignment: positions[player.color]!,
          alignment: alignment,
          child: Padding(
            // padding: EdgeInsets.only(
            //   left: player.color == PlayerColor.red ||
            //       player.color == PlayerColor.green
            //       ? horizontalPadding
            //       : 0,
            //   right: player.color == PlayerColor.blue ||
            //       player.color == PlayerColor.yellow
            //       ? horizontalPadding
            //       : 0,
            //   top: player.color == PlayerColor.green ||
            //       player.color == PlayerColor.yellow
            //       ? verticalPadding
            //       : 0,
            //   bottom: player.color == PlayerColor.red ||
            //       player.color == PlayerColor.blue
            //       ? verticalPadding
            //       : 0,
            // ),
            padding: padding,
            child: Stack(
              children: [
                GestureDetector(
                  onTap: canRoll ? () => game.rollDice() : null,
                  child: OnlineDiceCard(
                    player: player,
                    game: game,
                    value: value,
                    color: color,
                    playerName: playerName,
                    isActive: isActive,
                    shouldRoll: shouldRoll,
                    canRoll: canRoll,
                    showImage: isActive,
                    isRightSide: isRightSide,
                    isTopSide: isTopSide,
                    isLocalPlayer: player.isLocalPlayer,

                    onRollComplete: () {
                      if (isActive && game.phase == GamePhase.diceRolling) {
                        game.onDiceAnimationComplete();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class OnlineDiceCard extends StatefulWidget {
  final dynamic player;
  final OnlineGameProvider game;
  final int value;
  final Color color;
  final String playerName;
  final bool isActive;
  final bool shouldRoll;
  final bool canRoll;
  final bool showImage;
  final VoidCallback onRollComplete;
  final bool isRightSide;
  final bool isTopSide;
  final bool isLocalPlayer;

  const OnlineDiceCard({
    super.key,
    required this.player,
    required this.game,
    required this.value,
    required this.color,
    required this.playerName,
    required this.isActive,
    required this.shouldRoll,
    required this.canRoll,
    required this.showImage,
    required this.onRollComplete,
    required this.isRightSide,
    required this.isTopSide,
    required this.isLocalPlayer,
  });

  @override
  State<OnlineDiceCard> createState() => _OnlineDiceCardState();
}

class _OnlineDiceCardState extends State<OnlineDiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _translateY;
  late Animation<double> _rotation;
  int _frameIndex = 1;
  bool _rolling = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.4,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.4,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    _translateY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -20.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -20.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    _rotation = Tween<double>(
      begin: 0,
      end: pi * 6,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.addListener(() {
      if (_rolling) {
        setState(() => _frameIndex = Random().nextInt(5) + 1);
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onRollComplete();
        setState(() => _rolling = false);
      }
    });
  }

  @override
  void didUpdateWidget(covariant OnlineDiceCard old) {
    super.didUpdateWidget(old);
    if (!widget.shouldRoll && old.shouldRoll && _rolling) {
      _controller.stop();
      _controller.reset();
      setState(() => _rolling = false);
    }

    if (widget.shouldRoll && !_rolling && widget.isActive && widget.showImage) {
      setState(() => _rolling = true);
      _controller.forward(from: 0);
    }

    if (!widget.isActive && _rolling) {
      _controller.stop();
      _controller.reset();
      setState(() => _rolling = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardW = screenWidth * 0.31;
    final cardH = cardW * 0.8;
    final diceSize = cardW * 0.6;
    final avatarSize = cardW * 0.45;
    final arrowSize = cardW * 0.8;
    final msgIconSize = cardW * 0.28;
    bool _isMicOn = true;

    final avatarUrl = widget.player.avatarUrl as String?;
    final userId = GameEmojiIds.normalize(widget.player.userId) ?? '';
    final socketId = GameEmojiIds.normalize(widget.player.id) ?? '';

    final avatarWidget = Container(
      width: avatarSize,
      height: avatarSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: widget.color, width: 2),
        color: Colors.black26,
        boxShadow: [
          BoxShadow(
            color: widget.color.withOpacity(0.3),
            blurRadius: 6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Transform.scale(
          scaleX: widget.isRightSide ? -1.0 : 1.0,
          child: avatarUrl != null && avatarUrl.isNotEmpty
              ? Image.network(
                  avatarUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      _buildDefaultAvatar(avatarSize),
                )
              : _buildDefaultAvatar(avatarSize),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: cardW,
          child: Transform.scale(
            scaleX: widget.isRightSide ? -1.0 : 1.0,
            child: Container(
              width: cardW,
              height: cardH,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage(
                    'assets/ludo/imagess/icon/dice_background.png',
                  ),
                  fit: BoxFit.fill,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        userId.isEmpty && socketId.isEmpty
                            ? avatarWidget
                            : GameEmojiProfileAnchor(
                                playerId: userId.isNotEmpty ? userId : socketId,
                                alternateIds: [
                                  if (socketId.isNotEmpty &&
                                      socketId != userId)
                                    socketId,
                                  if (userId.isNotEmpty && userId != socketId)
                                    userId,
                                ],
                                size: avatarSize,
                                child: avatarWidget,
                              ),
                        const SizedBox(height: 3),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: widget.showImage
                                ? widget.color.withAlpha(170)
                                : Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Transform.scale(
                            scaleX: widget.isRightSide ? -1.0 : 1.0,
                            child: Text(
                              widget.playerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: widget.showImage
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: SizedBox(
                      width: screenWidth * 0.13,
                      child: widget.showImage
                          ? AnimatedBuilder(
                              animation: _controller,
                              builder: (_, __) {
                                return Transform.translate(
                                  offset: Offset(
                                    0,
                                    _rolling ? _translateY.value : 0,
                                  ),
                                  child: Transform.scale(
                                    scale: _rolling ? _scale.value : 1.0,
                                    child: Transform.rotate(
                                      angle: _rolling ? _rotation.value : 0,
                                      child: Image.asset(
                                        _rolling
                                            ? 'assets/ludo/imagess/dices/red_dices/movement/dice_movement_$_frameIndex.png'
                                            : 'assets/ludo/imagess/dices/red_dices/faces/r_face_${widget.value}.png',
                                        width: diceSize,
                                        height: diceSize,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            )
                          : const SizedBox(),
                    ),
                  ),

                  const SizedBox(width: 3),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: widget.isRightSide ? 0 : null,
          left: widget.isRightSide ? null : 0,
          child: GestureDetector(
            onTap: () => _showMessagePopup(context, cardW),
            child: Image.asset(
              'assets/ludo/imagess/icon/msge.png',
              width: msgIconSize,
              height: msgIconSize,
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: widget.isRightSide ? avatarSize - 2 : null,
          left: widget.isRightSide ? null : avatarSize - 2,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() => _isMicOn = !_isMicOn);
                },
                child: Icon(
                  _isMicOn ? Icons.mic : Icons.mic_off,
                  color: _isMicOn ? widget.color : Colors.red,
                  size: msgIconSize * 0.8,
                ),
              ),
            ],
          ),
        ),
        if (widget.isActive && widget.isLocalPlayer)
          Positioned(
            // top:    widget.isTopSide ? null : -(arrowSize * 0.4),
            bottom: widget.isTopSide ? -(arrowSize * 0.6) : null,
            // left: -screenWidth*0.2,
            right: -screenWidth * 0.15,
            child: Center(
              child: Transform.rotate(
                angle: widget.isTopSide ? pi : 1.5,
                child: Image.asset(
                  'assets/ludo/imagess/icon/turn_arrow.gif',
                  width: arrowSize,
                  height: arrowSize,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDefaultAvatar(double size) {
    return Container(
      color: Colors.black26,
      child: Icon(Icons.person, color: widget.color, size: size * 0.6),
    );
  }

  void _showMessagePopup(BuildContext context, double cardW) {
    final List<String> quickMessages = [
      '👍 Good move!',
      '😂 Haha!',
      '😮 Wow!',
      '🎲 Lucky!',
      '😤 Not fair!',
      '🔥 Let\'s go!',
      '😅 Close one!',
      '🏆 I\'ll win!',
    ];

    showDialog(
      context: context,
      barrierColor: Colors.black45,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: widget.color, width: 2),
            boxShadow: [
              BoxShadow(color: widget.color.withOpacity(0.4), blurRadius: 16),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.chat_bubble, color: widget.color, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Quick Message',
                    style: TextStyle(
                      color: widget.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Message Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.5,
                physics: const NeverScrollableScrollPhysics(),
                children: quickMessages.map((msg) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      // widget.game.sendQuickMessage(msg); // apne provider me function add karo
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: widget.color.withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        msg,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
