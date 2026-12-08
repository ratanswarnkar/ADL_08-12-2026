import 'dart:ui';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/gift_counting/models/contribution_entry.dart';
import 'package:grandMastii/features/gift_counting/models/leaderboard_entry.dart';
import 'package:grandMastii/features/gift_counting/widgets/contribution_item_widget.dart';
import 'package:grandMastii/features/gift_counting/widgets/leaderboard_item_widget.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Half-screen bottom sheet for gift counting with contribution list and leaderboard
class GiftCountingScreen extends ConsumerStatefulWidget {
  const GiftCountingScreen({super.key});

  @override
  ConsumerState<GiftCountingScreen> createState() => _GiftCountingScreenState();
}

class _GiftCountingScreenState extends ConsumerState<GiftCountingScreen>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _subTabController;

  // Main tabs: Contribution list and Room leaderboard
  int _mainTabIndex = 0;
  
  // Sub tabs: Daily, Weekly, Monthly
  int _subTabIndex = 0;

  // Placeholder data - TODO: Replace with actual API calls
  List<ContributionEntry> _contributionList = [];
  List<LeaderboardEntry> _leaderboardList = [];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 2, vsync: this);
    _subTabController = TabController(length: 3, vsync: this);
    
    _mainTabController.addListener(() {
      if (_mainTabController.indexIsChanging) {
        setState(() {
          _mainTabIndex = _mainTabController.index;
        });
      }
    });

    _subTabController.addListener(() {
      if (_subTabController.indexIsChanging) {
        setState(() {
          _subTabIndex = _subTabController.index;
        });
      }
    });

    // Load initial data
    _loadData();
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _subTabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // TODO: Replace with actual API calls based on selected tabs
    // For now, using placeholder data
    setState(() {
      _contributionList = [];
      _leaderboardList = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColor.activeBlue.withValues(alpha: 0.95),
                AppColor.bottomNavDarkBg.withValues(alpha: 0.98),
              ],
            ),
            // border: Border(
            //   top: BorderSide(
            //     color: const Color(0xFF8B4513), // Brown color
            //     width: 2,
            //   ),
            // ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 20,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              // Main tabs (2 tabs)
              _buildMainTabs(context),
              AppSpacing.sizedBoxSm,
              // Sub tabs (3 tabs)
              _buildSubTabs(context),
              AppSpacing.sizedBoxSm,
              // Content
              Expanded(
                child: _buildContent(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainTabs(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _buildMainTab(
              context,
              label: 'Contribution list of this room',
              index: 0,
            ),
          ),
          AppSpacing.sizedBoxSm,
          Expanded(
            child: _buildMainTab(
              context,
              label: 'Room leaderboard',
              index: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTab(BuildContext context, {required String label, required int index}) {
    final isSelected = _mainTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _mainTabIndex = index;
        });
        _mainTabController.animateTo(index);
        _loadData();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGradientText(
              gradientType: isSelected
                  ? AppGradientType.gold
                  : AppGradientType.whiteGray,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 16,
              label,
              textAlign: TextAlign.center,
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 3,
                width: 30, // Approximate width based on text length
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFFFF), // pure white
                      Color(0xCCF5F6F8), // ultra light gray
                      Color(0xaaE9EDF2), // soft gray
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubTabs(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _buildSubTab(context, label: 'Daily', index: 0),
          ),
          AppSpacing.sizedBoxSm,
          Expanded(
            child: _buildSubTab(context, label: 'Weekly', index: 1),
          ),
          AppSpacing.sizedBoxSm,
          Expanded(
            child: _buildSubTab(context, label: 'Monthly', index: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTab(BuildContext context, {required String label, required int index}) {
    final isSelected = _subTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _subTabIndex = index;
        });
        _subTabController.animateTo(index);
        _loadData();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGradientText(
              gradientType: isSelected
                  ? AppGradientType.gold
                  : AppGradientType.whiteGray,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 14,
              label,
              textAlign: TextAlign.center,
            ),
            // AppText(
            //   label,
            //   style: TextStyles.body(context).copyWith(
            //     color: isSelected ? AppColor.white : AppColor.white.withValues(alpha: 0.6),
            //     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            //   ),
            //   textAlign: TextAlign.center,
            // ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 2,
                width: 20, // Approximate width based on text length
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFFFFF), // pure white
                        Color(0xCCF5F6F8), // ultra light gray
                        Color(0xaaE9EDF2), // soft gray
                      ],
                      stops: [0.0, 0.5, 1.0],
    ),
                  // color: AppColor.white,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_mainTabIndex == 0) {
      // Contribution list
      return _buildContributionList(context);
    } else {
      // Room leaderboard
      return _buildLeaderboard(context);
    }
  }

  Widget _buildContributionList(BuildContext context) {
    if (_contributionList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.card_giftcard,
                size: 64,
                color: AppColor.white.withValues(alpha: 0.5),
              ),
              AppSpacing.sizedBoxMd,
              AppText(
                'No one has guarded this room yet, hurry up and send a small gift to the owner!!',
                style: TextStyles.body1(context).copyWith(
                  color: AppColor.white.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: _contributionList.length,
      itemBuilder: (context, index) {
        return ContributionItemWidget(entry: _contributionList[index]);
      },
    );
  }

  Widget _buildLeaderboard(BuildContext context) {
    final currentUser = ref.watch(localUserProvider).value;
    final currentUserId = currentUser?.id;

    if (_leaderboardList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.emoji_events,
                size: 64,
                color: AppColor.white.withValues(alpha: 0.5),
              ),
              AppSpacing.sizedBoxMd,
              AppText(
                'No leaderboard data available',
                style: TextStyles.body(context).copyWith(
                  color: AppColor.white.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Separate current user entry if exists
    final currentUserEntry = _leaderboardList.firstWhere(
      (entry) => entry.userId == currentUserId,
      orElse: () => LeaderboardEntry(
        userId: currentUserId ?? 0,
        name: currentUser?.name ?? 'You',
        avatarUrl: currentUser?.avatarUrl,
        score: 0,
        rank: _leaderboardList.length + 1,
      ),
    );

    final otherEntries = _leaderboardList.where(
      (entry) => entry.userId != currentUserId,
    ).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: otherEntries.length + (currentUserEntry.userId != 0 ? 1 : 0),
      itemBuilder: (context, index) {
        // Show current user at the bottom
        if (index == otherEntries.length && currentUserEntry.userId != 0) {
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: LeaderboardItemWidget(
              entry: currentUserEntry,
              isCurrentUser: true,
            ),
          );
        }

        return LeaderboardItemWidget(
          entry: otherEntries[index],
          isCurrentUser: false,
        );
      },
    );
  }
}
