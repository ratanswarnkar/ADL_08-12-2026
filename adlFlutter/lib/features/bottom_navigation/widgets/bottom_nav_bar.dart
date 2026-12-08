import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/theme/providers/theme_provider.dart';
import 'package:grandMastii/core/theme/models/app_theme.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../generated/assets.dart';
import '../controller/bottom_nav_state.dart';

class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onItemSelected,
  });

  final int currentIndex;
  final List<BottomNavItemConfig> items;
  final ValueChanged<int> onItemSelected;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool highlightPrimary = currentIndex == 0;
    final Color backgroundColor = highlightPrimary
        ? AppColor.bottomNavDarkBg
        : AppColor.white;
    final Color selectedColor = AppColor.white;

    final Color unselectedColor = AppColor.white;

    return Container(
      padding: EdgeInsets.only(
        // left: AppSpacing.sm,
        // right: AppSpacing.sm,
        // bottom: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        // image: DecorationImage(
        //   image: AssetImage(Assets.backgroundBottomBackground),
        //   fit: BoxFit.fill,
        // ),
        border: Border(top: BorderSide(color: AppColor.primary, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final bool isSelected = index == currentIndex;
          final Color labelColor = isSelected ? selectedColor : unselectedColor;
          // final imageSize = ScreenSize.width / 12;
          final double imageSize = index == 2
              ? ScreenSize.width /
                    8 // 🔥 BIG SIZE for index 2
              : ScreenSize.width / 13; // normal size
          final String assetPath = isSelected
              ? item.selectedAssetPath
              : item.assetPath;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onItemSelected(index),
              borderRadius: BorderRadius.circular(5),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    isSelected
                        ? Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                  Assets
                                      .assets
                                      .icons
                                      .bottomNavbar
                                      .backgroundNav
                                      .path,
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                            child: Image.asset(
                              assetPath,
                              width: imageSize,
                              height: imageSize,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            assetPath,
                            width: imageSize,
                            height: imageSize,
                            fit: BoxFit.contain,
                          ),
                    SizedBox(height: AppSpacing.xs),
                    AppText(
                      item.label,
                      fontWeight: isSelected
                          ? FontWeight.w900
                          : FontWeight.w800,
                      fontSize: 8,
                      color: AppColor.bottomNavDarkBg,
                      // style: TextStyles.caption2(context).copyWith(
                      //   fontWeight: isSelected
                      //       ? FontWeight.w900
                      //       : FontWeight.w800,
                      //   color: AppColor.bottomNavDarkBg,
                      // ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
