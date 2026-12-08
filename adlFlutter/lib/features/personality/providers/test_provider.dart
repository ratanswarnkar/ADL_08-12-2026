import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../models/question.dart';
import '../repository/test_repository.dart';
import 'test_state.dart';

class TestController extends StateNotifier<TestState> {
  TestController() : super(const TestState()) {
    // Initialize if needed
  }

  final TestRepository _repository = TestRepository();

  // Callback to refresh results after test submission
  Function()? onResultsRefreshNeeded;

  /// Check if user can take a specific test (hasn't taken it before)
  Future<bool> canUserTakeTest(int userId, int testId) async {
    return !(await _repository.hasUserTakenTest(userId, testId));
  }

  /// Fetch test data with questions
  Future<void> fetchTest(int testId) async {
    state = state.copyWith(
      status: TestStatus.loading,
      errorMessage: null,
      selectedAnswers: {}, // Clear previous answers when starting new test
    );

    try {
      final response = await _repository.fetchTest(testId);

      if (response.isSuccess && response.data != null) {
        final testData = response.requiredData;

        state = TestState(
          status: TestStatus.loaded,
          testData: testData,
          currentQuestionIndex: 0, // Start from first question
        );
      } else {
        state = state.copyWith(
          status: TestStatus.error,
          errorMessage: response.error?.message ?? 'Failed to fetch test',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: TestStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Move to next question
  void nextQuestion() {
    if (state.isLastQuestion) return;

    state = state.copyWith(
      currentQuestionIndex: state.currentQuestionIndex + 1,
    );
  }

  /// Move to previous question
  void previousQuestion() {
    if (state.isFirstQuestion) return;

    state = state.copyWith(
      currentQuestionIndex: state.currentQuestionIndex - 1,
    );
  }

  /// Go to specific question
  void goToQuestion(int index) {
    if (index < 0 || index >= state.totalQuestions) return;

    state = state.copyWith(
      currentQuestionIndex: index,
    );
  }

  /// Select an answer for the current question
  void selectAnswer(int optionId) {
    if (state.currentQuestion == null) return;

    final questionId = state.currentQuestion!.id;
    final updatedAnswers = Map<int, int>.from(state.selectedAnswers);
    updatedAnswers[questionId] = optionId;

    state = state.copyWith(selectedAnswers: updatedAnswers);
  }

  /// Submit test answers
  Future<void> submitTest(int userId) async {
    if (state.testData == null || state.selectedAnswers.isEmpty) return;

    state = state.copyWith(
      status: TestStatus.submitting,
      errorMessage: null,
    );

    try {
      // Convert selected answers to TestAnswer objects
      final answers = state.selectedAnswers.entries
          .map((entry) => TestAnswer(
                questionId: entry.key,
                optionId: entry.value,
              ))
          .toList();

      final request = TestSubmitRequest(
        userId: userId,
        testId: state.testData!.test.id,
        answers: answers,
      );

      final response = await _repository.submitTest(request);

      if (response.isSuccess && response.data != null) {
        final submitResponse = response.requiredData;

        state = state.copyWith(
          status: TestStatus.submitted,
          submitResponse: submitResponse,
        );

        // Trigger results refresh since new data is available
        // Note: The refresh happens asynchronously, so UI will update when providers re-evaluate
        onResultsRefreshNeeded?.call();
      } else {
        state = state.copyWith(
          status: TestStatus.error,
          errorMessage: response.error?.message ?? 'Failed to submit test',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: TestStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Reset the test state
  void reset() {
    state = const TestState();
  }
}

final testControllerProvider =
    StateNotifierProvider<TestController, TestState>(
  (ref) => TestController(),
);

// Convenience providers
final testDataProvider = Provider((ref) {
  final state = ref.watch(testControllerProvider);
  return state.testData;
});

final currentQuestionProvider = Provider((ref) {
  final state = ref.watch(testControllerProvider);
  return state.currentQuestion;
});

final testProgressProvider = Provider((ref) {
  final state = ref.watch(testControllerProvider);
  return state.progressText;
});