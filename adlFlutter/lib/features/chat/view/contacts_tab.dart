import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ContactsTab extends ConsumerWidget {
  const ContactsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(localUserProvider);
    final followersFollowingNotifier = ref.watch(followersFollowingProvider);

    return userAsync.when(
      data: (user) {
        // Fetch followers/following data if not already loaded
        if (user != null && !followersFollowingNotifier.isLoaded(user.id)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            followersFollowingNotifier.fetchFollowersFollowing(user.id);
          });
        }
        final friendsCount = user != null
            ? followersFollowingNotifier.getFriendsCount(user.id)
            : 0;

        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          children: [
            // Friends tile - navigate to friends screen
            contentTile(
              Icons.people,
              TranslationKeys.chatFriends.tr(ref),
              context,
              count: friendsCount,
              onTap: () => context.push(
                RoutePath.followersFollowingScreen,
                extra: {'userId': user?.id ?? 0, 'displayMode': 'friends'},
              ),
            ),
            AppSpacing.sizedBoxMd,
            // Followers tile - navigate to followers screen
            contentTile(
              Icons.add_circle_outline,
              TranslationKeys.chatFollowers.tr(ref),
              context,
              count: user?.followers ?? 0,
              onTap: () => context.push(
                RoutePath.followersFollowingScreen,
                extra: {'userId': user?.id ?? 0, 'displayMode': 'followers'},
              ),
            ),
            AppSpacing.sizedBoxMd,
            // Following tile - navigate to following screen
            contentTile(
              Icons.star,
              TranslationKeys.chatFollowing.tr(ref),
              context,
              count: user?.following ?? 0,
              onTap: () => context.push(
                RoutePath.followersFollowingScreen,
                extra: {'userId': user?.id ?? 0, 'displayMode': 'following'},
              ),
            ),
            AppSpacing.sizedBoxMd,
            // Family tile - placeholder for now
            // contentTile(
            //   CupertinoIcons.home,
            //   TranslationKeys.chatFamily.tr(ref),
            //   context,
            //   count: 0, // TODO: Implement family count from API
            //   onTap: () {
            //     // TODO: Navigate to family screen when implemented
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(
            //         content: AppText(
            //           'Family feature coming soon!',
            //           style: TextStyles.body(context).copyWith(
            //             color: AppColor.white,
            //           ),
            //         ),
            //         backgroundColor: AppColor.primary,
            //         duration: const Duration(seconds: 2),
            //       ),
            //     );
            //   },
            // ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: AppText(
          'Failed to load user data',
          style: TextStyles.body(context),
        ),
      ),
    );
  }

  Widget contentTile(
    IconData icon,
    String text,
    BuildContext context, {
    int count = 0,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.4),
          // color: const Color(0xff5a033c).withValues(alpha: 0.4),
          // gradient: LinearGradient(
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          //   colors: [
          //     // Color(0xFFFA6D9A),
          //     // Color(0xFFFFA6D9),
          //     // Color(0xFFFF6D9A),
          //     Color(0xFFFFE4A8), // white highlight
          //     Color(0xFFFFF2D1), // very soft champagne
          //     Color(0xFFFFE4A8), // light golden tint
          //   ],
          // ),
          // color: Colors.pink,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: AppColor.bottomNavDarkBg),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: AppText(
                text,
                color: Colors.black,
                fontSize: TextStyles.heading4(context).fontSize,
                fontWeight: TextStyles.body(context).fontWeight,
              ),
            ),
            if (count > 0)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppText(
                  count.toString(),
                  style: TextStyles.viewAllBtn(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            AppSpacing.sizedBoxSm,
            Icon(Icons.navigate_next, size: 25, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
