import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';

class TodaySwipeLimitReached extends StatelessWidget {
  const TodaySwipeLimitReached({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        top: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:.1),
            offset: Offset(0, 0),
            blurRadius: 3,
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColor.bottomNavDarkBg,
        ),
        child: Column(
          children: [
            Spacer(),
            AppText(
              'Ooops..',
              style: TextStyles.heading2(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'No time left today, please try again tomorrow.',
              textAlign: TextAlign.center,
              style: TextStyles.body(
                context,
              ).copyWith(color: AppColor.white.withValues(alpha:.8)),
            ),
           Spacer(),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: AppColor.postTileBgDarkBlue
              ),
              child: Column(
                children: [
                  AppText(
                    'Spent 10 golds to increase 10 times.',
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                  AppSpacing.sizedBoxMd,
                  AppButton(
                    width: ScreenSize.width/2.2,
                    text: 'Unlock more',
                    icon: CupertinoIcons.lock_open,
                    iconAlign: 'left',
                    isEnabled: true,
                  ),
                  AppSpacing.sizedBoxMd,
                  AppText(
                    'Your balance: 35',
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget actionIcon(BuildContext context, IconData icon, {Color? iconColor}) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200.withValues(alpha:.8),
      ),
      child: Icon(icon, size: AspectSize.scale(context, 30), color: iconColor),
    );
  }
}
