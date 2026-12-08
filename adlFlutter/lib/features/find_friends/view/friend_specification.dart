import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_call/view/call_match_filter_screen.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../shared/widgets/jelly_button.dart';

class FriendSpecificationScreen extends StatelessWidget {
  const FriendSpecificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            context.pop();
          },
          child: Container(
            margin: EdgeInsets.only(left: 10, top: 5, bottom: 10, right: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.white.withValues(alpha:.2),
            ),
            padding: EdgeInsets.all(AppSpacing.sm),
            child: Icon(
              Icons.clear,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          GestureDetector(
            onTap: () {
              context.push(RoutePath.diamondGoldScreen, extra: 0);
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColor.white,
                borderRadius: BorderRadius.circular(50),
              ),
              padding: EdgeInsetsGeometry.only(
                left: AppSpacing.md,
                right: AppSpacing.xs,
                top: AppSpacing.sm,
                bottom: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Image.asset(Graphics.diamondIcon, scale: 7),
                  AppSpacing.sizedBoxSm,
                  AppText(
                    '1',
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: AppColor.bottomNavDarkBg),
                  ),
                  Icon(Icons.navigate_next, color: Colors.black),
                ],
              ),
            ),
          ),
          AppSpacing.sizedBoxMd,
        ],
      ),
      body: Container(
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: ScreenSize.height / 7,
          bottom: AppSpacing.bottomPad(context),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
            colors: [
              Colors.purpleAccent.withValues(alpha:.5),
              AppColor.primary.withValues(alpha:.3),
              Colors.purpleAccent.withValues(alpha:.1),
              AppColor.primary.withValues(alpha:0),
              AppColor.primary.withValues(alpha:0),
              AppColor.primary.withValues(alpha:0),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: ScreenSize.height / 10,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                image: DecorationImage(
                  image: NetworkImage(
                    'https://media.geeksforgeeks.org/wp-content/uploads/20240429125422/what-is-banner-copy.webp',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            AppSpacing.sizedBoxLg,
            AppText(
              'Interest to',
              style: TextStyles.heading1(context).copyWith(color: Colors.black),
            ),
            AppSpacing.sizedBoxLg,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: AppColor.white,
              ),
              padding: EdgeInsetsGeometry.only(
                left: AppSpacing.md,
                right: AppSpacing.sm,
                top: AppSpacing.lg,
                bottom: AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.date_range,
                    size: AspectSize.scale(context, 25),
                    color: AppColor.primary,
                  ),
                  AppSpacing.sizedBoxMd,
                  AppText('Age Range', style: TextStyles.heading4(context)),
                  Spacer(),
                  AppText(
                    'All',
                    style: TextStyles.body(context).copyWith(
                      color: Colors.black,
                      fontSize: AspectSize.scale(context, 12),
                    ),
                  ),
                  Icon(
                    Icons.navigate_next,
                    color: Colors.black.withValues(alpha:.5),
                  ),
                ],
              ),
            ),
            AppSpacing.sizedBoxMd,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: AppColor.white,
              ),
              padding: EdgeInsetsGeometry.only(
                left: AppSpacing.md,
                right: AppSpacing.sm,
                top: AppSpacing.lg,
                bottom: AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: AspectSize.scale(context, 25),
                    color: AppColor.primary,
                  ),
                  AppSpacing.sizedBoxMd,
                  AppText('Location', style: TextStyles.heading4(context)),
                  Spacer(),
                  AppText(
                    'All',
                    style: TextStyles.body(context).copyWith(
                      color: Colors.black,
                      fontSize: AspectSize.scale(context, 12),
                    ),
                  ),
                  Icon(
                    Icons.navigate_next,
                    color: Colors.black.withValues(alpha:.5),
                  ),
                ],
              ),
            ),
            AppSpacing.sizedBoxLg,
            Align(
              alignment: AlignmentGeometry.centerLeft,
              child: AppText(
                'Gender',
                style: TextStyles.heading4(
                  context,
                ).copyWith(color: Colors.black),
              ),
            ),
            AppSpacing.sizedBoxSm,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                genderOptions(
                  [Colors.brown.shade300, Colors.brown.shade500],
                  context,
                  label: 'All',
                  content: '1 time left today',
                  icon: Icons.transgender,
                  onTap: () {
                    context.push(RoutePath.findFriendScreen);
                  },
                ),
                genderOptions(
                  [Colors.purpleAccent.shade100, Colors.purpleAccent.shade700],
                  context,
                  label: 'Male',
                  content: '299 💎to match',
                  icon: Icons.male,
                ),
                genderOptions(
                  [Colors.blue.shade300, AppColor.activeBlue],
                  context,
                  label: 'Female',
                  content: '1299 💎to match',
                  icon: Icons.female,
                ),
              ],
            ),
            AppSpacing.sizedBoxMd,
            GestureDetector(
              onTap: () {
                // context.push(match)
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText('Match switch'),
                  Icon(
                    Icons.navigate_next,
                    color: Colors.black.withValues(alpha:.3),
                  ),
                ],
              ),
            ),
            Spacer(),
            JellyRectButton(
              width: ScreenSize.width,
              height: ScreenSize.width / 8,
              radius: 60,
              text: 'Unlock Pass',
            ),
          ],
        ),
      ),
    );
  }

  Widget genderOptions(
    List<Color> color,
    BuildContext context, {
    String? label,
    content,
    IconData? icon,
    void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: ScreenSize.height / 6,
        width: ScreenSize.width / 3.7,
        alignment: Alignment.center,
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.white.withValues(alpha:.9), width: 1),
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: color,
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(
              color: color.first.withValues(alpha:.4),
              offset: Offset(0, 0),
              spreadRadius: 2.5,
              blurRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColor.white,
              size: AspectSize.scale(context, 35),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              '$label',
              style: TextStyles.body(context)
                  .copyWith(color: AppColor.white)
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            AppSpacing.sizedBoxXs,
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Container(
                    margin: EdgeInsetsGeometry.only(right: 1),
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColor.white.withValues(alpha:.05),
                          AppColor.white.withValues(alpha:.3),
                        ],
                      ),
                    ),
                  ),
                ),
                Icon(
                  CupertinoIcons.suit_diamond_fill,
                  size: AspectSize.scale(context, 7),
                  color: AppColor.white.withValues(alpha:.3),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsetsGeometry.only(left: 1),
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColor.white.withValues(alpha:.3),
                          AppColor.white.withValues(alpha:.05),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              textAlign: TextAlign.center,
              '$content',
              style: TextStyles.body(context).copyWith(
                color: AppColor.white,
                fontSize: AspectSize.scale(context, 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
