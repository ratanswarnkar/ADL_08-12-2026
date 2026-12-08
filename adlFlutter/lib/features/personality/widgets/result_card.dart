import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/personality/models/question.dart';
import 'package:grandMastii/features/personality/utils/result_utils.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:intl/intl.dart';

/// A card widget to display individual test result
class ResultCard extends StatelessWidget {
  final TestResultHistory result;

  const ResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'MMM dd, yyyy • hh:mm a',
    ).format(DateTime.parse(result.createdAt));

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppColor.postTileBgDarkBlue.withValues(alpha:0.8),
            AppColor.postTileBgDarkBlue.withValues(alpha:0.4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColor.primary.withValues(alpha:0.2), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {}, // Add navigation if needed
            splashColor: AppColor.primary.withValues(alpha:0.1),
            highlightColor: AppColor.primary.withValues(alpha:0.05),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with title and score
                  _buildHeader(context),
                  SizedBox(height: AppSpacing.md),

                  // Progress bar
                  _buildProgressIndicator(context),
                  SizedBox(height: AppSpacing.md),

                  // Score details
                  _buildScoreDetails(context, formattedDate),

                  // Description if available
                  if (result.description.isNotEmpty) ...[
                    SizedBox(height: AppSpacing.sm),
                    _buildDescription(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // Icon and title
        Expanded(
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getTestIcon(result.title),
                  color: AppColor.primary,
                  size: 24,
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      result.title,
                      style: TextStyles.heading4(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                    ),
                    SizedBox(height: 2),
                    AppText(
                      ResultUtils.getPerformanceRating(
                        result.resultData.percent,
                      ),
                      style: TextStyles.caption(context).copyWith(
                        color: AppColor.white.withValues(alpha:0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Score badge
        _buildScoreBadge(context),
      ],
    );
  }

  Widget _buildScoreBadge(BuildContext context) {
    final scoreColor = ResultUtils.getScoreColor(result.resultData.percent);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scoreColor, scoreColor.withValues(alpha:0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: scoreColor.withValues(alpha:0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${result.resultData.percent}%',
            style: TextStyles.caption(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          SizedBox(width: 4),
          Icon(
            _getScoreIcon(result.resultData.percent),
            color: AppColor.white,
            size: 14,
          ),
        ],
      ),
    );
  }

  IconData _getTestIcon(String title) {
    if (title.toLowerCase().contains('communication')) {
      return Icons.chat_bubble_outline;
    } else if (title.toLowerCase().contains('personality')) {
      return Icons.person_outline;
    } else if (title.toLowerCase().contains('skill')) {
      return Icons.lightbulb_outline;
    } else {
      return Icons.assignment_turned_in_outlined;
    }
  }

  IconData _getScoreIcon(int percent) {
    if (percent >= 80) return Icons.emoji_events;
    if (percent >= 60) return Icons.thumb_up;
    return Icons.trending_up;
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final scoreColor = ResultUtils.getScoreColor(result.resultData.percent);
    final progress = result.resultData.percent / 100.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                'Performance Score',
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.white.withValues(alpha:0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              AppText(
                '${result.resultData.percent}%',
                style: TextStyles.caption(
                  context,
                ).copyWith(color: scoreColor, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: AppColor.white.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreDetails(BuildContext context, String formattedDate) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.score_outlined,
                    size: 16,
                    color: AppColor.white.withValues(alpha:0.7),
                  ),
                  SizedBox(width: 6),
                  AppText(
                    '${result.resultData.totalScore}/${result.resultData.maxScore} Points',
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white.withValues(alpha:0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColor.white.withValues(alpha:0.6),
                  ),
                  SizedBox(width: 6),
                  AppText(
                    formattedDate,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.white.withValues(alpha:0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Performance indicator
        _buildPerformanceIndicator(context),
      ],
    );
  }

  Widget _buildPerformanceIndicator(BuildContext context) {
    final scoreColor = ResultUtils.getScoreColor(result.resultData.percent);

    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [scoreColor.withValues(alpha:0.8), scoreColor.withValues(alpha:0.4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: scoreColor.withValues(alpha:0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: scoreColor.withValues(alpha:0.5), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getScoreIcon(result.resultData.percent),
            color: AppColor.white,
            size: 20,
          ),
          SizedBox(height: 2),
          AppText(
            ResultUtils.getPerformanceText(result.resultData.percent),
            style: TextStyles.caption(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha:0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.white.withValues(alpha:0.1), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: AppColor.white.withValues(alpha:0.6),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppText(
              result.description,
              style: TextStyles.caption(
                context,
              ).copyWith(color: AppColor.white.withValues(alpha:0.8), height: 1.4),
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}
