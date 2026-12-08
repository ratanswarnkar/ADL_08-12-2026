import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Widget showing weekly rankings for gift givers
class WeeklyRankingsWidget extends ConsumerWidget {
  const WeeklyRankingsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Connect to backend API to get weekly rankings
    // For now, showing placeholder UI
    final mostGiftGivers = <Map<String, dynamic>>[]; // Placeholder
    final coupleGifts = <Map<String, dynamic>>[]; // Placeholder
    final eventGifts = <Map<String, dynamic>>[]; // Placeholder

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColor.primary.withValues(alpha: 0.2),
            Colors.purpleAccent.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColor.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: Colors.amber,
                size: 24,
              ),
              AppSpacing.sizedBoxSm,
              AppText(
                'Weekly Rankings',
                style: TextStyles.heading3(context).copyWith(
                  color: AppColor.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxMd,
          // Most gift givers
          _buildRankingSection(
            context,
            title: 'Most Gift Givers',
            rankings: mostGiftGivers,
            icon: Icons.stars,
          ),
          AppSpacing.sizedBoxMd,
          // Gifts to couples
          _buildRankingSection(
            context,
            title: 'Gifts to Couples',
            rankings: coupleGifts,
            icon: Icons.favorite,
          ),
          AppSpacing.sizedBoxMd,
          // Event gifts
          _buildRankingSection(
            context,
            title: 'Event Gifts',
            rankings: eventGifts,
            icon: Icons.celebration,
          ),
        ],
      ),
    );
  }

  Widget _buildRankingSection(
    BuildContext context, {
    required String title,
    required List<Map<String, dynamic>> rankings,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColor.primary, size: 18),
            AppSpacing.sizedBoxXs,
            AppText(
              title,
              style: TextStyles.body(context).copyWith(
                color: AppColor.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        AppSpacing.sizedBoxSm,
        if (rankings.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: AppText(
              'No rankings yet',
              style: TextStyles.caption(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.7),
              ),
            ),
          )
        else
          ...rankings.take(3).map((ranking) {
            final rank = rankings.indexOf(ranking) + 1;
            return _buildRankingItem(context, ranking, rank);
          }),
      ],
    );
  }

  Widget _buildRankingItem(
    BuildContext context,
    Map<String, dynamic> ranking,
    int rank,
  ) {
    final name = ranking['name'] as String? ?? 'Unknown';
    final avatarUrl = ranking['avatar_url'] as String? ?? '';
    final giftCount = ranking['gift_count'] as int? ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: rank <= 3
                  ? AppColor.primary
                  : Colors.grey.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AppText(
                '#$rank',
                style: TextStyles.caption2(context).copyWith(
                  color: AppColor.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          AppSpacing.sizedBoxSm,
          CachedCircleAvatar(
            imageUrl: avatarUrl,
            radius: 20,
          ),
          AppSpacing.sizedBoxSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  name,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppText(
                  '$giftCount gifts',
                  style: TextStyles.caption2(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.7),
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

