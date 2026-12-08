import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/personality/data_source/test_local_data_source.dart';
import 'package:grandMastii/features/personality/models/question.dart';
import 'package:grandMastii/features/personality/utils/result_utils.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Provider for user analytics
final userAnalyticsProvider = FutureProvider.family<FinalAnalytics?, int>((
  ref,
  userId,
) async {
  final localDataSource = TestLocalDataSource();
  return await localDataSource.getFinalAnalytics(userId);
});

/// Reactive analytics provider that can be invalidated
final reactiveUserAnalyticsProvider =
    FutureProvider.family<FinalAnalytics?, int>((ref, userId) async {
      final localDataSource = TestLocalDataSource();
      return await localDataSource.getFinalAnalytics(userId);
    });

/// Provider for taken tests
final takenTestsProvider = FutureProvider.family<Set<int>, int>((
  ref,
  userId,
) async {
  final localDataSource = TestLocalDataSource();
  final results = await localDataSource.getTestResults(userId);
  return results.map((result) => result.testId).toSet();
});

/// Reactive taken tests provider that can be invalidated
final reactiveTakenTestsProvider = FutureProvider.family<Set<int>, int>((
  ref,
  userId,
) async {
  final localDataSource = TestLocalDataSource();
  final results = await localDataSource.getTestResults(userId);
  return results.map((result) => result.testId).toSet();
});

class TestOptionsContent extends ConsumerWidget {
  const TestOptionsContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(localUserProvider).value;
    final personalityTests = ref.watch(personalityTestsProvider);
    final userAnalyticsAsync = user != null
        ? ref.watch(reactiveUserAnalyticsProvider(user.id))
        : null;
    final takenTestsAsync = user != null
        ? ref.watch(reactiveTakenTestsProvider(user.id))
        : null;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            if (user != null)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColor.primary.withValues(alpha:.1),
                  border: Border.all(color: AppColor.primary),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppColor.white,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: CachedImage(
                            imageUrl: user.avatarUrl ?? '',
                            borderRadius: BorderRadius.circular(23),
                            width: ScreenSize.width / 7.5,
                            height: ScreenSize.width / 7.5,
                            fit: BoxFit.cover,
                          ),
                        ),
                        AppSpacing.sizedBoxMd,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              user.name ?? 'Anonymous',
                              style: TextStyles.heading4(
                                context,
                              ).copyWith(color: AppColor.white),
                            ),
                            AppSpacing.sizedBoxSm,
                            AppText(
                              'Match the best mate for you',
                              style: TextStyles.caption(context).copyWith(),
                            ),
                          ],
                        ),
                      ],
                    ),
                    AppSpacing.sizedBoxMd,
                    // Analytics Display
                    Container(
                      height: ScreenSize.height / 5,
                      width: ScreenSize.width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          colors: [
                            AppColor.primary.withValues(alpha:0.1),
                            AppColor.primary.withValues(alpha:0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: AppColor.primary.withValues(alpha:0.2),
                          width: 1,
                        ),
                      ),
                      child: userAnalyticsAsync != null
                          ? userAnalyticsAsync.when(
                              data: (analytics) => analytics != null
                                  ? _buildAnalyticsContent(context, analytics)
                                  : _buildNoAnalyticsContent(context),
                              loading: () => _buildAnalyticsLoading(context),
                              error: (error, stack) =>
                                  _buildAnalyticsError(context),
                            )
                          : _buildNoAnalyticsContent(context),
                    ),
                    AppSpacing.sizedBoxMd,
                  ],
                ),
              ),
            ..._buildTestList(context, ref, personalityTests, takenTestsAsync),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTestList(
    BuildContext context,
    WidgetRef ref,
    List<dynamic> personalityTests,
    AsyncValue<Set<int>>? takenTestsAsync,
  ) {
    if (takenTestsAsync == null) {
      return [_buildDefaultTestList(context, ref, personalityTests)];
    }

    return takenTestsAsync.when(
      data: (takenTests) => [
        _buildSmartTestList(context, ref, personalityTests, takenTests),
      ],
      loading: () => [const Center(child: CircularProgressIndicator())],
      error: (error, stack) => [
        _buildDefaultTestList(context, ref, personalityTests),
      ],
    );
  }

  Widget _buildSmartTestList(
    BuildContext context,
    WidgetRef ref,
    List<dynamic> personalityTests,
    Set<int> takenTests,
  ) {
    // Find the first available test (not taken)
    int? firstAvailableIndex;
    for (int i = 0; i < personalityTests.length; i++) {
      if (!takenTests.contains(personalityTests[i].id)) {
        firstAvailableIndex = i;
        break;
      }
    }

    return ListView.separated(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: personalityTests.length,
      separatorBuilder: (context, index) => AppSpacing.sizedBoxMd,
      itemBuilder: (context, index) {
        final test = personalityTests[index];
        final isTaken = takenTests.contains(test.id);
        final isFirstAvailable = index == firstAvailableIndex;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: isFirstAvailable
                ? Border.all(color: AppColor.primary, width: 2)
                : null,
            boxShadow: isFirstAvailable
                ? [
                    BoxShadow(
                      color: AppColor.primary.withValues(alpha:0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Container(
                height: ScreenSize.height / 6,
                width: ScreenSize.width,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(8),
                    topLeft: Radius.circular(8),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(
                      'https://picsum.photos/seed/personality${test.id}/1200/600',
                    ),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
                child: isFirstAvailable
                    ? Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(8),
                            topLeft: Radius.circular(8),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              AppColor.primary.withValues(alpha:0.1),
                              Colors.transparent,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            margin: EdgeInsets.all(8),
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AppText(
                              'NEXT',
                              style: TextStyles.caption(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                width: ScreenSize.width,
                decoration: BoxDecoration(
                  color: AppColor.white,
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            test.title,
                            style: TextStyles.body(context),
                          ),
                        ),
                        if (isTaken)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha:0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.green.withValues(alpha:0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 14,
                                  color: Colors.green,
                                ),
                                SizedBox(width: 4),
                                AppText(
                                  'Completed',
                                  style: TextStyles.caption(context).copyWith(
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    AppText(
                      test.description,
                      style: TextStyles.caption(context),
                    ),
                    if (!isTaken) ...[
                      AppSpacing.sizedBoxMd,
                      AppButton(
                        height: 45,
                        onPressed: () {
                          context.push(
                            RoutePath.personalityTestQuesScreen,
                            extra: test,
                          );
                        },
                        text: isFirstAvailable
                            ? 'Start Next Test'
                            : 'Take the test',
                        iconAlign: 'left',
                        icon: Icons.book,
                        mainAxisAlignment: MainAxisAlignment.center,
                        isEnabled: true,
                      ),
                    ] else ...[
                      AppSpacing.sizedBoxMd,
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha:0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: AppText(
                            'Test Completed',
                            style: TextStyles.caption(context).copyWith(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDefaultTestList(
    BuildContext context,
    WidgetRef ref,
    List<dynamic> personalityTests,
  ) {
    return ListView.separated(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: personalityTests.length,
      separatorBuilder: (context, index) => AppSpacing.sizedBoxMd,
      itemBuilder: (context, index) {
        final test = personalityTests[index];
        return Column(
          children: [
            Container(
              height: ScreenSize.height / 6,
              width: ScreenSize.width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  topLeft: Radius.circular(10),
                ),
                image: DecorationImage(
                  image: NetworkImage(
                    'https://picsum.photos/seed/personality${test.id}/1200/600',
                  ),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              width: ScreenSize.width,
              decoration: BoxDecoration(
                color: AppColor.white,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(test.title, style: TextStyles.body(context)),
                  AppText(test.description, style: TextStyles.caption(context)),
                  AppSpacing.sizedBoxMd,
                  AppButton(
                    height: 45,
                    onPressed: () {
                      context.push(
                        RoutePath.personalityTestQuesScreen,
                        extra: test,
                      );
                    },
                    text: 'Take the test',
                    iconAlign: 'left',
                    icon: Icons.book,
                    mainAxisAlignment: MainAxisAlignment.center,
                    isEnabled: true,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnalyticsContent(
    BuildContext context,
    FinalAnalytics analytics,
  ) {
    final ratingColor = ResultUtils.getScoreColor(analytics.averagePercent);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildAnalyticsItem(
                context,
                'Tests Taken',
                analytics.totalTests.toString(),
                Icons.assignment_turned_in,
                AppColor.primary,
              ),
              _buildAnalyticsItem(
                context,
                'Average',
                '${analytics.averagePercent}%',
                Icons.trending_up,
                ratingColor,
              ),
              _buildAnalyticsItem(
                context,
                'Best',
                '${analytics.bestPercent}%',
                Icons.emoji_events,
                Colors.green,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: ratingColor.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ratingColor.withValues(alpha:0.3), width: 1),
            ),
            child: AppText(
              'Rating: ${analytics.rating}',
              style: TextStyles.caption(
                context,
              ).copyWith(color: ratingColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: color.withValues(alpha:0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(height: 4),
        AppText(
          value,
          style: TextStyles.caption(context).copyWith(
            color: AppColor.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        AppText(
          label,
          style: TextStyles.caption(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:0.7), fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildNoAnalyticsContent(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 48,
            color: AppColor.white.withValues(alpha:0.5),
          ),
          SizedBox(height: AppSpacing.sm),
          AppText(
            'Complete tests to see your analytics',
            style: TextStyles.caption(
              context,
            ).copyWith(color: AppColor.white.withValues(alpha:0.7)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsLoading(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary),
        ),
      ),
    );
  }

  Widget _buildAnalyticsError(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 32,
            color: Colors.redAccent.withValues(alpha:0.7),
          ),
          SizedBox(height: AppSpacing.xs),
          AppText(
            'Analytics unavailable',
            style: TextStyles.caption(
              context,
            ).copyWith(color: AppColor.white.withValues(alpha:0.7)),
          ),
        ],
      ),
    );
  }
}
