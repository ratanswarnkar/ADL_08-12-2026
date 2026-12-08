import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import '../models/contribution_entry.dart';

/// Widget for displaying a contribution list entry
class ContributionItemWidget extends StatelessWidget {
  final ContributionEntry entry;

  const ContributionItemWidget({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          ClipOval(
            child: CachedImage(
              imageUrl: entry.avatarUrl ?? '',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              placeholder: Container(
                width: 50,
                height: 50,
                color: Colors.grey.withValues(alpha: 0.3),
                child: Icon(
                  Icons.person,
                  color: AppColor.white.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          AppSpacing.sizedBoxSm,
          // Name and username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  entry.name,
                  style: TextStyles.body1(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (entry.username != null)
                  AppText(
                    entry.username!,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.white.withValues(alpha: 0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          // Gift count and value
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 16,
                  ),
                  AppSpacing.sizedBoxXs,
                  AppText(
                    '${entry.giftCount}',
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              AppSpacing.sizedBoxXs,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    Graphics.goldCoinIcon,
                    width: 16,
                    height: 16,
                  ),
                  AppSpacing.sizedBoxXs,
                  AppText(
                    _formatValue(entry.totalValue),
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatValue(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}
