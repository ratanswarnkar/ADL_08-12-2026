import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/family.dart';
import 'package:grandMastii/features/family/models/family_details.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

/// Formats contribution/EXP for display (e.g. "18.19 M", "1.03 M", "412.30 k")
String _formatContribution(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(2)} M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(2)} k';
  }
  return value.toString();
}

/// Returns end of current month in UTC+3 for countdown
DateTime _endOfMonthUtc3() {
  final now = DateTime.now();
  return DateTime.utc(
    now.year,
    now.month + 1,
    1,
  ).subtract(const Duration(hours: 3));
}

class FamilyRankingScreen extends ConsumerStatefulWidget {
  final Family family;
  final FamilyDetails? familyDetails;

  const FamilyRankingScreen({
    super.key,
    required this.family,
    this.familyDetails,
  });

  @override
  ConsumerState<FamilyRankingScreen> createState() =>
      _FamilyRankingScreenState();
}

class _FamilyRankingScreenState extends ConsumerState<FamilyRankingScreen> {
  int _selectedTab = 0;
  Timer? _countdownTimer;

  static const List<String> _tabLabels = [
    'Charm Star',
    'Wealth Star',
    'Active star',
  ];

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  List<FamilyDetailsMember> _getSortedMembers() {
    final details = widget.familyDetails;
    if (details == null || details.members.isEmpty) return [];
    final members = [...details.members];
    members.sort((a, b) => b.contribution.compareTo(a.contribution));
    return members;
  }

  String _getCountdownText() {
    final end = _endOfMonthUtc3();
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    var diff = end.difference(now);
    if (diff.isNegative) diff = Duration.zero;
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    return 'Countdown (UTC+3): $days Day ${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final members = _getSortedMembers();
    final topThree = members.take(3).toList();
    final rest = members.length > 3
        ? members.sublist(3)
        : <FamilyDetailsMember>[];
    final currentUser = ref.watch(localUserProvider).value;
    final myIndex = currentUser != null
        ? members.indexWhere((m) => m.userId == currentUser.id)
        : -1;
    final myRank = myIndex >= 0 ? myIndex + 1 : 0;
    final myMemberData = myIndex >= 0 ? members[myIndex] : null;

    return Scaffold(
      body: Container(
        width: ScreenSize.width,
        height: ScreenSize.height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              Assets.assets.images.family.familyBackgrounf.path,
            ),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppAppBar(
                title: 'Top members of the family',
                backgroundColor: Colors.transparent,
                textColor: AppColor.white,
                onTap: () => context.pop(),
                actions: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.help_outline,
                      color: AppColor.white.withValues(alpha: 0.8),
                      size: 22,
                    ),
                  ),
                ],
              ),
              // Tabs
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_tabLabels.length, (i) {
                    final isSelected = _selectedTab == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTab = i),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 4),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColor.gold.withValues(alpha: 0.4)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppColor.gold
                                : AppColor.white.withValues(alpha: 0.4),
                            width: 1,
                          ),
                        ),
                        child: AppText(
                          _tabLabels[i],
                          fontSize: 12,
                          color: AppColor.white,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              AppText(
                _getCountdownText(),
                fontSize: 11,
                color: AppColor.white.withValues(alpha: 0.7),
              ),
              SizedBox(height: AppSpacing.md),
              // Content
              Expanded(
                child: members.isEmpty
                    ? Center(
                        child: AppText(
                          'No member data available',
                          fontSize: 14,
                          color: AppColor.white.withValues(alpha: 0.6),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: AppSpacing.md,
                          right: AppSpacing.md,
                          bottom: 100,
                        ),
                        child: Column(
                          children: [
                            _buildPodium(topThree),
                            SizedBox(height: AppSpacing.lg),
                            ...rest.asMap().entries.map((e) {
                              return _buildRankRow(e.value, e.key + 4);
                            }),
                          ],
                        ),
                      ),
              ),

              // Bottom sticky bar - current user's rank
              Column(
                children: [
                  if (myMemberData != null && myRank > 0)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.only(top: 10, left: 10, right: 10),
                      // padding: EdgeInsets.symmetric(
                      //   horizontal: AppSpacing.md,
                      //   vertical: AppSpacing.sm,
                      // ).copyWith(bottom: AppSpacing.bottomPad(context)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF0D2A22),
                            const Color(0xFF0D1F17),
                          ],
                        ),
                        border: Border(
                          top: BorderSide(
                            color: AppColor.gold.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      child: _buildRankRow(
                        myMemberData,
                        myRank,
                        isHighlight: true,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPodium(List<FamilyDetailsMember> topThree) {
    final screenWidth = ScreenSize.width;
    const firstW = 0.55;
    const firstH = 0.6;
    const secondW = 0.30;
    const secondH = 0.45;
    const thirdW = 0.30;
    const thirdH = 0.4;
    const lowerOffset = 0.05;

    return SizedBox(
      height: screenWidth * 0.65,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (topThree.length > 1)
            Positioned(
              left: 0,
              bottom: 0,
              child: _buildPodiumItem(
                topThree[1],
                2,
                Assets.assets.images.family.purplePank.path,
                screenWidth * secondW + 10,
                screenWidth * secondH,
              ),
            ),
          if (topThree.length > 2)
            Positioned(
              right: 0,
              bottom: 0,
              child: _buildPodiumItem(
                topThree[2],
                3,
                Assets.assets.images.family.redPank.path,
                screenWidth * thirdW + 10,
                screenWidth * thirdH,
              ),
            ),
          if (topThree.isNotEmpty)
            Positioned(
              bottom: screenWidth * lowerOffset,
              child: _buildPodiumItem(
                topThree[0],
                1,
                Assets.assets.images.family.goldPank.path,
                screenWidth * firstW + 20,
                screenWidth * firstH + 20,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(
    FamilyDetailsMember member,
    int rank,
    String medalImage,
    double imageWidth,
    double imageHeight,
  ) {
    return GestureDetector(
      onTap: member.userId > 0
          ? () {
              context.push(
                RoutePath.userProfileVisit,
                extra: {'userId': member.userId},
              );
            }
          : null,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: imageWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: imageWidth,
                  height: imageHeight,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(medalImage),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  bottom: imageHeight * 0.64,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColor.gold.withValues(alpha: 0.8),
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: member.avatar != null && member.avatar!.isNotEmpty
                          ? CachedImage(
                              imageUrl: member.avatar!,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppColor.white.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.person,
                                color: AppColor.white,
                                size: 24,
                              ),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: imageHeight * 0.38,
                  child: Column(
                    children: [
                      if (member.role != null && member.role!.isNotEmpty)
                        AppText(
                          member.role!,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: AppColor.white.withValues(alpha: 0.9),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Container(
                        width: ScreenSize.width * 0.22,
                        child: Center(
                          child: AppText(
                            member.name,
                            fontSize: 12,
                            color: AppColor.white,
                            fontWeight: FontWeight.w800,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: imageHeight * 0.22,
                  child: Container(
                    width: ScreenSize.width * 0.15,
                    decoration: BoxDecoration(
                      gradient: AppColor.goldGradient,
                      border: Border.symmetric(
                        horizontal: BorderSide(color: Colors.white, width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.orange.shade400,
                          size: 12,
                        ),
                        SizedBox(width: 4),
                        AppText(
                          _formatContribution(member.contribution),
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankRow(
    FamilyDetailsMember member,
    int rank, {
    bool isHighlight = false,
  }) {
    return GestureDetector(
      onTap: () {
        context.push(
          RoutePath.userProfileVisit,
          extra: {'userId': member.userId},
        );
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        padding: EdgeInsets.symmetric(
          horizontal: ScreenSize.width * 0.04,
          vertical: ScreenSize.height * 0.01,
        ),
        decoration: BoxDecoration(
          color: isHighlight
              ? AppColor.gold.withValues(alpha: 0.1)
              : AppColor.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlight
                ? AppColor.gold.withValues(alpha: 0.4)
                : AppColor.white.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColor.gold.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: ClipOval(
                child: member.avatar != null && member.avatar!.isNotEmpty
                    ? CachedImage(imageUrl: member.avatar!, fit: BoxFit.cover)
                    : Container(
                        color: AppColor.white.withValues(alpha: 0.2),
                        child: Icon(
                          Icons.person,
                          color: AppColor.white,
                          size: 22,
                        ),
                      ),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (member.role != null && member.role!.isNotEmpty)
                    AppText(
                      member.role!,
                      fontSize: 10,
                      color: AppColor.white.withValues(alpha: 0.7),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  AppText(
                    member.name,
                    fontSize: 14,
                    color: AppColor.white,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.orange.shade400, size: 14),
                SizedBox(width: 4),
                AppText(
                  _formatContribution(member.contribution),
                  fontSize: 13,
                  color: Colors.orange.shade300,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
