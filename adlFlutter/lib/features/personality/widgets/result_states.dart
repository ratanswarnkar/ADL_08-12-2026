import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

/// Loading state widget for test results
class TestResultsLoadingState extends StatelessWidget {
  const TestResultsLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColor.postTileBgDarkBlue.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: AppColor.white,
                    strokeWidth: 3,
                    backgroundColor: AppColor.white.withValues(alpha: 0.1),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                AppText(
                  'Loading your results...',
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w500,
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

/// Error state widget for test results
class TestResultsErrorState extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback onRetry;

  const TestResultsErrorState({
    super.key,
    this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColor.postTileBgDarkBlue.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.red.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 48,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            AppText(
              'Oops! Something went wrong',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSpacing.sm),
            AppText(
              errorMessage ??
                  'We couldn\'t load your test results. Please try again.',
              style: TextStyles.body(
                context,
              ).copyWith(color: AppColor.white.withValues(alpha: 0.7)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh),
              label: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: AppColor.white,
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state widget for test results
class TestResultsEmptyState extends StatelessWidget {
  const TestResultsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SafeArea(
        bottom: true,
        top: false,
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          padding: EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColor.postTileBgDarkBlue.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColor.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColor.primary.withValues(alpha: 0.2),
                      AppColor.primary.withValues(alpha: 0.1),
                    ],
                  ),
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.psychology_outlined,
                  color: AppColor.primary,
                  size: 64,
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              AppText(
                'Ready to Discover Yourself?',
                style: TextStyles.heading4(
                  context,
                ).copyWith(color: AppColor.white, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.md),
              AppText(
                'Take personality tests to unlock insights about your communication style, strengths, and areas for growth.',
                style: TextStyles.body(context).copyWith(
                  color: AppColor.white.withValues(alpha: 0.8),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.lg),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back, color: AppColor.primary, size: 20),
                    SizedBox(width: AppSpacing.sm),
                    AppText(
                      'Browse Available Tests',
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
