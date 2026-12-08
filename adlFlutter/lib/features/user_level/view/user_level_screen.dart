import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/user_level/widgets/friend_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../widgets/user_head_section.dart';
import '../widgets/user_progress_section.dart';
import '../widgets/level_rewards_section.dart';
import '../widgets/level_icons_section.dart';
import '../widgets/level_gift_pack_section.dart';
import '../providers/user_list_provider.dart';
import '../repository/user_level_repository.dart';

class UserLevelScreen extends ConsumerStatefulWidget {
  const UserLevelScreen({super.key});

  @override
  ConsumerState<UserLevelScreen> createState() => _UserLevelScreenState();
}

class _UserLevelScreenState extends ConsumerState<UserLevelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      UserLevelRepository.clearCache();
      ref.invalidate(userLevelProvider);
      ref.invalidate(localUserProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);

    // Watch the user level provider
    final userLevelState = ref.watch(userLevelProvider);

    if (userLevelState.isLoading && userLevelState.hasValue) {
      return _buildLoadingView();
    }

    return userLevelState.when(
      loading: () => _buildLoadingView(),
      error: (error, stackTrace) => _buildErrorView(error.toString()),
      data: (userLevelResponse) => _buildMainView(userLevelResponse),
    );
  }

  Widget _buildLoadingView() {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: FriendBackground(
        child: SafeArea(
          child: Column(
            children: [
              const UserHeadSection(),
              Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColor.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(Object error) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: FriendBackground(
        child: SafeArea(
          child: Column(
            children: [
              const UserHeadSection(),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppColor.white,
                        size: 48,
                      ),
                      SizedBox(height: AppSpacing.md),
                      AppText(
                        'Failed to load user data',
                        style: TextStyles.body1(context).copyWith(
                          color: AppColor.white,
                        ),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      AppText(
                        error.toString(),
                        style: TextStyles.caption(context).copyWith(
                          color: AppColor.white.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: AppSpacing.lg),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(userLevelProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainView(UserLevelResponse? userLevelResponse) {
    if (userLevelResponse == null || userLevelResponse.data.userInfo.id == 0) {
      return _buildErrorView('No user level data available');
    }

    // Get real user level data from API
    final userInfo = userLevelResponse.data.userInfo;
    final currentLevel = userInfo.level;
    final currentXP = userInfo.expPoints;
    final nextLevelXP = userInfo.nextLevelExp;
    final remainingXP = userInfo.remainingExp;
    final targetLevel = currentLevel + 1;

    // Calculate progress percentage
    final progress = nextLevelXP > 0 ? currentXP / nextLevelXP : 0.0;

    print('[UserLevelScreen] User Level Data:');
    print('[UserLevelScreen] Level: $currentLevel, XP: $currentXP/$nextLevelXP, Remaining: $remainingXP');

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: FriendBackground(
        child: SafeArea(
          child: Column(
            children: [
              const UserHeadSection(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      UserProgressSection(
                        progress: progress,
                        remainingXP: remainingXP,
                        currentLevel: currentLevel,
                        currentXP: currentXP,
                        nextLevelXP: nextLevelXP,
                        targetLevel: targetLevel,
                      ),

                      SizedBox(height: AppSpacing.lg),

                      // Obtained by reaching Lv.1 Section
                      const LevelRewardsSection(),

                      SizedBox(height: AppSpacing.lg),

                      // Level Icons Header (outside container)
                      _SectionHeaderWidget(title: 'Level icons'),

                      SizedBox(height: AppSpacing.md),

                      // Level Icons Section
                      const LevelIconsSection(),

                      SizedBox(height: AppSpacing.lg),

                      // Level Gift Pack Header (outside container)
                      _SectionHeaderWidget(title: 'Level gift pack'),

                      SizedBox(height: AppSpacing.md),
                      Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: ScreenSize.width * 0.04,
                        ),
                        padding: EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha:0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFB0D4FF).withValues(alpha:0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRuleItem(
                              'After reaching the specified level, you will get it immediately',
                            ),
                            SizedBox(height: AppSpacing.xs),
                            _buildRuleItem(
                              'Log in every month to receive the current level gift pack once.',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),

                      // Level Gift Pack Section
                      const LevelGiftPackSection(),

                      // Privileged gifts section
                      _SectionHeaderWidget(title: 'Privileged gifts'),
                      SizedBox(height: AppSpacing.md),
                      Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: ScreenSize.width * 0.04,
                        ),
                        padding: EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha:0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFB0D4FF).withValues(alpha:0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRuleItem(
                              'After reaching the specified level, you will get it immediately',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),

                      // Profile Frame Gift Pack
                      Container(
                        margin: EdgeInsets.all(AppSpacing.md),
                        padding: EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              const Color(0xFF155ab2),
                              const Color(0xFF237ad9),
                              const Color(0xFF237ad9),
                              const Color(0xFF1051a4),
                            ],
                            stops: const [0.0, 0.5, 1.0, 1.0],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFB0D4FF).withValues(alpha:0.8),
                              blurRadius: 0,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha:0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            AppGradientText(
                              "Level gift pack- Profile frame",
                              gradientType: AppGradientType.whiteGray,
                            ),
                            SizedBox(height: AppSpacing.md),
                            // Grid with 3 items per row - Dynamic user data
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: AppSpacing.sm,
                                    mainAxisSpacing: AppSpacing.sm,
                                    childAspectRatio: 0.85,
                                  ),
                              itemCount: userLevelResponse.data.profileFrames.length > 8 ? 8 : userLevelResponse.data.profileFrames.length, // Show max 8 profile frames
                              itemBuilder: (context, index) {
                                final profileFrame = userLevelResponse.data.profileFrames[index];
                                final level = (index + 1) * 10; // Dynamic level based on position

                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            const Color(0xFF51cefe),
                                            const Color(0xFF3ac2ff),
                                          ],
                                          stops: const [0.2, 0.5],
                                        ),
                                        borderRadius: BorderRadius.circular(10.5),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(height: AppSpacing.sm),
                                          // User Avatar
                                          Expanded(
                                            child: Container(
                                              margin: EdgeInsets.symmetric(
                                                horizontal: AppSpacing.xs,
                                              ),
                                              padding: EdgeInsets.all(AppSpacing.md),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8),
                                                  color: Colors.blue.shade400,
                                                ),
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(8),
                                                    child: Image.network(
                                                      profileFrame.icon.replaceAll('%27', '').replaceAll("'", ''),
                                                    fit: BoxFit.contain,
                                                    errorBuilder: (context, error, stackTrace) {
                                                      return Center(
                                                        child: Icon(
                                                          Icons.image,
                                                          color: AppColor.white,
                                                          size: 20,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          // User Name
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                                            child: AppText(
                                              profileFrame.title,
                                              style: TextStyles.caption(context).copyWith(
                                                color: AppColor.white,
                                                fontSize: 10,
                                              ),
                                              maxLines: 1,
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          SizedBox(height: AppSpacing.xs),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      child: ClipPath(
                                        clipper: DiagonalClipper(),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: AppSpacing.sm,
                                            vertical: AppSpacing.xs,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF155ab2),
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(10),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.2),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: AppText(
                                            'Lv.$level',
                                            style: TextStyles.caption(context).copyWith(
                                              color: AppColor.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      // Entrance Shaw section
                      _SectionHeaderWidget(title: 'Entrance Shaw'),
                      SizedBox(height: AppSpacing.md),
                      Container(
                        margin: EdgeInsets.all(AppSpacing.md),
                        padding: EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              const Color(0xFF155ab2),
                              const Color(0xFF237ad9),
                              const Color(0xFF237ad9),
                              const Color(0xFF1051a4),
                            ],
                            stops: const [0.0, 0.5, 1.0, 1.0],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFB0D4FF).withValues(alpha:0.8),
                              blurRadius: 0,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha:0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            AppGradientText(
                              "Level gift pack- Profile frame",
                              gradientType: AppGradientType.whiteGray,
                            ),
                            SizedBox(height: AppSpacing.md),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisSpacing: AppSpacing.sm,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: userLevelResponse.data.entranceShow.length > 8 ? 8 : userLevelResponse.data.entranceShow.length, // Show max 8 entrance effects
                              itemBuilder: (context, index) {
                                final entranceEffect = userLevelResponse.data.entranceShow[index];
                                final level = entranceEffect.level;

                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            const Color(0xFF51cefe),
                                            const Color(0xFF3ac2ff),
                                          ],
                                          stops: const [0.2, 0.5],
                                        ),
                                        borderRadius: BorderRadius.circular(10.5),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(height: AppSpacing.sm),
                                          // User Avatar
                                          Expanded(
                                            child: Container(
                                              margin: EdgeInsets.symmetric(
                                                horizontal: AppSpacing.xs,
                                              ),
                                              padding: EdgeInsets.all(AppSpacing.md),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8),
                                                  color: Colors.blue.shade400,
                                                ),
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(8),
                                                    child: Image.network(
                                                      entranceEffect.icon.replaceAll('%27', '').replaceAll("'", ''),
                                                    fit: BoxFit.contain,
                                                    errorBuilder: (context, error, stackTrace) {
                                                      return Center(
                                                        child: Icon(
                                                          Icons.image,
                                                          color: AppColor.white,
                                                          size: 20,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          // User Name
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                                            child: AppText(
                                              entranceEffect.title,
                                              style: TextStyles.caption(context).copyWith(
                                                color: AppColor.white,
                                                fontSize: 10,
                                              ),
                                              maxLines: 1,
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          SizedBox(height: AppSpacing.xs),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      child: ClipPath(
                                        clipper: DiagonalClipper(),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: AppSpacing.sm,
                                            vertical: AppSpacing.xs,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF155ab2),
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(10),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.2),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: AppText(
                                            'Lv.$level',
                                            style: TextStyles.caption(context).copyWith(
                                              color: AppColor.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 4, right: AppSpacing.xs),
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.amber.shade400,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: AppText(
            text,
            style: TextStyles.caption(context).copyWith(
              color: AppColor.white.withValues(alpha: 0.9),
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeaderWidget extends StatelessWidget {
  final String title;

  const _SectionHeaderWidget({required this.title});

  @override
  Widget build(BuildContext context) {
    final lightTeal = const Color(0xFF4FD1C7);
    final whiteColor = AppColor.white;
    final lineColor = whiteColor.withValues(alpha: 0.3);

    return Column(
      children: [
        // Top horizontal line
        Container(
          height: 1,
          margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                lineColor,
                lineColor,
                Colors.transparent,
              ],
              stops: const [0.0, 0.2, 0.8, 1.0],
            ),
          ),
        ),

        // Center area with subtle color background
        Container(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.transparent,
                lightTeal.withValues(alpha: 0.15),
                lightTeal.withValues(alpha: 0.2),
                lightTeal.withValues(alpha: 0.15),
                Colors.transparent,
              ],
              stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Left diamond with glow
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: lightTeal.withValues(alpha: 0.5),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(Icons.diamond, color: whiteColor, size: 12),
              ),
              SizedBox(width: AppSpacing.sm),
              // Title text with glow
              AppGradientText(
                title,
                gradientType: AppGradientType.whiteGray,
                fontSize: 17,
              ),
              SizedBox(width: AppSpacing.sm),
              // Right diamond with glow
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: lightTeal.withValues(alpha: 0.5),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(Icons.diamond, color: whiteColor, size: 12),
              ),
            ],
          ),
        ),

        // Bottom horizontal line
        Container(
          height: 1,
          margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                lineColor,
                lineColor,
                Colors.transparent,
              ],
              stops: const [0.0, 0.2, 0.8, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}
