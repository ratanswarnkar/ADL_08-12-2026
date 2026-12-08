import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../providers/user_list_provider.dart'; // Keep for now, will update to use user level data

class LevelIconsSection extends ConsumerWidget {
  const LevelIconsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ScreenSize.init(context);

    // Get user level data from API
    final userLevelState = ref.watch(userLevelProvider);
    final userLevelData = userLevelState.maybeWhen(
      data: (data) => data?.data,
      orElse: () => null,
    );

    final containerHeight = ScreenSize.height * 0.08;
    final linePosition = containerHeight * 0.5;

    // Use privileged_functions to show level achievements
    final privilegedFunctions = userLevelData?.privilegedFunctions ?? [];

    // Show maximum 5 privileged functions
    final displayCount = privilegedFunctions.length > 5 ? 5 : privilegedFunctions.length;

    return SizedBox(
      height: containerHeight,
      child: Stack(
        children: [
          // Straight horizontal line in the middle
          Positioned(
            left: 0,
            right: 0,
            top: linePosition, // Position relative to container
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                color: const Color(0xFF4FD1C7).withValues(alpha:0.6),
              ),
            ),
          ),

          // Horizontal list with text above and image below
          ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: displayCount,
            itemBuilder: (context, index) {
              final privilege = privilegedFunctions[index];
              final rangeText = 'Lv.${privilege.level}';

              return Container(
                width: ScreenSize.width * 0.2,
                margin: EdgeInsets.only(right: AppSpacing.md),
                child: Stack(
                  children: [
                    // Text above the line - positioned close to line
                    Positioned(
                      top: linePosition - 25, // Just above the line
                      left: 0,
                      right: 0,
                      child: AppText(
                        rangeText,
                        style: TextStyles.caption(context).copyWith(
                          color: AppColor.white.withValues(alpha:0.9),
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Circular marker exactly on the line
                    Positioned(
                      top: linePosition - 4, // Center of marker aligns with line center
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4FD1C7),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4FD1C7).withValues(alpha:0.6),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // User Avatar just below the line - positioned close to line
                    Positioned(
                      top: linePosition + 4, // Just below the line
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Stack(
                          children: [
                            SizedBox(
                              width: ScreenSize.width * 0.18,
                              height: ScreenSize.height * 0.05,
                              child: CachedImage(
                                imageUrl: privilege.icon.replaceAll('%27', '').replaceAll("'", ''),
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
                                      Icons.star,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Text overlay on top of avatar
                            Positioned(
                              top: ScreenSize.height*0.014,
                              left: ScreenSize.width*0.05,
                              right: 0,
                              child: Center(
                                child: AppText(
                                  rangeText,
                                  style: TextStyles.caption(context).copyWith(
                                    color: AppColor.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

}
