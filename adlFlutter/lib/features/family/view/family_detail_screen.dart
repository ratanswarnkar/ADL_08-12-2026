import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/family/models/add_family_member_request.dart';
import 'package:grandMastii/features/family/models/family.dart';
import 'package:grandMastii/features/family/models/family_details.dart';
import 'package:grandMastii/features/family/models/quit_family_request.dart';
import 'package:grandMastii/features/family/repository/quit_family_repository.dart';
import 'package:grandMastii/features/family/providers/add_family_member_provider.dart';
import 'package:grandMastii/features/family/providers/family_list_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/features/profile/repository/profile_repository.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/bottom_navigation/controller/bottom_nav_controller.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/family/models/family_task.dart';
import 'package:grandMastii/features/family/models/family_post.dart';
import 'package:grandMastii/features/family/providers/family_posts_provider.dart';
import 'package:grandMastii/features/family/repository/family_posts_repository.dart';
import 'package:grandMastii/features/family/models/update_family_announcement_request.dart';
import 'package:grandMastii/features/family/providers/update_family_provider.dart';
import '../widgets/family_banner_slider.dart';

class FamilyDetailScreen extends ConsumerStatefulWidget {
  final Family family;
  final bool isOwnFamily;

  const FamilyDetailScreen({
    super.key,
    required this.family,
    this.isOwnFamily = false,
  });

  @override
  ConsumerState<FamilyDetailScreen> createState() => _FamilyDetailScreenState();
}

class _FamilyDetailScreenState extends ConsumerState<FamilyDetailScreen> {
  int _selectedTab = 0;
  final FamilyPostsRepository _familyPostsRepository = FamilyPostsRepository();
  final Set<int> _locallyLikedPostIds = <int>{};

  static const String _kMenuSettings = 'settings';
  static const String _kMenuQuit = 'quit';

  String? _updatedFamilyName;
  String? _updatedFamilyLogo;

  bool _isPostLiked(FamilyPost post) {
    return post.isLiked || _locallyLikedPostIds.contains(post.id);
  }

  int _computeDisplayedLikes(FamilyPost post) {
    final base = post.likesCount;
    final serverLiked = post.isLiked;
    final localLiked = _locallyLikedPostIds.contains(post.id);

    if (localLiked && !serverLiked) return base + 1;
    if (!localLiked && serverLiked) return base - 1;
    return base;
  }

  Future<void> _onToggleFamilyPostLike(FamilyPost post) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) return;

    final alreadyLiked = _locallyLikedPostIds.contains(post.id);

    setState(() {
      if (alreadyLiked) {
        _locallyLikedPostIds.remove(post.id);
      } else {
        _locallyLikedPostIds.add(post.id);
      }
    });

    final response = await _familyPostsRepository.toggleLike(
      postId: post.id,
      userId: user.id,
    );

    if (!response.isSuccess) {
      // Rollback on error
      setState(() {
        if (alreadyLiked) {
          _locallyLikedPostIds.add(post.id);
        } else {
          _locallyLikedPostIds.remove(post.id);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final family = widget.family;
    final user = ref.watch(localUserProvider).value;
    final addMemberState = ref.watch(addFamilyMemberControllerProvider);
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue.data(null);
    final profileFamilyId = profileAsync.hasValue
        ? profileAsync.value?.familyDetails?.familyId
        : null;

    final effectiveJoinedFamilyId =
        addMemberState.joinedFamilyId ?? user?.familyId ?? profileFamilyId;
    final joiningFamilyId = addMemberState.joiningFamilyId;
    final isMember = widget.isOwnFamily || effectiveJoinedFamilyId == family.id;
    final hasJoined = effectiveJoinedFamilyId == family.id;
    final isJoining = joiningFamilyId == family.id;
    final alreadyInSomeFamily = effectiveJoinedFamilyId != null && !hasJoined;

    final profileFamily = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;
    final isOwner =
        user != null &&
        profileFamily != null &&
        profileFamily.familyId == family.id &&
        profileFamily.ownerId != null &&
        user.id == profileFamily.ownerId;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: '',
        backgroundColor: Colors.transparent,
        textColor: AppColor.white,
        onTap: () => context.pop(),
        actions: isMember
            ? [
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: AppColor.white, size: 24),
                  color: Colors.white,
                  onSelected: (value) {
                    if (value == _kMenuSettings) {
                      _openFamilySettings();
                    } else if (value == _kMenuQuit) {
                      _showQuitFamilyDialog(context);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      value: _kMenuSettings,
                      child: Text('Settings'),
                    ),
                    if (!isOwner)
                      PopupMenuItem<String>(
                        value: _kMenuQuit,
                        child: Text('Quit family'),
                      ),
                  ],
                ),
              ]
            : null,
      ),
      body: Container(
        height: ScreenSize.height,
        width: ScreenSize.width,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              Assets.assets.images.family.familyBackgrounf.path,
            ),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        child: Stack(
          children: [
            // Black overlay on image
            // Container(
            //   color: Colors.black.withValues(alpha: 0.4),
            // ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue.withValues(alpha: 0.35),
                    Colors.transparent,
                    Colors.blue.withValues(alpha: 0.15),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(familyPostsProvider(family.id));
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.only(
                          top: kToolbarHeight,
                          bottom: AppSpacing.xl,
                        ),
                        child: Column(
                          children: [
                            _buildFamilyEmblem(family),
                            SizedBox(height: AppSpacing.md),
                            _buildFamilyExpSection(family),
                            SizedBox(height: AppSpacing.md),
                            _buildTabs(),
                            SizedBox(height: AppSpacing.md),
                            _buildTabContent(family, isMember),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!isMember && !alreadyInSomeFamily)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.bottomPad(context) + AppSpacing.md,
                      ),
                      child: AppButton(
                        text: isJoining ? 'joining...' : 'join us',
                        onPressed: isJoining
                            ? () {}
                            : () => _onJoinFamily(context, family),
                        isEnabled: !isJoining,
                        color: const Color(0xFF2DD4BF),
                        textColor: Colors.white,
                        height: 48,
                        borderRadius: 24,
                        fontWeight: FontWeight.w600,
                        isLoading: isJoining,
                        icon: isJoining ? null : Icons.add,
                        iconAlign: 'left',
                      ),
                    ),
                ],
              ),
            ),
            if (_selectedTab == 2)
              Positioned(
                right: AppSpacing.md,
                bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
                child: FloatingActionButton(
                  heroTag: null,
                  backgroundColor: AppColor.gold,
                  elevation: 4,
                  mini: true,
                  onPressed: () {
                    context.push(
                      RoutePath.createFamilyPostScreen,
                      extra: {'familyId': family.id},
                    );
                  },
                  child: Icon(Icons.edit, color: Colors.black, size: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _onJoinFamily(BuildContext context, Family family) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to join a family'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    final controller = ref.read(addFamilyMemberControllerProvider.notifier);
    final success = await controller.addFamilyMember(
      AddFamilyMemberRequest(familyId: family.id, userId: user.id),
    );
    if (!context.mounted) return;
    if (success) {
      await ProfileRepository().fetchAndSaveProfile(
        user.id,
        user.id,
        forceRefresh: true,
      );
      if (context.mounted) ref.invalidate(localUserProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Joined ${family.name}!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      final errState = ref.read(addFamilyMemberControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errState.errorMessage ?? 'Failed to join family'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildFamilyEmblem(Family family) {
    final displayName = _updatedFamilyName ?? family.name;
    final displayLogo = _updatedFamilyLogo ?? family.logo;
    return Column(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Circular family logo (background)
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  // shape: BoxShape.circle,
                  // border: Border.all(
                  //   color: AppColor.gold.withValues(alpha: 0.8),
                  //   width: 2,
                  // ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: displayLogo != null
                    ? CachedImage(imageUrl: displayLogo, fit: BoxFit.cover)
                    : Container(
                        color: AppColor.white.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.groups,
                          color: AppColor.white,
                          size: 40,
                        ),
                      ),
              ),
              // Frame image on top
              Positioned.fill(
                child: Image.asset(
                  Assets.assets.images.family.familyFrame.path,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        AppGradientText(
          displayName.toUpperCase(),
          gradientType: AppGradientType.whiteGray,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.xs),
        AppText(
          'ID: ${family.id}',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColor.bottomNavDarkBg.withValues(alpha: 0.9),
        ),
        // SizedBox(height: AppSpacing.xs),
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     Icon(Icons.workspace_premium, color: AppColor.gold, size: 16),
        //     SizedBox(width: 4),
        //     AppText(
        //       family.ownerName,
        //       fontWeight: FontWeight.w700,
        //       fontSize: 12,
        //       color: AppColor.bottomNavDarkBg.withValues(alpha: 0.85),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildFamilyExpSection(Family family) {
    // Progress based on current members vs level max members
    final maxMembers = family.maxMembers > 0 ? family.maxMembers : 1;
    final members = family.membersCount.clamp(0, maxMembers);
    final progress = (members / maxMembers).clamp(0.0, 1.0);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                'Family EXP',
                fontSize: 14,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              GestureDetector(
                onTap: () => _openTopFamiliesOfMonthScreen(context),
                child: AppText(
                  'Ranking of the Month >',
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.star, color: Colors.orange.shade800, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.orange.shade800,
                    ),
                    minHeight: 10,
                  ),
                ),
              ),
              SizedBox(width: 8),
              AppText(
                'Lv.${family.level}',
                fontSize: 12,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          AppText(
            '${family.membersCount}/${family.maxMembers}',
            fontSize: 10,
            color: Colors.black87,
          ),
          SizedBox(height: AppSpacing.sm),
          AppText(
            'Experience I contributed: 0',
            fontSize: 12,
            color: Colors.black87,
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['HOME', 'TASK', 'TRENDS'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(tabs.length, (i) {
        final isSelected = _selectedTab == i;
        return GestureDetector(
          onTap: () => setState(() => _selectedTab = i),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 4),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColor.gold.withValues(alpha: 0.6)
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
              tabs[i],
              fontSize: 12,
              color: AppColor.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        );
      }),
    );
  }

  /// Tab-wise content for HOME / TASK / TRENDS
  Widget _buildTabContent(Family family, bool isMember) {
    switch (_selectedTab) {
      case 1:
        return _buildTaskTab(family);
      case 2:
        return _buildTrendsTab(family);
      case 0:
      default:
        return _buildHomeTab(family, isMember);
    }
  }

  /// HOME tab – existing family overview content
  Widget _buildHomeTab(Family family, bool isMember) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ScreenSize.width * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FamilyBannerSlider(),
          SizedBox(height: AppSpacing.lg),
          _buildFamilyAnnouncement(family, isMember),
          SizedBox(height: AppSpacing.lg),
          _buildTopMembers(),
          SizedBox(height: AppSpacing.lg),
          _buildMemberList(),
        ],
      ),
    );
  }

  Widget _buildTaskTab(Family family) {
    final List<FamilyTask> tasks = ref.watch(familyTasksProvider);

    final totalExp = family.expPoints;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top section: image + Family Vault info
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                Assets.assets.images.family.allTaskSec.path,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              left: AppSpacing.lg,
              top: AppSpacing.xl,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left side gift icon/image
                  SizedBox(
                    height: 50,
                    width: 50,
                    child: Image.asset(
                      Assets.assets.icons.profile.giftBox.path,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Family Vault',
                        fontSize: 14,
                        color: AppColor.white,
                        fontWeight: FontWeight.w700,
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          AppText(
                            'Current Balance: ',
                            fontSize: 12,
                            color: AppColor.white.withValues(alpha: 0.9),
                          ),
                          Icon(
                            Icons.star,
                            size: 14,
                            color: Colors.orange.shade400,
                          ),
                          SizedBox(width: 2),
                          AppText(
                            '$totalExp',
                            fontSize: 12,
                            color: AppColor.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        // Bottom section image: all tasks with text content and list overlay
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                Assets.assets.images.family.allTaskSec.path,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
            Positioned.fill(
              child: Padding(
                // Move text a bit down and to the right
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    AppText(
                      'All family tasks',
                      fontSize: 16,
                      color: AppColor.white,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: AppSpacing.xs),
                    AppText(
                      'Complete daily and weekly tasks with your family\n'
                      'to earn more EXP and rewards together.',
                      fontSize: 12,
                      color: AppColor.white.withValues(alpha: 0.9),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    if (tasks.isNotEmpty)
                      ...tasks.map((t) {
                        return Padding(
                          padding: EdgeInsets.only(top: AppSpacing.xs),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(top: 6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      t.taskName,
                                      fontSize: 13,
                                      color: AppColor.white,
                                      fontWeight: FontWeight.w600,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 2),
                                    AppText(
                                      _buildTaskSubtitle(t),
                                      fontSize: 12,
                                      color: AppColor.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList()
                    else
                      AppText(
                        'No tasks available yet.',
                        fontSize: 11,
                        color: AppColor.white.withValues(alpha: 0.8),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _buildTaskSubtitle(FamilyTask task) {
    final parts = <String>[];
    if (task.progressRequired != null && task.progressRequired! > 0) {
      parts.add('Progress: ${task.progressRequired}');
    }
    if (task.expReward != null && task.expReward! > 0) {
      parts.add('EXP: ${task.expReward}');
    }
    if (task.coinReward != null && task.coinReward! > 0) {
      parts.add('Coins: ${task.coinReward}');
    }
    if (task.coinToExpRule != null && task.coinToExpRule!.isNotEmpty) {
      parts.add(task.coinToExpRule!);
    }
    if (task.extraRule != null && task.extraRule!.isNotEmpty) {
      parts.add(task.extraRule!);
    }
    if (task.taskLimit != null && task.taskLimit!.isNotEmpty) {
      parts.add('Limit: ${task.taskLimit}');
    }
    return parts.join(' • ');
  }

  /// TRENDS tab – family posts list from API (history)
  Widget _buildTrendsTab(Family family) {
    final postsAsync = ref.watch(familyPostsProvider(family.id));

    return Container(
      width: ScreenSize.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: postsAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: AppColor.primary)),
        error: (err, _) => Align(
          alignment: Alignment.topLeft,
          child: AppText(
            'Failed to load posts.\n${err.toString()}',
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
        data: (posts) {
          if (posts.isEmpty) {
            return Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: AppText(
                  'No posts in this family yet.',
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
            );
          }

          return Column(children: [...posts.map(_buildTrendPostItem)]);
        },
      ),
    );
  }

  Widget _buildTrendPostItem(FamilyPost post) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColor.gold.withValues(alpha: 0.8),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: post.avatarUrl.isNotEmpty
                            ? CachedImage(
                                imageUrl: post.avatarUrl,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: Colors.grey.shade300,
                                child: Icon(
                                  Icons.person,
                                  color: Colors.grey.shade700,
                                  size: 22,
                                ),
                              ),
                      ),
                    ),
                    // Static profile frame overlay
                    Positioned.fill(
                      child: Image.asset(
                        Assets.assets.images.userProfile.avtarfram.path,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        post.username.isNotEmpty
                            ? post.username
                            : 'Family member',
                        fontSize: 12,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      if (post.createdAt != null)
                        AppText(
                          _formatTrendPostTime(post.createdAt!),
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: AppColor.gold.withValues(alpha: 0.8),
                      width: 1,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    // TODO: hook follow API for family posts if needed
                  },
                  child: AppText(
                    'Follow',
                    fontSize: 10,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            AppText(post.content, fontSize: 13, color: Colors.black87),
            if (post.mediaUrls.isNotEmpty ||
                (post.mediaUrl != null && post.mediaUrl!.isNotEmpty)) ...[
              SizedBox(height: AppSpacing.sm),
              _buildTrendMediaGrid(post),
            ],
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _onToggleFamilyPostLike(post),
                  child: Row(
                    children: [
                      Icon(
                        Icons.thumb_up_alt_outlined,
                        size: 16,
                        color: _isPostLiked(post)
                            ? Colors.blue
                            : Colors.black54,
                      ),
                      SizedBox(width: 4),
                      AppText(
                        _computeDisplayedLikes(post).toString(),
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                GestureDetector(
                  onTap: () {
                    context.push(
                      RoutePath.familyPostDetailsScreen,
                      extra: {'postId': post.id},
                    );
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: Colors.black54,
                      ),
                      SizedBox(width: 4),
                      AppText(
                        post.commentsCount.toString(),
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Image grid for posts – 3 columns, all images shown.
  Widget _buildTrendMediaGrid(FamilyPost post) {
    // Support both legacy single media_url and new media_urls list.
    final List<String> urls = [
      ...post.mediaUrls,
      if ((post.mediaUrl ?? '').isNotEmpty) post.mediaUrl!,
    ];

    final displayUrls = urls.toSet().toList();

    if (displayUrls.isEmpty) return const SizedBox.shrink();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: displayUrls.length,
      itemBuilder: (context, index) {
        final url = displayUrls[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedImage(imageUrl: url, fit: BoxFit.cover),
        );
      },
    );
  }

  String _formatTrendPostTime(DateTime createdAt) {
    final local = createdAt.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${local.day}/${local.month}/${local.year}';
  }

  Widget _buildFamilyAnnouncement(Family family, bool isMember) {
    final user = ref.watch(localUserProvider).value;
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue.data(null);
    final profileFamily = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;
    final myFamilyDetails = profileAsync.hasValue
        ? profileAsync.value?.myFamilyDetails
        : null;

    // Get announcement from FamilyDetails or MyFamilyDetails (when own family)
    String? announcement;
    if (profileFamily != null && profileFamily.familyId == family.id) {
      announcement = profileFamily.familyAnnouncement;
    }
    if ((announcement == null || announcement.isEmpty) &&
        myFamilyDetails != null) {
      final myFamilyIdRaw =
          myFamilyDetails['id'] ?? myFamilyDetails['family_id'];
      final myFamilyId = myFamilyIdRaw is int
          ? myFamilyIdRaw
          : (myFamilyIdRaw is String ? int.tryParse(myFamilyIdRaw) : null);
      if (myFamilyId == family.id) {
        announcement = myFamilyDetails['family_announcement']?.toString();
      }
    }

    final displayText = (announcement != null && announcement.trim().isNotEmpty)
        ? announcement
        : 'No announcement yet';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Family announcement',
              fontSize: 14,
              color: AppColor.white,
              fontWeight: FontWeight.w600,
            ),
            if (isMember)
              GestureDetector(
                onTap: () => _showFamilyAnnouncementPopup(
                  context,
                  family,
                  announcement ?? '',
                ),
                child: Icon(
                  Icons.edit,
                  color: AppColor.white.withValues(alpha: 0.8),
                  size: 18,
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColor.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.white.withValues(alpha: 0.2)),
          ),
          child: AppText(
            displayText,
            fontSize: 13,
            color: AppColor.white.withValues(alpha: 0.6),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showFamilyAnnouncementPopup(
    BuildContext context,
    Family family,
    String initialText,
  ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => _FamilyAnnouncementPopup(
        familyId: family.id,
        initialText: initialText,
        onSuccess: () {
          Navigator.of(ctx).pop();
          final user = ref.read(localUserProvider).value;
          if (user != null) {
            ref.invalidate(visitedUserProfileResponseProvider(user.id));
            ref.invalidate(familyListRefreshProvider);
            ProfileRepository().fetchAndSaveProfile(
              user.id,
              user.id,
              forceRefresh: true,
            );
            ref.invalidate(localUserProvider);
          }
        },
      ),
    );
  }

  Widget _buildTopMembers() {
    // Use top 3 members by contribution from profile FamilyDetails (for own family).
    final user = ref.watch(localUserProvider).value;
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue.data(null);
    final profileFamily = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;
    List<FamilyDetailsMember> topMembers = const [];
    if (profileFamily != null && profileFamily.familyId == widget.family.id) {
      final members = [...profileFamily.members];
      members.sort((a, b) => b.contribution.compareTo(a.contribution));
      topMembers = members.take(3).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Top members of the family',
              fontSize: 14,
              color: AppColor.white,
              fontWeight: FontWeight.w600,
            ),
            IconButton(
              onPressed: () => _openTopMembersScreen(context),
              icon: Icon(
                Icons.arrow_forward_ios,
                color: AppColor.white.withValues(alpha: 0.7),
                size: 14,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children:
              (topMembers.isNotEmpty
                      ? topMembers
                      : List<FamilyDetailsMember>.filled(
                          3,
                          FamilyDetailsMember(userId: 0, name: 'Member'),
                        ))
                  .asMap()
                  .entries
                  .map((entry) {
                    final m = entry.value;
                    final canTap = topMembers.isNotEmpty && m.userId > 0;
                    final frameAssets = [
                      Assets.assets.images.family.topOne.path,
                      Assets.assets.images.family.familyHeader.path,
                      Assets.assets.images.family.topTwo.path,
                    ];
                    final frameAsset = frameAssets[entry.key.clamp(0, 2)];
                    return GestureDetector(
                      onTap: canTap
                          ? () {
                              context.push(
                                RoutePath.userProfileVisit,
                                extra: {'userId': m.userId},
                              );
                            }
                          : null,
                      child: Column(
                        children: [
                          SizedBox(
                            width: ScreenSize.width * 0.3,
                            height: ScreenSize.height * 0.12,
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                ClipOval(
                                  child: SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: m.avatar != null
                                        ? CachedImage(
                                            imageUrl: m.avatar!,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            color: AppColor.white.withValues(
                                              alpha: 0.2,
                                            ),
                                            child: Icon(
                                              Icons.person,
                                              color: AppColor.white,
                                              size: 22,
                                            ),
                                          ),
                                  ),
                                ),
                                // 2. Frame upar - transparent center se andar ki image dikhegi
                                Positioned.fill(
                                  child: Image.asset(
                                    frameAsset,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 3),
                          AppText(
                            topMembers.isNotEmpty ? m.name : 'Member',
                            fontSize: 12,
                            color: AppColor.white,
                            fontWeight: FontWeight.w800,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  })
                  .toList(),
        ),
      ],
    );
  }

  Widget _buildMemberList() {
    // Try to use members list from profile FamilyDetails when this is the user's own family.
    final user = ref.watch(localUserProvider).value;
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue.data(null);
    final profileFamily = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;
    final bool isOwnFamily =
        profileFamily != null && profileFamily.familyId == widget.family.id;
    final List<FamilyDetailsMember> members = isOwnFamily
        ? profileFamily.members
        : const [];
    final int shownCount = members.isNotEmpty
        ? members.length.clamp(0, 6)
        : widget.family.membersCount.clamp(0, 6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Member list',
              fontSize: 14,
              color: AppColor.white,
              fontWeight: FontWeight.w600,
            ),

            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText(
                    members.isNotEmpty
                        ? '${members.length}/${profileFamily?.maxMembers ?? widget.family.maxMembers}'
                        : '${widget.family.membersCount}/${widget.family.maxMembers}',
                    fontSize: 12,
                    color: AppColor.white,
                  ),
                ),

                SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    context.push(
                      RoutePath.familyManagementScreen,
                      extra: {
                        'familyId': widget.family.id,
                        'familyName': widget.family.name,
                      },
                    );
                  },
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: AppColor.white.withValues(alpha: 0.7),
                    size: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        Container(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: List.generate(shownCount, (index) {
              final member = index < members.length ? members[index] : null;
              return Container(
                width: 44,
                height: 44,
                margin: EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColor.gold.withValues(alpha: 0.5),
                  ),
                ),
                child: ClipOval(
                  child: member != null && member.avatar != null
                      ? CachedImage(imageUrl: member.avatar!, fit: BoxFit.cover)
                      : Container(
                          color: AppColor.white.withValues(alpha: 0.2),
                          child: Icon(
                            Icons.person,
                            color: AppColor.white,
                            size: 24,
                          ),
                        ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  void _showQuitFamilyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: null,
        content: AppText(
          'Are you sure you want to quit the family? Your EXP will be cleared.',
          fontSize: 14,
          color: Colors.black,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: AppText(
              'Cancel',
              fontSize: 14,
              color: const Color(0xFF2DD4BF),
              fontWeight: FontWeight.w600,
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _leaveFamilyAndGoToProfile(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: AppText(
              'Confirm',
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _leaveFamilyAndGoToProfile(BuildContext context) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      if (context.mounted) context.pop();
      return;
    }

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    final family = widget.family;
    final repository = QuitFamilyRepository();

    debugPrint(
      '[QuitFamily] Confirm tapped - calling quit API for familyId: ${family.id}',
    );
    final response = await repository.quitFamily(
      QuitFamilyRequest(familyId: family.id, userId: user.id),
    );

    if (context.mounted) Navigator.of(context).pop();

    if (!context.mounted) return;

    debugPrint('[QuitFamily] API response - success: ${response.isSuccess}');
    // Navigate only when API returns success
    if (response.isSuccess) {
      final updatedUser = user.copyWith(familyId: null);
      await AuthLocalDataSource().saveUser(updatedUser);

      ref.read(addFamilyMemberControllerProvider.notifier).reset();
      ref.invalidate(localUserProvider);
      ref.invalidate(visitedUserProfileResponseProvider(user.id));
      ref.invalidate(familyListRefreshProvider);

      await ProfileRepository().fetchAndSaveProfile(
        user.id,
        user.id,
        forceRefresh: true,
      );
      if (context.mounted) ref.invalidate(localUserProvider);

      if (context.mounted) {
        // Go back to bottom navigation and open ProfileScreen tab
        ref.read(bottomNavControllerProvider.notifier).setIndex(3);
        context.go(RoutePath.home);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data?.message ?? 'Successfully left the family',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Failed to leave family'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _openTopFamiliesOfMonthScreen(BuildContext context) {
    context.push(RoutePath.topFamiliesOfMonthScreen);
  }

  void _openTopMembersScreen(BuildContext context) {
    final user = ref.read(localUserProvider).value;
    final profileAsync = user != null
        ? ref.read(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue.data(null);
    final profileFamily = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;
    final familyDetails =
        (profileFamily != null && profileFamily.familyId == widget.family.id)
        ? profileFamily
        : null;

    context.push(
      RoutePath.familyRankingScreen,
      extra: {'family': widget.family.toJson(), 'familyDetails': familyDetails},
    );
  }

  Future<void> _openFamilySettings() async {
    final family = widget.family;
    final user = ref.read(localUserProvider).value;
    final profile = user != null
        ? ref.read(visitedUserProfileResponseProvider(user.id)).value
        : null;
    final myFamilyDetails = profile?.myFamilyDetails;

    // Prefer MyFamilyDetails (full object) when it matches current family id.
    final myFamilyIdRaw =
        myFamilyDetails?['id'] ?? myFamilyDetails?['family_id'];
    final myFamilyId = myFamilyIdRaw is int
        ? myFamilyIdRaw
        : (myFamilyIdRaw is String ? int.tryParse(myFamilyIdRaw) : null);

    final extra = (myFamilyDetails != null && myFamilyId == family.id)
        ? myFamilyDetails
        : <String, dynamic>{
            'id': family.id,
            'family_id': family.id,
            'name': family.name,
            'logo': family.logo,
          };

    final result = await context.push(
      RoutePath.createFamilyScreen,
      extra: extra,
    );
    if (!mounted) return;
    if (result is Map) {
      final name = result['name'] as String?;
      final logo = result['logo'] as String?;
      if (name != null || logo != null) {
        setState(() {
          if (name != null) _updatedFamilyName = name;
          _updatedFamilyLogo = logo;
        });
      }
    }

    // Always force refresh profile API after closing settings (create/update),
    // so Family Details reflects latest server data in real time.
    if (user != null) {
      await ProfileRepository().fetchAndSaveProfile(
        user.id,
        user.id,
        forceRefresh: true,
        waitForInProgress: true,
      );
      if (!mounted) return;
      ref.invalidate(localUserProvider);
      ref.invalidate(visitedUserProfileResponseProvider(user.id));
      ref.invalidate(familyListRefreshProvider);
    }
  }
}

/// Popup for editing family announcement (500 char max)
class _FamilyAnnouncementPopup extends ConsumerStatefulWidget {
  final int familyId;
  final String initialText;
  final VoidCallback onSuccess;

  const _FamilyAnnouncementPopup({
    required this.familyId,
    required this.initialText,
    required this.onSuccess,
  });

  @override
  ConsumerState<_FamilyAnnouncementPopup> createState() =>
      _FamilyAnnouncementPopupState();
}

class _FamilyAnnouncementPopupState
    extends ConsumerState<_FamilyAnnouncementPopup> {
  static const int _kMaxChars = 500;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final text = _controller.text.trim();
    final controller = ref.read(updateFamilyControllerProvider.notifier);
    final success = await controller.updateFamilyAnnouncement(
      UpdateFamilyAnnouncementRequest(
        familyId: widget.familyId,
        familyAnnouncement: text,
      ),
    );
    if (!mounted) return;
    controller.reset();
    if (success) {
      widget.onSuccess();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Announcement updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      final state = ref.read(updateFamilyControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage ?? 'Failed to update announcement'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  'Family announcement',
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: Colors.grey.shade600),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              maxLines: 5,
              maxLength: _kMaxChars,
              decoration: InputDecoration(
                hintText: 'Write your family announcement...',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: AppSpacing.xs),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (_, value, __) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: AppText(
                    '${value.text.length}/$_kMaxChars',
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                );
              },
            ),
            SizedBox(height: AppSpacing.lg),
            ref.watch(updateFamilyControllerProvider).status ==
                    UpdateFamilyStatus.loading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : AppButton(
                    text: 'Update',
                    onPressed: _onSubmit,
                    color: AppColor.gold,
                    textColor: Colors.black,
                    height: 48,
                    borderRadius: 12,
                    fontWeight: FontWeight.w600,
                  ),
          ],
        ),
      ),
    );
  }
}
