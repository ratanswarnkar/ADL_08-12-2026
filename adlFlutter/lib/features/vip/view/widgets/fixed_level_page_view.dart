import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/vip/service/level_theme.dart';
import 'package:flutter/material.dart';

import '../../../../generated/assets.dart';

/// Fixed LevelPageView that shows a specific VIP level without scrolling
class FixedLevelPageView extends StatelessWidget {
  final int level; // 1-based level (VIP1, VIP2, VIP3, VIP4)

  const FixedLevelPageView({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    // final levels = LevelTheme().levelsHead;
    // final levelIndex = (level - 1).clamp(0, levels.length - 1);

    return Container(
      height: ScreenSize.width,
      padding: EdgeInsetsGeometry.only(top: ScreenSize.height / 25),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            Assets.assets.icons.bottomNavbar.backgroundNav.path,
          ),
          fit: BoxFit.fill,
          alignment: AlignmentGeometry.topCenter,
        ),
      ),
      child: SizedBox(
        height: ScreenSize.height / 4,
        width: double.infinity,
        child: RotatedBox(
          quarterTurns: 3,
          child: Center(
            child: RotatedBox(
              quarterTurns: 1, // Counter-rotate to keep content upright
              child: Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  // image: DecorationImage(
                  //   image: AssetImage(levels[levelIndex]),
                  //   fit: BoxFit.contain,
                  // ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
