import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/settings/models/personality_test.dart';
import 'package:grandMastii/features/voice_call/widgets/bg_galaxy_look.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/color_const.dart';
import '../../profile/providers/local_user_provider.dart';
import '../providers/test_provider.dart';
import '../providers/test_results_provider.dart';
import '../view/test_options_content.dart';

class TestQuesScreen extends ConsumerStatefulWidget {
  final PersonalityTest? personalityTest;

  const TestQuesScreen({super.key, this.personalityTest});

  @override
  ConsumerState<TestQuesScreen> createState() => _TestQuesScreenState();
}

class _TestQuesScreenState extends ConsumerState<TestQuesScreen> {
  @override
  void initState() {
    super.initState();

    // Reset state and fetch test data when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final testController = ref.read(testControllerProvider.notifier);
      final testResultsController = ref.read(testResultsControllerProvider.notifier);
      final userAsync = ref.watch(localUserProvider);

      testController.reset(); // Reset state

      // Set up callback to refresh results and analytics after test submission
      testController.onResultsRefreshNeeded = () async {
        final user = userAsync.value;
        if (user != null) {
          // Small delay to ensure database operations complete
          await Future.delayed(const Duration(milliseconds: 500));

          // Refresh test results
          testResultsController.refreshFromCache(user.id);

          // Invalidate and refresh analytics and taken tests providers
          ref.invalidate(reactiveUserAnalyticsProvider(user.id));
          ref.invalidate(reactiveTakenTestsProvider(user.id));
        }
      };

      if (widget.personalityTest != null) {
        testController.fetchTest(widget.personalityTest!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final testState = ref.watch(testControllerProvider);
    final testController = ref.read(testControllerProvider.notifier);
    final userAsync = ref.watch(localUserProvider);

    return Scaffold(
      backgroundColor: AppColor.bottomNavDarkBg,
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        elevation: 0,

        backgroundColor: Colors.transparent,
        title: widget.personalityTest?.title ?? '',
        textColor: AppColor.white,
        foregroundColor: AppColor.bottomNavDarkBg,
      ),
      body: BgGalaxyLook(
        child: Container(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.md,
            bottom: AppSpacing.bottomPad(context),
          ),
          child: testState.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColor.white,
                    strokeWidth: 2,
                  ),
                )
              : testState.isSubmitting
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColor.white,
                    strokeWidth: 2,
                  ),
                )
              : testState.isSubmitted
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        'Test Completed!',
                        style: TextStyles.heading2(context).copyWith(color: AppColor.white),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.sizedBoxMd,
                      if (testState.submitResponse?.result != null) ...[
                        AppText(
                          'Your Score: ${testState.submitResponse!.result!.totalScore}/${testState.submitResponse!.result!.maxScore}',
                          style: TextStyles.body(context).copyWith(color: AppColor.primary),
                          textAlign: TextAlign.center,
                        ),
                        AppSpacing.sizedBoxSm,
                        AppText(
                          'Percentage: ${testState.submitResponse!.result!.percent}%',
                          style: TextStyles.body(context).copyWith(color: AppColor.white),
                          textAlign: TextAlign.center,
                        ),
                        AppSpacing.sizedBoxMd,
                      ],
                      AppText(
                        testState.submitResponse?.message ?? 'Test submitted successfully!',
                        style: TextStyles.body(context).copyWith(color: AppColor.white.withValues(alpha:0.8)),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.sizedBoxLg,
                      AppButton(
                        text: 'Take Another Test',
                        isEnabled: true,
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                )
              : testState.hasError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        'Error loading test',
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: AppColor.white),
                      ),
                      AppSpacing.sizedBoxMd,
                      AppText(
                        testState.errorMessage ?? 'Unknown error',
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: AppColor.white.withValues(alpha:0.7)),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.sizedBoxMd,
                      AppButton(
                        text: 'Retry',
                        isEnabled: true,
                        onPressed: () {
                          if (widget.personalityTest != null) {
                            testController.fetchTest(
                              widget.personalityTest!.id,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    SizedBox(height: ScreenSize.height / 8),
                    if (testState.currentQuestion != null) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md,
                        ),
                        width: ScreenSize.width,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColor.primary.withValues(alpha:.2),
                          border: Border.all(color: AppColor.primary),
                        ),
                        child: AppText(
                          testState.currentQuestion!.questionText,
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: AppColor.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      AppSpacing.sizedBoxLg,
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha:.6),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: AppText(
                          testState.progressText,
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: AppColor.white),
                        ),
                      ),
                      SizedBox(height: ScreenSize.height / 12),
                      SizedBox(height: ScreenSize.height / 20),
                      ...testState.currentQuestion!.options.map(
                        (option) => Column(
                          children: [
                            AppButton(
                              text: option.optionText,
                              isEnabled: true,
                              shadowAllowed: false,
                              border:
                                  testState.isOptionSelected(
                                    testState.currentQuestion!.id,
                                    option.id,
                                  )
                                  ? Border.all(color: AppColor.white, width: 1)
                                  : null,
                              color:
                                  !testState.isOptionSelected(
                                    testState.currentQuestion!.id,
                                    option.id,
                                  )
                                  ? Colors.grey.withValues(alpha:.15)
                                  : null,
                              onPressed: () {
                                testController.selectAnswer(option.id);
                                if (!testState.isLastQuestion) {
                                  testController.nextQuestion();
                                } else {
                                  debugPrint('Test completed!');
                                }
                              },
                            ),
                            AppSpacing.sizedBoxLg,
                          ],
                        ),
                      ),
                    ],
                    Spacer(),
                    if (testState.totalQuestions > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (!testState.isFirstQuestion)
                            AppButton(
                              text: 'Previous',
                              isEnabled: true,
                              onPressed: testController.previousQuestion,
                              width: ScreenSize.width * 0.4,
                            )
                          else
                            SizedBox(width: ScreenSize.width * 0.4),
                          if (!testState.isLastQuestion)
                            AppButton(
                              text: 'Next',
                              isEnabled: true,
                              onPressed: testController.nextQuestion,
                              width: ScreenSize.width * 0.4,
                            )
                          else
                            AppButton(
                              text: 'Finish',
                              isEnabled: true,
                              onPressed: () async {
                                final user = userAsync.value;
                                if (user != null) {
                                  await testController.submitTest(user.id);
                                }
                              },
                              width: ScreenSize.width * 0.4,
                            ),
                        ],
                      ),
                    AppSpacing.sizedBoxMd,
                  ],
                ),
        ),
      ),
    );
  }
}
