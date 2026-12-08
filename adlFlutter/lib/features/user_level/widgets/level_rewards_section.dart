import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../providers/user_list_provider.dart';

class LevelRewardsSection extends ConsumerWidget {
  final VoidCallback? onUpgradeTap;

  const LevelRewardsSection({super.key, this.onUpgradeTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get user level data from API
    final userLevelState = ref.watch(userLevelProvider);
    final userLevelData = userLevelState.maybeWhen(
      data: (data) => data?.data,
      orElse: () => null,
    );

    if (userLevelData == null) {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
        ),
        child: Center(
          child: AppText(
            'Loading level data...',
            style: TextStyles.body1(context).copyWith(color: AppColor.white),
          ),
        ),
      );
    }

    // Calculate achievements based on user's unlocked items and current level
    final privilegedFunctionsCount = userLevelData.privilegedFunctions.length;
    final entranceEffectsCount = userLevelData.entranceShow.length;
    final profileFramesCount = userLevelData.profileFrames.length;
    final carsCount = userLevelData.cars.length;
    final currentLevel = userLevelData.userInfo.level;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
            color: const Color(
              0xFFB0D4FF,
            ).withValues(alpha: 0.8), // Light blue glow
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                'Level Achievements',
                style: TextStyles.body1(
                  context,
                ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: onUpgradeTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade500, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        'Go to upgrade',
                        style: TextStyles.caption(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: AppColor.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: AppSpacing.md),

          SizedBox(
            height: ScreenSize.height * 0.135,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5, // Show 5 achievement types from API data
              itemBuilder: (context, index) {
                final achievements = [
                  {
                    'title': '$currentLevel\nCurrent Level',
                    'images': AssetImage(
                      Assets.assets.icons.levels.levelIcon.path,
                    ),
                    'subtitle': 'Reached',
                  },
                  {
                    'title': '$privilegedFunctionsCount\nPrivileges',
                    'images': AssetImage(
                      Assets.assets.icons.myProfile.profileCircle.path,
                    ),
                    'subtitle': 'Unlocked',
                  },
                  {
                    'title': '$profileFramesCount\nFrames',
                    'images': AssetImage(
                      Assets.assets.icons.levels.blueLevel.path,
                    ),
                    'subtitle': 'Available',
                  },
                  {
                    'title': '$entranceEffectsCount\nEntrance FX',
                    'images': AssetImage(
                      Assets.assets.icons.levels.levelIcon.path,
                    ),
                    'subtitle': 'Effects',
                  },
                  {
                    'title': '$carsCount\nLuxury Cars',
                    'images': AssetImage(
                      Assets.assets.icons.levels.blueLevel.path,
                    ),
                    'subtitle': 'Available',
                  },
                ];

                return Container(
                  width: ScreenSize.width * 0.21,
                  margin: EdgeInsets.only(right: index < 2 ? AppSpacing.sm : 0),
                  child: _RewardCard(
                    title: achievements[index]['title'] as String,
                    subtitle: achievements[index]['subtitle'] as String,
                    images: achievements[index]['images'] as ImageProvider,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardCard extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final ImageProvider images;

  const _RewardCard({required this.title, this.subtitle, required this.images});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // Gradient border effect using Stack
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColor.white.withValues(alpha: 0.6), // More white at top-left
            AppColor.white.withValues(alpha: 0.4),
            AppColor.white.withValues(alpha: 0.3),
            AppColor.white.withValues(alpha: 0.1), // Less white at bottom-right
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      padding: const EdgeInsets.all(1.2), // Border width
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFF51cefe), const Color(0xFF3ac2ff)],
            stops: const [0.2, 0.5],
          ),
          borderRadius: BorderRadius.circular(
            10.5,
          ), // Slightly smaller to show border
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(),
              child: Image(
                image: images,
                width: ScreenSize.width * 0.17,
                height: ScreenSize.height * 0.06,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            AppText(
              title,
              style: TextStyles.caption(context).copyWith(
                color: AppColor.white,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (subtitle != null) ...[
              SizedBox(height: AppSpacing.xs),
              AppText(
                subtitle!,
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.white.withValues(alpha: 0.7),
                  fontSize: 9,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
