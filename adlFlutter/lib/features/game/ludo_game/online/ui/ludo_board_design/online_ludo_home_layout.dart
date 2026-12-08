// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../../constant/board/board_config.dart';
import '../../../constant/board/board_structure.dart';
import '../../../constant/enum/enum.dart';
import '../../../constant/game_helper/game_helper.dart';
import '../../../constant/model/piece.dart';
import '../../../constant/model/player.dart';
import '../../../constant/themes/ludo_board_theme.dart';
import '../../../constant/widget/pawn_widget.dart';
import '../../../res/const_text.dart';
import '../../provider/online_game_provider.dart';

class OnlineLudoHomeLayout extends StatelessWidget {
  final double boardSize;
  final AssetTheme theme;

  const OnlineLudoHomeLayout({
    super.key,
    required this.boardSize,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final double homeSize = BoardConfig.calculateHomeSectionSize(boardSize);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.green,
              fullBoardSize: boardSize, // ← ADD

              theme: theme,
            ),
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.yellow,
              fullBoardSize: boardSize, // ← ADD

              theme: theme,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.red,
              fullBoardSize: boardSize, // ← ADD

              theme: theme,
            ),
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.blue,
              fullBoardSize: boardSize, // ← ADD
              theme: theme,
            ),
          ],
        ),
      ],
    );
  }
}

class OnlineLudoHomeSection extends StatefulWidget {
  final HomeArea homeArea;
  final double boardSize;
  final AssetTheme theme;
  final double fullBoardSize;

  const OnlineLudoHomeSection({
    super.key,
    required this.homeArea,
    required this.boardSize,
    required this.theme,
    required this.fullBoardSize, // ← ADD
  });

  @override
  State<OnlineLudoHomeSection> createState() => _OnlineLudoHomeSectionState();
}

class _OnlineLudoHomeSectionState extends State<OnlineLudoHomeSection>
    with TickerProviderStateMixin {
  late final AnimationController _blink;
  late final AnimationController _rotation;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _blink.dispose();
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final localPlayer = game.players.cast<dynamic>().firstWhere(
      (p) => p.isLocalPlayer,
      orElse: () => null,
    );
    final localColor = localPlayer?.color as PlayerColor?;
    final double boardAngle = GameHelper.getBoardRotationAngle(localColor);
    final double counterAngle = GameHelper.getPawnCounterRotationAngle(
      localColor,
    );
    final Player? player = game.players
        .where((p) => GameHelper.homeAreaFromColor(p.color) == widget.homeArea)
        .cast<Player?>()
        .firstOrNull;

    final bool hasPlayer = player != null;

    if (!hasPlayer) return _buildEmptyHome(widget.boardSize, widget.theme);
    if (player.hasLeft)
      return _buildLeftHome(
        widget.boardSize,
        widget.theme,
        boardAngle,
      ); // ← pass karo

    final bool hasWon = player.hasWon || game.getRankOf(player.id) != null;
    final int? rank = game.getRankOf(player.id);

    if (hasWon && rank != null)
      return _buildWinHome(widget.boardSize, widget.theme, rank, boardAngle);

    final activeColor = GameHelper.uiColorFromPlayerColor(player.color);
    final offsets = BoardConfig.commonHomePawnOffsets;

    final Map<int, Piece> homeSlotMap = {
      for (final p in player.pieces)
        if (p.isHome && !p.isCompleted) p.homeSlotIndex: p,
    };
    final bool isActiveHome =
        game.currentPlayer != null &&
        GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
            widget.homeArea &&
        game.phase == GamePhase.waitingForDice;

    if (isActiveHome && !_blink.isAnimating) {
      _blink.repeat();
    } else if (!isActiveHome && _blink.isAnimating) {
      _blink.stop();
      _blink.value = 0;
    }

    final bool shouldHighlightPawn =
        hasPlayer &&
        game.isMyTurn &&
        game.currentPlayer != null &&
        GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
            widget.homeArea &&
        game.diceValue == 6 &&
        homeSlotMap.isNotEmpty &&
        game.phase == GamePhase.selectingPiece;

    return SizedBox(
      width: widget.boardSize,
      height: widget.boardSize,
      child: AnimatedBuilder(
        animation: _blink,
        builder: (_, __) {
          final showOverlay = _blink.value < 0.5;

          return Stack(
            children: [
              // ── HOME IMAGE ──
              Positioned.fill(
                child: Image.asset(
                  widget.theme.getHomeImage(widget.homeArea),
                  fit: BoxFit.fill,
                ),
              ),

              if (isActiveHome && showOverlay)
                Positioned.fill(
                  child: Container(color: activeColor.withOpacity(0.35)),
                ),

              for (int slot = 0; slot < offsets.length; slot++)
                if (homeSlotMap.containsKey(slot))
                  Builder(
                    builder: (_) {
                      final piece = homeSlotMap[slot]!;

                      final startOffset = Offset(
                        widget.boardSize * offsets[slot].dx,
                        widget.boardSize * offsets[slot].dy,
                      );

                      final cellSize = BoardConfig.calculateCellSize(
                        widget.boardSize,
                      );

                      final startCell = BoardStructure.getStartingPosition(
                        widget.homeArea,
                      )!;

                      final cellCenter = BoardConfig.getCellCenterOffset(
                        startCell,
                        cellSize,
                      );
                      final homeOrigin = _getHomeOriginOffset(
                        widget.homeArea,
                        widget.boardSize,
                      );

                      final pawnSize = widget.boardSize * 0.22;
                      Offset endOffset;
                      if (widget.homeArea == HomeArea.red) {
                        endOffset = Offset(
                          widget.boardSize * 0.95,
                          widget.boardSize * 0.02,
                        );
                      } else {
                        endOffset = Offset(
                          cellCenter.dx - homeOrigin.dx - pawnSize / 2,
                          cellCenter.dy - homeOrigin.dy - pawnSize / 2,
                        );
                      }
                      return Stack(
                        children: [
                          // ── HOME SLOT PAWN ──
                          if (game.movingPieceId != piece.id)
                            Positioned(
                              left: startOffset.dx,
                              top: startOffset.dy,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  print("Dhhfff");
                                  if (!game.canSelectPiece(piece)) return;

                                  game.movePiece(piece);
                                },
                                child: AnimatedScale(
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                  scale: shouldHighlightPawn ? 1.15 : 1.0,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    clipBehavior: Clip.none,
                                    children: [
                                      // ── Bottom Border Ring ──
                                      if (shouldHighlightPawn)
                                        Positioned(
                                          bottom: -3,
                                          child: Container(
                                            width: widget.boardSize * 0.12,
                                            height: widget.boardSize * 0.12,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(50),
                                              border: Border.all(
                                                color: Colors.black,
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),

                                      // ── Rotating dotted border ──
                                      if (shouldHighlightPawn)
                                        Positioned(
                                          bottom: -6,
                                          child: RotationTransition(
                                            turns: _rotation,
                                            child: CustomPaint(
                                              size: Size(
                                                widget.boardSize * 0.16,
                                                widget.boardSize * 0.16,
                                              ),
                                              painter: DottedCirclePainter(
                                                color: Colors.black,
                                                strokeWidth: 3,
                                                dashCount: 14,
                                              ),
                                            ),
                                          ),
                                        ),

                                      // ── Pawn Image ──
                                      Transform.flip(
                                        // flipY: true,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 0,
                                          ),
                                          child: Image.asset(
                                            widget.theme.getPawnImage(
                                              widget.homeArea,
                                            ),
                                            width: widget.boardSize * 0.22,
                                            height: widget.boardSize * 0.22,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                          if (game.movingPieceId == piece.id)
                            HomePawnAnimated(
                              piece: piece,
                              size: widget.boardSize * 0.22,
                              pawnImage: widget.theme.getPawnImage(
                                widget.homeArea,
                              ),
                              startOffset: startOffset, // ← sirf yeh
                            ),
                          // if (game.movingPieceId == piece.id)
                          //   Positioned(
                          //     left: cellCenter.dx - widget.boardSize * 0.11,
                          //     top: cellCenter.dy - widget.boardSize * 0.11,
                          //     child: Image.asset(
                          //       widget.theme.getPawnImage(widget.homeArea),
                          //       width: widget.boardSize * 0.22,
                          //       height: widget.boardSize * 0.22,
                          //     ),
                          //   ),

                          // HomePawnAnimated(
                          //   piece: piece,
                          //   size: widget.boardSize * 0.22,
                          //   pawnImage:
                          //   widget.theme.getPawnImage(widget.homeArea),
                          //   startOffset: startOffset,
                          //   endOffset: Offset(
                          //     cellCenter.dx - widget.boardSize * 0.11,
                          //     cellCenter.dy - widget.boardSize * 0.11,
                          //   ),
                          // ),
                        ],
                      );
                    },
                  ),
            ],
          );
        },
      ),
    );
  }

  Offset _getHomeOriginOffset(HomeArea area, double fullBoardSize) {
    final homeSize = BoardConfig.calculateHomeSectionSize(fullBoardSize);
    switch (area) {
      case HomeArea.green:
        return Offset(0, 0);
      case HomeArea.yellow:
        return Offset(fullBoardSize - homeSize, 0);
      case HomeArea.red:
        return Offset(0, fullBoardSize - homeSize);
      case HomeArea.blue:
        return Offset(fullBoardSize - homeSize, fullBoardSize - homeSize);
    }
  } // ── WIN HOME ──

  Widget _buildWinHome(
    double size,
    AssetTheme theme,
    int rank,
    double boardAngle,
  ) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              theme.getHomeImage(widget.homeArea),
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),
          Center(
            child: Transform.rotate(
              angle: boardAngle, // ← board jitna ghuma, text bhi utna ghuma
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ConstText(
                    text: '#$rank',
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  ConstText(text: '🏆', fontSize: size * 0.2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── LEFT HOME ──
  Widget _buildLeftHome(double size, AssetTheme theme, double boardAngle) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              theme.getHomeImage(widget.homeArea),
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.6)),
          ),
          Center(
            child: Transform.rotate(
              angle: boardAngle, // ← same
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_run,
                    size: size * 0.3,
                    color: Colors.redAccent,
                  ),
                  ConstText(
                    text: 'LEFT',
                    fontSize: size * 0.18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHome(double size, AssetTheme theme) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        theme.getHomeImage(widget.homeArea),
        fit: BoxFit.cover,
      ),
    );
  }
}

class HomePawnAnimated extends StatefulWidget {
  final Piece piece;
  final double size;
  final String pawnImage;
  final Offset startOffset; // sirf start chahiye — wahi pe animate hoga

  const HomePawnAnimated({
    super.key,
    required this.piece,
    required this.size,
    required this.pawnImage,
    required this.startOffset,
  });

  @override
  State<HomePawnAnimated> createState() => _HomePawnAnimatedState();
}

class _HomePawnAnimatedState extends State<HomePawnAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.9,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.8,
          end: 0.5,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_ctrl);

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Positioned(
          left: widget.startOffset.dx,
          top: widget.startOffset.dy,
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: Image.asset(
                widget.pawnImage,
                width: widget.size,
                height: widget.size,
              ),
            ),
          ),
        );
      },
    );
  }
}
