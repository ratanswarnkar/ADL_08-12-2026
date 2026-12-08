import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import '../models/leaderboard_entry.dart';

/// Widget for displaying a leaderboard entry
class LeaderboardItemWidget extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool isCurrentUser;

  const LeaderboardItemWidget({
    super.key,
    required this.entry,
    this.isCurrentUser = false,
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
        color: isCurrentUser
            ? AppColor.primary.withValues(alpha: 0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Rank badge
          _buildRankBadge(context),
          AppSpacing.sizedBoxSm,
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
                Row(
                  children: [
                    Flexible(
                      child: AppText(
                        entry.name,
                        style: TextStyles.body1(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (entry.badge != null) ...[
                      AppSpacing.sizedBoxXs,
                      _buildBadgeIcon(context, entry.badge!),
                    ],
                    if (entry.countryFlag != null) ...[
                      AppSpacing.sizedBoxXs,
                      AppText(
                        entry.countryFlag!,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ],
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
          // Score
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                Graphics.goldCoinIcon,
                width: 20,
                height: 20,
              ),
              AppSpacing.sizedBoxXs,
              AppText(
                _formatScore(entry.score),
                style: TextStyles.body1(context).copyWith(
                  color: AppColor.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRankBadge(BuildContext context) {
    if (entry.rank <= 3) {
      // Gold, Silver, Bronze badges
      Color badgeColor;
      IconData badgeIcon;
      
      switch (entry.rank) {
        case 1:
          badgeColor = const Color(0xFFFFD700); // Gold
          badgeIcon = Icons.emoji_events;
          break;
        case 2:
          badgeColor = const Color(0xFFC0C0C0); // Silver
          badgeIcon = Icons.emoji_events;
          break;
        case 3:
          badgeColor = const Color(0xFFCD7F32); // Bronze
          badgeIcon = Icons.emoji_events;
          break;
        default:
          badgeColor = AppColor.primary;
          badgeIcon = Icons.star;
      }

      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: badgeColor.withValues(alpha: 0.3),
          shape: BoxShape.circle,
          border: Border.all(
            color: badgeColor,
            width: 2,
          ),
        ),
        child: Icon(
          badgeIcon,
          color: badgeColor,
          size: 24,
        ),
      );
    } else {
      // Regular rank number
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: AppText(
            '#${entry.rank}',
            style: TextStyles.body1(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
  }

  Widget _buildBadgeIcon(BuildContext context, String badge) {
    // Map badge names to icons
    IconData iconData;
    Color iconColor;

    switch (badge.toLowerCase()) {
      case 'crown':
      case 'king':
        iconData = Icons.workspace_premium;
        iconColor = Colors.amber;
        break;
      case 'heart':
        iconData = Icons.favorite;
        iconColor = Colors.red;
        break;
      case 'medal':
        iconData = Icons.military_tech;
        iconColor = Colors.blue;
        break;
      default:
        iconData = Icons.star;
        iconColor = AppColor.primary;
    }

    return Icon(
      iconData,
      size: 18,
      color: iconColor,
    );
  }

  String _formatScore(double score) {
    if (score >= 1000000) {
      return '${(score / 1000000).toStringAsFixed(1)}M';
    } else if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1)}K';
    }
    return score.toStringAsFixed(0);
  }
}
