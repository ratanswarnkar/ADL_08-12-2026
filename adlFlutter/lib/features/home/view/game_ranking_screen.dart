import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart' show AppColors;
import '../providers/game_ranking_provider.dart';

// ─────────────────────────────────────────────
// MAIN PAGE
// ─────────────────────────────────────────────

class GameLeaderboardPage extends ConsumerWidget {
  const GameLeaderboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLeaderboard = ref.watch(leaderboardListProvider);
    final filter = ref.watch(lbFilterProvider);
    final type = ref.watch(lbTypeProvider);

    final Color accentColor = type == 'ludo' ? AppColors.ludo : AppColors.chess;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header (white bg) ──────────────────
            const _LeaderboardHeader(),

            // ── Ludo / Chess Tab ──────────────────
            _GameTabBar(currentType: type),

            // ── Daily / Weekly Filter ─────────────
            const SizedBox(height: 14),
            _FilterRow(currentFilter: filter, accentColor: accentColor),
            const SizedBox(height: 6),

            // ── Content ───────────────────────────
            Expanded(
              child: asyncLeaderboard.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: accentColor),
                ),
                error: (err, _) => _ErrorView(message: err.toString()),
                data: (users) {
                  if (users.isEmpty) return const _EmptyView();

                  final top3 = users.take(3).toList();
                  final rest = users.skip(3).toList();

                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      // Orange podium section — blends into white list
                      _TopThreeSection(
                        users: top3,
                        accentColor: accentColor,
                        gameType: type,
                      ),

                      // White list section (4th onwards)
                      if (rest.isNotEmpty)
                        _RankingList(users: rest, accentColor: accentColor),

                      const SizedBox(height: 30),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HEADER
// ─────────────────────────────────────────────

class _LeaderboardHeader extends StatelessWidget {
  const _LeaderboardHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black87,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Game Ranking',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          const Icon(Icons.help_outline, color: Colors.black38, size: 22),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// GAME TAB BAR  (Ludo | Chess)
// ─────────────────────────────────────────────

class _GameTabBar extends ConsumerWidget {
  final String currentType;
  const _GameTabBar({required this.currentType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _TabItem(
            label: 'Ludo Ranking',
            emoji: '🎲',
            value: 'ludo',
            isSelected: currentType == 'ludo',
            selectedColor: AppColors.ludo,
          ),
          _TabItem(
            label: 'Chess Ranking',
            emoji: '♟️',
            value: 'chess',
            isSelected: currentType == 'chess',
            selectedColor: AppColors.chess,
          ),
        ],
      ),
    );
  }
}

class _TabItem extends ConsumerWidget {
  final String label;
  final String emoji;
  final String value;
  final bool isSelected;
  final Color selectedColor;

  const _TabItem({
    required this.label,
    required this.emoji,
    required this.value,
    required this.isSelected,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(lbTypeProvider.notifier).state = value,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isSelected ? selectedColor : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: selectedColor.withOpacity(0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FILTER ROW  (Daily | Weekly)
// ─────────────────────────────────────────────

class _FilterRow extends ConsumerWidget {
  final String currentFilter;
  final Color accentColor;
  const _FilterRow({required this.currentFilter, required this.accentColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _FilterPill(
            label: 'Daily',
            icon: Icons.today_rounded,
            isSelected: currentFilter == 'day',
            accentColor: accentColor,
            onTap: () => ref.read(lbFilterProvider.notifier).state = 'day',
          ),
          const SizedBox(width: 10),
          _FilterPill(
            label: 'Weekly',
            icon: Icons.date_range_rounded,
            isSelected: currentFilter == 'week',
            accentColor: accentColor,
            onTap: () => ref.read(lbFilterProvider.notifier).state = 'week',
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : Colors.black45,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black54,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TOP THREE SECTION  (Orange gradient → white)
// ─────────────────────────────────────────────

class _TopThreeSection extends StatelessWidget {
  final List<dynamic> users;
  final Color accentColor;
  final String gameType;

  const _TopThreeSection({
    required this.users,
    required this.accentColor,
    required this.gameType,
  });

  static const _orangeTop = Color(0xFFEA580C);
  static const _orangeMid = Color(0xFFF97316);
  static const _orangeBottom = Color(0xFFFB923C);

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const SizedBox.shrink();

    final first = users[0];
    final second = users.length > 1 ? users[1] : null;
    final third = users.length > 2 ? users[2] : null;

    return Stack(
      children: [
        // ── Orange gradient background (top part only) ──
        Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_orangeTop, _orangeMid, _orangeBottom],
                ),
              ),
              child: Stack(
                children: [
                  // Confetti decorations
                  ..._confettiDots(),
                  // Game emoji centered at top
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        gameType == 'chess' ? '♟️' : '🎲',
                        style: const TextStyle(fontSize: 40),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // White area below (list background continues)
            Container(height: 100, color: Colors.white),
          ],
        ),

        // ── White rounded card overlapping both zones ──
        Positioned(
          left: 0,
          right: 0,
          top: 100, // overlaps orange at top, sits on white below
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // ── 2nd — left ──
                if (second != null)
                  Expanded(
                    child: _CircleRankCard(
                      user: second,
                      rank: 2,
                      ringColor: AppColors.silver,
                      avatarRadius: 36,
                      isFirst: false,
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),

                // ── 1st — center, taller ──
                Expanded(
                  child: Transform.translate(
                    offset: const Offset(0, -28),
                    child: _CircleRankCard(
                      user: first,
                      rank: 1,
                      ringColor: AppColors.gold,
                      avatarRadius: 48,
                      isFirst: true,
                    ),
                  ),
                ),

                // ── 3rd — right ──
                if (third != null)
                  Expanded(
                    child: _CircleRankCard(
                      user: third,
                      rank: 3,
                      ringColor: AppColors.bronze,
                      avatarRadius: 32,
                      isFirst: false,
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _confettiDots() {
    const spots = [
      (20.0, 12.0, 10.0, 8.0),
      (50.0, 50.0, 8.0, 8.0),
      (15.0, 80.0, 12.0, 6.0),
      (310.0, 10.0, 9.0, 9.0),
      (340.0, 55.0, 7.0, 11.0),
      (295.0, 85.0, 11.0, 7.0),
    ];
    return spots
        .map(
          (s) => Positioned(
            left: s.$1,
            top: s.$2,
            child: Container(
              width: s.$3,
              height: s.$4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        )
        .toList();
  }
}

// ─────────────────────────────────────────────
// CIRCLE RANK CARD  (each of top-3)
// ─────────────────────────────────────────────

class _CircleRankCard extends StatelessWidget {
  final dynamic user;
  final int rank;
  final Color ringColor;
  final double avatarRadius;
  final bool isFirst;

  const _CircleRankCard({
    required this.user,
    required this.rank,
    required this.ringColor,
    required this.avatarRadius,
    required this.isFirst,
  });

  String get _medal {
    if (rank == 1) return '👑';
    if (rank == 2) return '🥈';
    return '🥉';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Crown / medal above
        Text(_medal, style: TextStyle(fontSize: isFirst ? 28 : 20)),
        const SizedBox(height: 4),

        // Avatar with colored ring + glow + rank badge
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: (avatarRadius * 2) + 8,
              height: (avatarRadius * 2) + 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ringColor,
                  width: isFirst ? 3.5 : 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: ringColor.withOpacity(0.45),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),

            // Avatar
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: const Color(0xFFE5E7EB),
              backgroundImage: NetworkImage(user.avatarUrl),
              onBackgroundImageError: (_, __) {},
            ),

            // Small rank badge bottom-center of avatar
            Positioned(
              bottom: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: ringColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: ringColor.withOpacity(0.5), blurRadius: 6),
                  ],
                ),
                child: Text(
                  '$rank',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Name
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            user.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.black87,
              fontSize: isFirst ? 13 : 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        const SizedBox(height: 6),

        // Wins pill — matching screenshot style
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFED7AA), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏆', style: TextStyle(fontSize: 10)),
              const SizedBox(width: 4),
              Text(
                '${user.totalWins}',
                style: const TextStyle(
                  color: Color(0xFFC2410C),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// RANKING LIST  (4th onwards)
// ─────────────────────────────────────────────

class _RankingList extends StatelessWidget {
  final List<dynamic> users;
  final Color accentColor;

  const _RankingList({required this.users, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: users
          .map((u) => _RankListTile(user: u, accentColor: accentColor))
          .toList(),
    );
  }
}

class _RankListTile extends StatelessWidget {
  final dynamic user;
  final Color accentColor;
  const _RankListTile({required this.user, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
      ),
      child: Row(
        children: [
          // Rank number
          SizedBox(
            width: 28,
            child: Text(
              '${user.ranking}',
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE5E7EB),
            backgroundImage: NetworkImage(user.avatarUrl),
            onBackgroundImageError: (_, __) {},
          ),
          const SizedBox(width: 14),

          // Name + stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${user.totalWins}W  •  ${user.totalMatches} Matches',
                  style: const TextStyle(color: Colors.black38, fontSize: 11),
                ),
              ],
            ),
          ),

          // Trophy + win %
          Row(
            children: [
              Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: 20),
              const SizedBox(width: 4),
              Text(
                '${user.winPercentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STATE WIDGETS
// ─────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.black26, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Failed to load data',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(color: Colors.black38, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No rankings yet',
        style: TextStyle(color: Colors.black45, fontSize: 15),
      ),
    );
  }
}
