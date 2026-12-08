import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/family.dart';
import 'package:grandMastii/features/family/models/family_member.dart';
import 'package:grandMastii/features/family/providers/family_list_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

/// Formats EXP for display (e.g. "18.19 M", "1.03 M", "412.30 k")
String _formatExp(int value) {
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

class TopFamiliesOfMonthScreen extends ConsumerStatefulWidget {
  const TopFamiliesOfMonthScreen({super.key});

  @override
  ConsumerState<TopFamiliesOfMonthScreen> createState() =>
      _TopFamiliesOfMonthScreenState();
}

class _TopFamiliesOfMonthScreenState
    extends ConsumerState<TopFamiliesOfMonthScreen> {
  Timer? _countdownTimer;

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
    final familyListAsync = ref.watch(familyListWithRefreshProvider);
    final currentUser = ref.watch(localUserProvider).value;
    final profileAsync = currentUser != null
        ? ref.watch(visitedUserProfileResponseProvider(currentUser.id))
        : const AsyncValue.data(null);
    final profileFamilyDetails = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;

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
                title: 'Top Families of the Month',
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

              AppText(
                _getCountdownText(),
                fontSize: 11,
                color: AppColor.white.withValues(alpha: 0.7),
              ),
              SizedBox(height: AppSpacing.sm),
              Expanded(
                child: familyListAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColor.primary),
                  ),
                  error: (err, _) => Center(
                    child: AppText(
                      'Failed to load families',
                      fontSize: 14,
                      color: AppColor.white.withValues(alpha: 0.8),
                    ),
                  ),
                  data: (result) {
                    final families = [...result.families];
                    families.sort((a, b) => b.expPoints.compareTo(a.expPoints));
                    final familyMembers = families
                        .asMap()
                        .entries
                        .map((e) => FamilyMember.fromFamily(e.value, e.key + 1))
                        .toList();
                    final topThree = familyMembers.take(3).toList();
                    final rest = familyMembers.length > 3
                        ? familyMembers.sublist(3)
                        : <FamilyMember>[];

                    final myFamilyId = currentUser?.familyId;
                    final myIndex = myFamilyId != null
                        ? families.indexWhere((f) => f.id == myFamilyId)
                        : -1;
                    final myRank = myIndex >= 0 ? myIndex + 1 : 0;
                    FamilyMember? myFamilyMember = myIndex >= 0
                        ? familyMembers[myIndex]
                        : null;
                    Family? myFamilyForNav =
                        myIndex >= 0 && families.length > myIndex
                        ? families[myIndex]
                        : null;

                    // If user's family not in list but they have joined one, use profile FamilyDetails
                    if (myFamilyMember == null &&
                        myFamilyId != null &&
                        profileFamilyDetails != null &&
                        profileFamilyDetails.familyId == myFamilyId) {
                      final familyFromProfile = Family.fromJson(
                        profileFamilyDetails.toFamilyJson(),
                      );
                      myFamilyMember = FamilyMember.fromFamily(
                        familyFromProfile,
                        myRank > 0 ? myRank : 0,
                      );
                      myFamilyForNav = familyFromProfile;
                    }

                    if (families.isEmpty) {
                      return Center(
                        child: AppText(
                          'No families available',
                          fontSize: 14,
                          color: AppColor.white.withValues(alpha: 0.6),
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        SingleChildScrollView(
                          padding: EdgeInsets.only(
                            left: AppSpacing.md,
                            right: AppSpacing.md,
                            bottom: 100,
                          ),
                          child: Column(
                            children: [
                              _buildPodium(topThree, families),
                              SizedBox(height: AppSpacing.lg),
                              ...rest.asMap().entries.map((e) {
                                final family = families.length > e.key + 3
                                    ? families[e.key + 3]
                                    : null;
                                return _buildFamilyRankRow(
                                  e.value,
                                  e.key + 4,
                                  family: family,
                                );
                              }),
                            ],
                          ),
                        ),
                        if (myFamilyMember != null && myFamilyId != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: ScreenSize.width * 0.04,
                                vertical: AppSpacing.sm,
                              ),
                              // padding:
                              //     EdgeInsets.symmetric(
                              //       horizontal: AppSpacing.md,
                              //       vertical: AppSpacing.sm,
                              //     ).copyWith(
                              //       bottom:
                              //           AppSpacing.bottomPad(context) +
                              //           AppSpacing.sm,
                              //     ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    const Color(
                                      0xFF0D2A22,
                                    ).withValues(alpha: 0.95),
                                    const Color(
                                      0xFF0D1F17,
                                    ).withValues(alpha: 0.95),
                                  ],
                                ),
                                border: Border(
                                  top: BorderSide(
                                    color: AppColor.gold.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: _buildFamilyRankRow(
                                myFamilyMember,
                                myRank > 0 ? myRank : 0,
                                family: myFamilyForNav,
                                isHighlight: true,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPodium(List<FamilyMember> topThree, List<Family> families) {
    final screenWidth = ScreenSize.width;
    const firstW = 0.52;
    const firstH = 0.52;
    const secondW = 0.28;
    const secondH = 0.4;
    const thirdW = 0.30;
    const thirdH = 0.37;
    const lowerOffset = 0.05;

    return SizedBox(
      height: screenWidth * 0.6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (topThree.length > 1 && families.length > 1)
            Positioned(
              left: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () {
                  final user = ref.read(localUserProvider).value;
                  context.push(
                    RoutePath.familyDetailScreen,
                    extra: {
                      ...families[1].toJson(),
                      'is_own_family': user?.familyId == families[1].id,
                    },
                  );
                },
                child: _buildPodiumItem(
                  topThree[1],
                  2,
                  Assets.assets.images.family.purplePank.path,
                  screenWidth * secondW + 10,
                  screenWidth * secondH,
                ),
              ),
            ),
          if (topThree.length > 2 && families.length > 2)
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () {
                  final user = ref.read(localUserProvider).value;
                  context.push(
                    RoutePath.familyDetailScreen,
                    extra: {
                      ...families[2].toJson(),
                      'is_own_family': user?.familyId == families[2].id,
                    },
                  );
                },
                child: _buildPodiumItem(
                  topThree[2],
                  3,
                  Assets.assets.images.family.redPank.path,
                  screenWidth * thirdW + 10,
                  screenWidth * thirdH,
                ),
              ),
            ),
          if (topThree.isNotEmpty && families.isNotEmpty)
            Positioned(
              bottom: screenWidth * lowerOffset,
              child: GestureDetector(
                onTap: () {
                  final user = ref.read(localUserProvider).value;
                  context.push(
                    RoutePath.familyDetailScreen,
                    extra: {
                      ...families[0].toJson(),
                      'is_own_family': user?.familyId == families[0].id,
                    },
                  );
                },
                child: _buildPodiumItem(
                  topThree[0],
                  1,
                  Assets.assets.images.family.goldPank.path,
                  screenWidth * firstW + 20,
                  screenWidth * firstH + 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(
    FamilyMember fm,
    int rank,
    String medalImage,
    double imageWidth,
    double imageHeight,
  ) {
    return SizedBox(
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
                    child: fm.avatarUrl != null && fm.avatarUrl!.isNotEmpty
                        ? CachedImage(
                            imageUrl: fm.avatarUrl!,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: AppColor.white.withValues(alpha: 0.2),
                            child: Icon(
                              Icons.groups,
                              color: AppColor.white,
                              size: 24,
                            ),
                          ),
                  ),
                ),
              ),
              Positioned(
                bottom: imageHeight * 0.38,
                child: SizedBox(
                  width: ScreenSize.width * 0.18,
                  child: AppText(
                    fm.name,
                    fontSize: 10,
                    color: AppColor.white,
                    fontWeight: FontWeight.w800,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Positioned(
                bottom: imageHeight * 0.22,
                child: Container(
                  // width: ScreenSize.width * 0.15,
                  decoration: BoxDecoration(
                    gradient: AppColor.goldGradient,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: Colors.white, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.orange.shade400, size: 12),
                      SizedBox(width: 4),
                      AppText(
                        _formatExp(fm.exp.toInt()),
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyRankRow(
    FamilyMember fm,
    int rank, {
    Family? family,
    bool isHighlight = false,
  }) {
    return GestureDetector(
      onTap: family != null
          ? () {
              final user = ref.read(localUserProvider).value;
              context.push(
                RoutePath.familyDetailScreen,
                extra: {
                  ...family.toJson(),
                  'is_own_family': user?.familyId == family.id,
                },
              );
            }
          : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isHighlight
              ? AppColor.gold.withValues(alpha: 0.15)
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
            // SizedBox(
            //   width: 28,
            //   child: AppText(
            //     rank > 0 ? '$rank' : '—',
            //     fontSize: 14,
            //     color: AppColor.white,
            //     fontWeight: FontWeight.w700,
            //   ),
            // ),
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
                child: fm.avatarUrl != null && fm.avatarUrl!.isNotEmpty
                    ? CachedImage(imageUrl: fm.avatarUrl!, fit: BoxFit.cover)
                    : Container(
                        color: AppColor.white.withValues(alpha: 0.2),
                        child: Icon(
                          Icons.groups,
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
                  if (fm.familyTag != null && fm.familyTag!.isNotEmpty)
                    AppText(
                      fm.familyTag!,
                      fontSize: 10,
                      color: AppColor.white.withValues(alpha: 0.7),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  AppText(
                    fm.name,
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
                  _formatExp(fm.exp.toInt()),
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
