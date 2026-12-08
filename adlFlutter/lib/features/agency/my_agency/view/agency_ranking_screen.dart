import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/agency/my_agency/models/agency_leaderboard_entry.dart';
import 'package:grandMastii/features/agency/my_agency/providers/agency_leaderboard_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

import '../../../../core/utils/assets_const.dart' show Graphics;

class AgencyRankingScreen extends ConsumerStatefulWidget {
  const AgencyRankingScreen({super.key});

  @override
  ConsumerState<AgencyRankingScreen> createState() =>
      _AgencyRankingScreenState();
}

class _AgencyRankingScreenState extends ConsumerState<AgencyRankingScreen> {
  int _selectedTab = 0;
  Timer? _timer;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      ref.read(agencyLeaderboardProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaderboardState = ref.watch(agencyLeaderboardProvider);
    final currentUser = ref.watch(localUserProvider).value;
    final myAgencyId = currentUser?.myAgency?.id ?? currentUser?.agencyId;
    final joinedAgencyName = (currentUser?.myAgency?.agencyName ?? '').trim();
    final joinedAgencyAvatar = (currentUser?.myAgency?.avatarUrl ?? '').trim();
    final hasJoinedAgency = myAgencyId != null && myAgencyId > 0;

    final entries = leaderboardState.entries;
    final isInitialLoading =
        leaderboardState.isLoading && entries.isEmpty;
    final error = leaderboardState.error;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              Assets.assets.images.family.familyBackgrounf.path,
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(agencyLeaderboardProvider.notifier).refresh(),
            child: isInitialLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null && entries.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 120),
                      const Icon(
                        Icons.error_outline,
                        color: Colors.white70,
                        size: 42,
                      ),
                      const SizedBox(height: 12),
                      AppText(
                        error,
                        textAlign: TextAlign.center,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: OutlinedButton(
                          onPressed: () => ref
                              .read(agencyLeaderboardProvider.notifier)
                              .refresh(),
                          child: const Text('Retry'),
                        ),
                      ),
                    ],
                  )
                : Builder(
                    builder: (context) {
                      final topThree = entries.take(3).toList();
                      final rest =entries;
                      //  entries.length > 3
                      //     ? entries.sublist(3)
                      //     : <AgencyLeaderboardEntry>[];
                      AgencyLeaderboardEntry? myRank;
                      if (myAgencyId != null) {
                        for (final item in entries) {
                          if (item.agencyId == myAgencyId) {
                            myRank = item;
                            break;
                          }
                        }
                      }

                      return Stack(
                        children: [
                          ListView(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.only(
                              left: 14,
                              right: 14,
                              bottom: hasJoinedAgency ? 102 : 18,
                            ),
                            children: [
                              const SizedBox(height: 4),
                              _buildHeader(context),
                              const SizedBox(height: 10),
                              Center(
                                child: AppText(
                                  _countdownText(),
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (topThree.isNotEmpty) _buildPodium(topThree),
                              const SizedBox(height: 10),
                              if (entries.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.only(top: 40),
                                  child: AppText(
                                    'No ranking data yet',
                                    textAlign: TextAlign.center,
                                    color: Colors.white70,
                                  ),
                                ),
                              ...rest.map(
                                (entry) => _buildRankRow(
                                  entry: entry,
                                  behindTop: _behindTop(entries, entry),
                                ),
                              ),
                              if (leaderboardState.isLoadingMore)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              if (!leaderboardState.hasMore &&
                                  rest.isNotEmpty)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 12),
                                  child: AppText(
                                    'End of leaderboard',
                                    textAlign: TextAlign.center,
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          if (hasJoinedAgency)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: _buildBottomJoinedAgencyBar(
                                rankLabel: myRank?.rank.toString() ?? '--',
                                agencyName:
                                    myRank?.agencyName ??
                                    (joinedAgencyName.isNotEmpty
                                        ? joinedAgencyName
                                        : 'My Agency'),
                                imageUrl: (myRank?.ownerImage ?? '').isNotEmpty
                                    ? myRank!.ownerImage
                                    : joinedAgencyAvatar,
                                amountText: myRank != null
                                    ? _formatEarning(myRank.totalEarning)
                                    : '0',
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),
        const Expanded(
          child: AppText(
            'Agency Rank',
            textAlign: TextAlign.center,
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(child: _tabButton('Weekly', 0)),
          Expanded(child: _tabButton('Monthly', 1)),
        ],
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final selected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF2D9A9) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: AppText(
          title,
          textAlign: TextAlign.center,
          color: selected ? Colors.black87 : Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildPodium(List<AgencyLeaderboardEntry> topThree) {
    final first = topThree.isNotEmpty ? topThree.first : null;
    final second = topThree.length > 1 ? topThree[1] : null;
    final third = topThree.length > 2 ? topThree[2] : null;

    return SizedBox(
      height: ScreenSize.width * 0.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (second != null)
            Positioned(
              left: 0,
              bottom: 0,
              child: _PodiumCard(
                entry: second,
                imagePath: Assets.assets.images.family.purplePank.path,
                width: ScreenSize.width * 0.3,
                height: ScreenSize.width * 0.35,
              ),
            ),
          if (third != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: _PodiumCard(
                entry: third,
                imagePath: Assets.assets.images.family.redPank.path,
                width: ScreenSize.width * 0.3,
                height: ScreenSize.width * 0.33,
              ),
            ),
          if (first != null)
            Positioned(
              bottom: 20,
              child: _PodiumCard(
                entry: first,
                imagePath: Assets.assets.images.family.goldPank.path,
                width: ScreenSize.width * 1,
                height: ScreenSize.width * 0.44,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRankRow({
    required AgencyLeaderboardEntry entry,
    required String behindTop,
    bool isHighlight = false,
    String? prefixLabel,
  }) {
    final rankLabel = prefixLabel ?? entry.rank.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isHighlight
            ? AppColor.gold.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlight
              ? AppColor.gold.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: AppText(
              rankLabel,
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          CachedCircleAvatar(imageUrl: entry.ownerImage, radius: 22),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              entry.agencyName,
              color: Colors.white,
              fontWeight: FontWeight.w700,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Image.asset(Graphics.goldCoinIcon, scale: 20),
              const SizedBox(width: AppSpacing.sm),
              AppText(
                _formatEarning(entry.totalEarning),
                color: const Color(0xFFE9C385),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomJoinedAgencyBar({
    required String rankLabel,
    required String agencyName,
    required String imageUrl,
    required String amountText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF2A140A).withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: AppColor.gold.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: AppText(
              rankLabel,
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          CachedCircleAvatar(imageUrl: imageUrl, radius: 20),
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              agencyName,
              color: Colors.white,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          AppText(
            amountText,
            color: const Color(0xFFE9C385),
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ],
      ),
    );
  }

  String _countdownText() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final target = _selectedTab == 0 ? _endOfWeekUtc3() : _endOfMonthUtc3();
    var diff = target.difference(now);
    if (diff.isNegative) diff = Duration.zero;

    final days = diff.inDays;
    final h = (diff.inHours % 24).toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return 'Countdown GMT+3: ${days}days $h:$m:$s';
  }

  DateTime _endOfWeekUtc3() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final daysToSunday = DateTime.sunday - now.weekday;
    final endLocal = DateTime(
      now.year,
      now.month,
      now.day + (daysToSunday < 0 ? 0 : daysToSunday),
      23,
      59,
      59,
    );
    return endLocal.subtract(const Duration(hours: 3));
  }

  DateTime _endOfMonthUtc3() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final endLocal = DateTime(
      now.year,
      now.month + 1,
      1,
    ).subtract(const Duration(seconds: 1));
    return endLocal.subtract(const Duration(hours: 3));
  }

  String _behindTop(
    List<AgencyLeaderboardEntry> entries,
    AgencyLeaderboardEntry entry,
  ) {
    final top = entries.isNotEmpty ? entries.first.totalEarning : 0;
    if (entry.rank <= 1) {
      return _formatEarning(entry.totalEarning);
    }
    final gap = (top - entry.totalEarning).clamp(0, double.infinity).toDouble();
    return '₹ ${_formatEarning(gap)}';
  }

  String _formatEarning(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(2)}K';
    }
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}

// class _PodiumCard extends StatelessWidget {
//   final AgencyLeaderboardEntry entry;
//   // final String title;
//   final String imagePath;
//   final double width;
//   final double height;
//
//   const _PodiumCard({
//     required this.entry,
//     // required this.title,
//     required this.imagePath,
//     required this.width,
//     required this.height,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: width,
//       height: height,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Image.asset(
//             imagePath,
//             width: width,
//             height: height,
//             fit: BoxFit.contain,
//           ),
//           // Positioned(
//           //   top: ScreenSize.width * 0.05,
//           //   child: CachedCircleAvatar(imageUrl: entry.ownerImage, radius: 25),
//           // ),
//           Positioned(
//             top: 116,
//             child: SizedBox(
//               width: width * 0.6,
//               child: AppText(
//                 entry.agencyName,
//                 color: Colors.white,
//                 textAlign: TextAlign.center,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//           Positioned(
//             top: 130,
//             child: AppText(
//               _earningLabel(entry.totalEarning),
//               color: const Color(0xFFFFE7A5),
//               fontWeight: FontWeight.w700,
//               fontSize: 12,
//             ),
//           ),
//           Positioned(
//             top: 148,
//             child: AppText(
//               '${entry.totalHosts} Hosts',
//               color: Colors.white70,
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _earningLabel(double value) {
//     if (value >= 1000000) {
//       return '${(value / 1000000).toStringAsFixed(2)}M';
//     }
//     if (value >= 1000) {
//       return '${(value / 1000).toStringAsFixed(2)}K';
//     }
//     return value.toStringAsFixed(0);
//   }
// }
class _PodiumCard extends StatelessWidget {
  final AgencyLeaderboardEntry entry;
  final String imagePath;
  final double width;
  final double height;

  const _PodiumCard({
    required this.entry,
    required this.imagePath,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bool isGold = entry.rank == 1;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Pank Image
          Image.asset(
            imagePath,
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),

          Positioned(
            top: height * (isGold ? 0.16 : 0.12),
            child: CachedCircleAvatar(
              imageUrl: entry.ownerImage,
              radius: isGold ? 32 : 26,
            ),
          ),

          // 2. Agency Name
          Positioned(
            top: height * (isGold ? 0.55 : 0.50),
            child: SizedBox(
              width: width * 0.7,
              child: AppText(
                entry.agencyName,
                color: Colors.white,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                fontWeight: FontWeight.w700,
                fontSize: isGold ? 14 : 12,
              ),
            ),
          ),

          // 3. Earnings Label
          Positioned(
            top: height * (isGold ? 0.62 : 0.61),
            child: Row(
              children: [
                Image.asset(Graphics.goldCoinIcon, scale: 30),
                SizedBox(width: AppSpacing.sm),
                AppText(
                  _earningLabel(entry.totalEarning),
                  color: const Color(0xFFFFE7A5),
                  fontWeight: FontWeight.w800,
                  fontSize: isGold ? 13 : 11,
                ),
              ],
            ),
          ),

          // 4. Hosts Count
          Positioned(
            top: height * (isGold ? 0.73 : 0.72),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: AppText(
                '${entry.totalHosts} Hosts',
                color: Colors.white70,
                fontSize: isGold ? 11 : 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _earningLabel(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }
}
