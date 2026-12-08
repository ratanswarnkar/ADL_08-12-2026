import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/personality/providers/test_results_provider.dart';
import 'package:grandMastii/features/personality/widgets/result_card.dart';
import 'package:grandMastii/features/personality/widgets/result_states.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TestResultsContent extends ConsumerStatefulWidget {
  const TestResultsContent({super.key});

  @override
  ConsumerState<TestResultsContent> createState() => _TestResultsContentState();
}

class _TestResultsContentState extends ConsumerState<TestResultsContent> {
  @override
  void initState() {
    super.initState();
    // Fetch results when the widget is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchResults();
    });
  }

  void _fetchResults() {
    final userAsync = ref.read(localUserProvider);
    final user = userAsync.value;
    if (user != null) {
      ref.read(testResultsControllerProvider.notifier).fetchTestResults(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultsState = ref.watch(testResultsControllerProvider);
    final results = ref.watch(testResultsProvider);
    final isLoading = ref.watch(testResultsLoadingProvider);

    // Show loading state
    if (isLoading) {
      return const TestResultsLoadingState();
    }

    // Show error state
    if (resultsState.hasError) {
      return TestResultsErrorState(
        errorMessage: resultsState.errorMessage,
        onRetry: _fetchResults,
      );
    }

    // Show empty state
    if (results.isEmpty) {
      return const TestResultsEmptyState();
    }

    // Show results list
    return _buildResultsList(results);
  }

  Widget _buildResultsList(List<dynamic> results) {
    return RefreshIndicator(
      onRefresh: () async {
        final userAsync = ref.read(localUserProvider);
        final user = userAsync.value;
        if (user != null) {
          await ref.read(testResultsControllerProvider.notifier).refreshResults(user.id);
        }
      },
      color: AppColor.primary,
      backgroundColor: AppColor.bottomNavDarkBg,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final result = results[index];
          return ResultCard(result: result);
        },
      ),
    );
  }

}