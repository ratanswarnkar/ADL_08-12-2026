import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../shared/widgets/cached_image.dart';

class UserProgressSection extends ConsumerWidget {
  final double progress;
  final int remainingXP;
  final int currentLevel;
  final int currentXP;
  final int nextLevelXP;
  final int targetLevel;

  const UserProgressSection({
    super.key,
    required this.progress,
    required this.remainingXP,
    required this.currentLevel,
    required this.currentXP,
    required this.nextLevelXP,
    required this.targetLevel,
  });

  static String _resolveDisplayName({
    required String? name,
    required String? username,
  }) {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n;
    final u = username?.trim();
    if (u != null && u.isNotEmpty) return u;
    return 'User';
  }

  static String? _sanitizeAvatarUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    return url.replaceAll('%27', '').replaceAll("'", '').trim();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ScreenSize.init(context);

    final auth = ref.watch(authControllerProvider);
    final authUserId = int.tryParse(auth.user?.uid ?? '');
    final localUserAsync = ref.watch(localUserProvider);
    final localUser = localUserAsync.asData?.value;
    final localMatchesAuth =
        localUser != null &&
        authUserId != null &&
        authUserId > 0 &&
        localUser.id == authUserId;

    final displayName = localMatchesAuth
        ? _resolveDisplayName(
            name: localUser.name,
            username: localUser.username,
          )
        : _resolveDisplayName(
            name: auth.user?.displayName,
            username: null,
          );
    final avatarUrl = localMatchesAuth
        ? _sanitizeAvatarUrl(localUser.avatarUrl)
        : _sanitizeAvatarUrl(auth.user?.photoUrl);

    return Container(
      height: ScreenSize.height * 0.25,
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width * 0.05,
        vertical: ScreenSize.height * 0.02,
      ),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(Assets.assets.images.userLavel.userBanner.path),
          fit: BoxFit.fill,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 5),
            width: ScreenSize.width * 0.13,
            height: ScreenSize.width * 0.13,
            child: avatarUrl != null
                ? CachedCircleAvatar(
                    imageUrl: avatarUrl,
                    radius: ScreenSize.width * 0.065,
                    backgroundColor: Colors.purple.shade400,
                    placeholder: Container(
                      color: Colors.purple.shade400,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: Container(
                      color: Colors.purple.shade400,
                      child: Icon(
                        Icons.person,
                        color: AppColor.white,
                        size: 24,
                      ),
                    ),
                  )
                : CircleAvatar(
                    radius: ScreenSize.width * 0.065,
                    backgroundColor: Colors.purple.shade400,
                    child: AppText(
                      displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : 'U',
                      style: TextStyles.body1(context).copyWith(
                        color: AppColor.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),

          SizedBox(width: AppSpacing.md),

          // User info and progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User name
                AppText(
                  displayName,
                  style: TextStyles.heading4(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: AppSpacing.xs),

                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.diamond, size: 14, color: AppColor.white),
                          SizedBox(width: 4),
                          AppText(
                            'Lv.$currentLevel',
                            style: TextStyles.caption(context).copyWith(
                              color: AppColor.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md),

                // Progress bar
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),

                                child: AppText(
                                  '$currentXP/$nextLevelXP',
                                  style: TextStyles.caption(context).copyWith(
                                    color: AppColor.white.withValues(
                                      alpha: 0.9,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final progressValue = progress.clamp(
                                      0.0,
                                      1.0,
                                    );
                                    final markerPosition =
                                        constraints.maxWidth * progressValue;
                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: LinearProgressIndicator(
                                            value: progressValue,
                                            minHeight: 8,
                                            backgroundColor: Colors
                                                .grey
                                                .shade700
                                                .withValues(alpha: 0.5),
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  const Color(
                                                    0xFF58d5ff,
                                                  ), // Light blue/cyan color
                                                ),
                                          ),
                                        ),
                                        // Circular marker on progress bar
                                        Positioned(
                                          left: markerPosition - 4,
                                          top: 0,
                                          child: Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF58d5ff),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColor.white,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              SizedBox(width: AppSpacing.sm),
                              AppText(
                                'Lv.$targetLevel',
                                style: TextStyles.caption(context).copyWith(
                                  color: AppColor.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Spacer(),

                // SizedBox(height: AppSpacing.sm),
                RichText(
                  text: TextSpan(
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.white.withValues(alpha: 0.9),
                      fontSize: 11,
                    ),
                    children: [
                      const TextSpan(text: 'Still need '),
                      TextSpan(
                        text: '$remainingXP',
                        style: TextStyles.caption(context).copyWith(
                          color: const Color(
                            0xFFFFE7A3,
                          ), // Golden/light green highlight
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const TextSpan(text: ' experience points to upgrade'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
