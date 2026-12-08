// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import '../../../../home/view/home_screen.dart';
import '../../constant/game_helper/game_helper.dart';
import '../../constant/model/player.dart';
import '../../res/const_text.dart';

class GameWinnerPopUp extends StatefulWidget {
  /// Players in rank order (1st, 2nd, ...)
  final List<Player> ranked;

  /// Players who haven't finished yet (edge case)
  final List<Player> unranked;

  /// Players who left mid-game
  final List<Player> leftPlayers;

  /// Rank of a player — caller provides this function
  /// Offline: (p) => game.getRankOf(p.color)
  /// Online:  (p) => game.getRankOf(p.color)  ← same now (unified model)
  final int? Function(Player) getRank;

  /// Optional payout for the winner (coins). Shown when > 0.
  final int? winAmount;

  /// Optional prize pool. Shown when > 0.
  final int? prizePool;

  /// Per-player payouts keyed by player id.
  final int? Function(Player)? getWinAmount;

  /// Show HOST badge next to name (online only)
  final bool showHostBadge;

  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;

  final VoidCallback? onHome;

  const GameWinnerPopUp({
    super.key,
    required this.ranked,
    required this.unranked,
    required this.leftPlayers,
    required this.getRank,
    required this.onHome,

    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
    this.showHostBadge = false,
    this.winAmount,
    this.prizePool,
    this.getWinAmount,
  });

  @override
  State<GameWinnerPopUp> createState() => _GameWinnerPopUpState();
}

class _GameWinnerPopUpState extends State<GameWinnerPopUp>
    with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: Colors.black.withAlpha(150),
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A3A7A), Color(0xFF0D1E4A)],
                ),
                border: Border.all(
                  color: const Color(0xFF3D72C8).withAlpha(110),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E88E5).withAlpha(60),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Trophy header ──
                  _buildHeader(),

                  Divider(color: Colors.white.withAlpha(20), height: 1),

                  // ── Rankings ──
                  _buildRankings(),

                  SizedBox(height: ScreenSize.height * 0.012),
                  Divider(color: Colors.white.withAlpha(10), height: 1),

                  // ── Buttons ──
                  _buildButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        gradient: LinearGradient(
          colors: [const Color(0xFFFFD700).withAlpha(30), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          const ConstText(text: '🏆', fontSize: 48),
          const SizedBox(height: 6),
          const ConstText(
            text: 'GAME OVER',
            color: Color(0xFFFFD700),
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
          if (widget.ranked.isNotEmpty)
            ConstText(
              text: '${widget.ranked.first.name} wins!',
              color: Colors.white.withAlpha(120),
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          if (_headerMetaText != null) ...[
            const SizedBox(height: 6),
            ConstText(
              text: _headerMetaText!,
              color: const Color(0xFFFFD700).withAlpha(200),
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ],
        ],
      ),
    );
  }

  String? get _headerMetaText {
    final parts = <String>[];
    if (widget.ranked.isNotEmpty) {
      final rank = widget.getRank(widget.ranked.first);
      if (rank != null) parts.add('Rank #$rank');
    }
    if (widget.winAmount != null && widget.winAmount! > 0) {
      parts.add('+${widget.winAmount} coins');
    }
    if (widget.prizePool != null && widget.prizePool! > 0) {
      parts.add('Pool ${widget.prizePool}');
    }
    if (parts.isEmpty) return null;
    return parts.join('  •  ');
  }

  Widget _buildRankings() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstText(
            text: 'RANKINGS',
            color: Colors.white.withAlpha(80),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
          SizedBox(height: ScreenSize.height * 0.01),

          ...widget.ranked.map(
            (p) => _RankRow(
              player: p,
              rank: widget.getRank(p),
              completedCount: p.pieces.where((pc) => pc.isCompleted).length,
              totalPieces: 4,
              showHostBadge: widget.showHostBadge,
              winAmount: widget.getWinAmount?.call(p),
            ),
          ),

          ...widget.unranked.map(
            (p) => _RankRow(
              player: p,
              rank: null,
              completedCount: p.pieces.where((pc) => pc.isCompleted).length,
              totalPieces: 4,
              showHostBadge: widget.showHostBadge,
            ),
          ),

          if (widget.leftPlayers.isNotEmpty) ...[
            // SizedBox(height: ScreenSize.height * 0.01),
            Divider(color: Colors.white.withAlpha(20)),
            SizedBox(height: ScreenSize.height * 0.01),
            ...widget.leftPlayers.map(
              (p) => _RankRow(
                player: p,
                rank: null,
                completedCount: 0,
                totalPieces: 4,
                isLeft: true,
                showHostBadge: widget.showHostBadge,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Row(
        children: [
          /// ✅ OPTIONAL PRIMARY BUTTON
          if (widget.onPrimary != null &&
              widget.primaryLabel != null &&
              widget.primaryIcon != null) ...[
            Expanded(
              child: GestureDetector(
                onTap: widget.onPrimary,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.primaryIcon!,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        ConstText(
                          text: widget.primaryLabel!,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: ScreenSize.width * 0.015),
          ],

          /// ✅ ALWAYS HOME BUTTON
          Expanded(
            child: GestureDetector(
              onTap: widget.onHome,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white70,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.home_rounded, color: Colors.blue, size: 18),
                      const SizedBox(width: 6),
                      ConstText(
                        text: 'Home',
                        // color: Colors.white.withAlpha(140),
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════

// showHostBadge: online mein true, offline mein false (default)

// ════════════════════════════════════════════════════════════════
class _RankRow extends StatelessWidget {
  final Player player;
  final int? rank;
  final int completedCount;
  final int totalPieces;
  final bool isLeft;
  final bool showHostBadge;
  final int? winAmount;

  const _RankRow({
    required this.player,
    required this.rank,
    required this.completedCount,
    required this.totalPieces,
    this.isLeft = false,
    this.showHostBadge = false,
    this.winAmount,
  });

  @override
  Widget build(BuildContext context) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    final Widget rankBadge = _buildRankBadge();
    String displayName = player.isLocalPlayer ? "You" : player.name;
    if (isLeft) {
      displayName = "$displayName (Left)";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isLeft
            ? Colors.redAccent.withOpacity(0.05)
            : (rank == 1
                  ? const Color(0xFFFFD700).withOpacity(0.08)
                  : Colors.white.withOpacity(0.04)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLeft
              ? Colors.redAccent.withOpacity(0.2)
              : (rank == 1
                    ? const Color(0xFFFFD700).withOpacity(0.3)
                    : color.withOpacity(0.2)),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          rankBadge,
          const SizedBox(width: 12),

          // Color dot
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: isLeft
                  ? []
                  : [BoxShadow(color: color.withOpacity(0.5), blurRadius: 4)],
            ),
          ),
          const SizedBox(width: 8),

          // Name + optional host badge
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    displayName,
                    style: TextStyle(
                      color: isLeft
                          ? Colors.white.withOpacity(0.4)
                          : Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: (rank == 1 || player.isLocalPlayer)
                          ? FontWeight.w800
                          : FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Online: HOST badge
                if (showHostBadge && player.isHost) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const ConstText(
                      text: 'HOST',
                      color: Color(0xFFFFD700),
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Piece completion dots / win amount
          if (!isLeft)
            Row(
              children: [
                if (winAmount != null && winAmount! > 0) ...[
                  ConstText(
                    text: '+$winAmount',
                    color: const Color(0xFFFFD700),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                  const SizedBox(width: 8),
                ],
                ...List.generate(totalPieces, (i) {
                  final done = i < completedCount;
                  return Container(
                    margin: const EdgeInsets.only(left: 3),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? color : color.withAlpha(40),
                      border: Border.all(color: color.withAlpha(90), width: 1),
                    ),
                  );
                }),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildRankBadge() {
    if (isLeft) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(30),
        ),
        child: const Icon(
          Icons.directions_run,
          color: Colors.redAccent,
          size: 16,
        ),
      );
    }
    if (rank == 1) {
      return const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥇', fontSize: 22)),
      );
    }
    if (rank == 2) {
      return const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥈', fontSize: 22)),
      );
    }
    if (rank == 3) {
      return const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥉', fontSize: 22)),
      );
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(20),
      ),
      child: Center(
        child: ConstText(
          text: rank != null ? '#$rank' : '-',
          color: Colors.white.withAlpha(100),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
