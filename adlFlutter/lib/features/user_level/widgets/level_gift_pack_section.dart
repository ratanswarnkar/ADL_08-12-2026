import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../models/gift_box_data.dart';
import '../providers/user_list_provider.dart';

class LevelGiftPackSection extends ConsumerWidget {
  const LevelGiftPackSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ScreenSize.init(context);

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
            'Loading level rewards...',
            style: TextStyles.body1(context).copyWith(color: AppColor.white),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: 20),
          height: ScreenSize.height * 0.13,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: GiftBoxData.getGiftBoxes().length,
            itemBuilder: (context, index) {
              final giftBoxes = GiftBoxData.getGiftBoxes();
              final giftBox = giftBoxes[index];
              return Stack(
                children: [
                  Container(
                    width: ScreenSize.width * 0.85,
                    margin: EdgeInsets.only(right: AppSpacing.md),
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
                          ).withValues(alpha:0.8), // Light blue glow
                          blurRadius: 0,
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha:0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4, (imgIndex) {
                        final items =
                            giftBox['items'] as List<Map<String, dynamic>>;
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Image
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Image.asset(
                                      items[imgIndex]['image'] as String,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade400,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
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
                              SizedBox(height: AppSpacing.xs),
                              // Label below each image
                              AppText(
                                items[imgIndex]['label'] as String,
                                style: TextStyles.caption(
                                  context,
                                ).copyWith(color: AppColor.white, fontSize: 10),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  // Level badge at top-left corner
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
                          color: const Color(
                            0xFF58d5ff,
                          ), // Lighter teal/cyan color
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha:0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: AppText(
                          giftBox['level'] as String,
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        // SizedBox(height: AppSpacing.md),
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
                color: const Color(
                  0xFFB0D4FF,
                ).withValues(alpha:0.8), // Light blue glow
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
              // Grid with 3 items per row
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 0.85,
                ),
                itemCount: userLevelData.profileFrames.length > 8 ? 8 : userLevelData.profileFrames.length, // Show max 8 profile frames from API
                itemBuilder: (context, index) {
                  final profileFrame = userLevelData.profileFrames[index];
                  final level = profileFrame.level;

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
                          ), // Slightly smaller to show border
                        ),

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: AppSpacing.sm),
                            // Profile Frame Image
                            Expanded(
                              child: Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                ),
                                padding: EdgeInsets.all(AppSpacing.md),
                                child: CachedImage(
                                  imageUrl: profileFrame.icon.replaceAll('%27', '').replaceAll("'", ''),
                                  fit: BoxFit.contain,
                                  borderRadius: BorderRadius.circular(8),
                                  placeholder: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.blue.shade400,
                                    ),
                                    child: const Center(child: CircularProgressIndicator(strokeWidth: 1.5)),
                                  ),
                                  errorWidget: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.blue.shade400,
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.image,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: AppSpacing.xs),
                          ],
                        ),
                      ),
                      // Level badge at top-left corner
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
                              color: const Color(
                                0xFF155ab2,
                              ), // Lighter teal/cyan color
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(10),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha:0.2),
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

        // Entrance Effects Section
        _buildEntranceEffectsSection(userLevelData.entranceShow),

        // Cars Section
        _buildCarsSection(userLevelData.cars),

        // Monthly Rewards Section
        _buildMonthlyRewardsSection(userLevelData.monthlyRewards),
      ],
    );
  }

  Widget _buildEntranceEffectsSection(List<LevelItem> entranceEffects) {
    if (entranceEffects.isEmpty) return const SizedBox.shrink();

    return Container(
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
            "Entrance Effects",
            gradientType: AppGradientType.whiteGray,
          ),
          SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.85,
            ),
            itemCount: entranceEffects.length > 8 ? 8 : entranceEffects.length,
            itemBuilder: (context, index) {
              final entranceEffect = entranceEffects[index];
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
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: CachedImage(
                              imageUrl: entranceEffect.icon.replaceAll('%27', '').replaceAll("'", ''),
                              fit: BoxFit.contain,
                              borderRadius: BorderRadius.circular(8),
                              placeholder: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.blue.shade400,
                                ),
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 1.5)),
                              ),
                              errorWidget: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.blue.shade400,
                                ),
                                child: const Center(
                                  child: Icon(Icons.flash_on, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ),
                        ),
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
                          'Lv.${entranceEffect.level}',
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
    );
  }

  Widget _buildCarsSection(List<LevelItem> cars) {
    if (cars.isEmpty) return const SizedBox.shrink();

    return Container(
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
            "Luxury Cars",
            gradientType: AppGradientType.whiteGray,
          ),
          SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.85,
            ),
            itemCount: cars.length > 8 ? 8 : cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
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
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: CachedImage(
                              imageUrl: car.icon.replaceAll('%27', '').replaceAll("'", ''),
                              fit: BoxFit.contain,
                              borderRadius: BorderRadius.circular(8),
                              placeholder: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.blue.shade400,
                                ),
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 1.5)),
                              ),
                              errorWidget: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.blue.shade400,
                                ),
                                child: const Center(
                                  child: Icon(Icons.directions_car, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                          child: AppText(
                            car.title,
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
                          'Lv.${car.level}',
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
    );
  }

  Widget _buildMonthlyRewardsSection(List<LevelItem> monthlyRewards) {
    if (monthlyRewards.isEmpty) return const SizedBox.shrink();

    return Container(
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
            "Monthly Rewards",
            gradientType: AppGradientType.whiteGray,
          ),
          SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.85,
            ),
            itemCount: monthlyRewards.length > 8 ? 8 : monthlyRewards.length,
            itemBuilder: (context, index) {
              final monthlyReward = monthlyRewards[index];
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
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: CachedImage(
                              imageUrl: monthlyReward.icon.replaceAll('%27', '').replaceAll("'", ''),
                              fit: BoxFit.contain,
                              borderRadius: BorderRadius.circular(8),
                              placeholder: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.blue.shade400,
                                ),
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 1.5)),
                              ),
                              errorWidget: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.blue.shade400,
                                ),
                                child: const Center(
                                  child: Icon(Icons.card_giftcard, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                          child: AppText(
                            monthlyReward.title,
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
                          'Lv.${monthlyReward.level}',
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
    );
  }
}

class DiagonalClipper extends CustomClipper<Path> {

  @override
  Path getClip(Size size) {
    final path = Path();
    final cutHeight = 5.0; // Height of diagonal cut

    // Start from top-left
    path.moveTo(0, 0);
    // Go to top-right corner
    path.lineTo(size.width, 0);
    // Diagonal cut: go down diagonally from top-right
    path.lineTo(size.width - cutHeight, size.height);
    // Go to bottom-left
    path.lineTo(0, size.height);
    // Close the path back to start
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
