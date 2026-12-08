import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../models/question.dart';
import '../repository/test_repository.dart';

enum TestResultsStatus {
  initial,
  loading,
  loaded,
  error,
}

class TestResultsState {
  final TestResultsStatus status;
  final TestResultsResponse? results;
  final String? errorMessage;

  const TestResultsState({
    this.status = TestResultsStatus.initial,
    this.results,
    this.errorMessage,
  });

  TestResultsState copyWith({
    TestResultsStatus? status,
    TestResultsResponse? results,
    String? errorMessage,
  }) {
    return TestResultsState(
      status: status ?? this.status,
      results: results ?? this.results,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isLoading => status == TestResultsStatus.loading;
  bool get isLoaded => status == TestResultsStatus.loaded;
  bool get hasError => status == TestResultsStatus.error;
  bool get hasResults => results != null;
}

class TestResultsController extends StateNotifier<TestResultsState> {
  TestResultsController() : super(const TestResultsState()) {
    // Initialize if needed
  }

  final TestRepository _repository = TestRepository();

  /// Fetch test results for a user
  Future<void> fetchTestResults(int userId) async {
    state = state.copyWith(
      status: TestResultsStatus.loading,
      errorMessage: null,
    );

    try {
      final response = await _repository.getTestResults(userId);

      if (response.isSuccess && response.data != null) {
        final results = response.requiredData;

        state = TestResultsState(
          status: TestResultsStatus.loaded,
          results: results,
        );
      } else {
        state = state.copyWith(
          status: TestResultsStatus.error,
          errorMessage: response.error?.message ?? 'Failed to fetch test results',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: TestResultsStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Refresh results (clear local cache and fetch fresh data from API)
  Future<void> refreshResults(int userId) async {
    // Clear local cache first
    await _repository.clearLocalResults(userId);
    // Then fetch fresh data
    await fetchTestResults(userId);
  }

  /// Refresh results without clearing cache (for when we know data is updated)
  Future<void> refreshFromCache(int userId) async {
    // Set loading state to show refresh indicator
    state = state.copyWith(status: TestResultsStatus.loading);

    try {
      await fetchTestResults(userId);
      print('[TestResultsController] Results refreshed from cache');
    } catch (e) {
      print('[TestResultsController] Error refreshing results: $e');
      // If refresh fails, set error state
      state = state.copyWith(
        status: TestResultsStatus.error,
        errorMessage: 'Failed to refresh results: $e',
      );
    }
  }
}

final testResultsControllerProvider =
    StateNotifierProvider<TestResultsController, TestResultsState>(
  (ref) => TestResultsController(),
);

// Convenience providers
final testResultsProvider = Provider((ref) {
  final state = ref.watch(testResultsControllerProvider);
  return state.results?.resultList ?? [];
});

final testResultsLoadingProvider = Provider((ref) {
  final state = ref.watch(testResultsControllerProvider);
  return state.isLoading;
});