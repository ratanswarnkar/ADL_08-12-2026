import '../models/question.dart';

enum TestStatus {
  initial,
  loading,
  loaded,
  error,
  submitting,
  submitted,
}

class TestState {
  final TestStatus status;
  final TestWithQuestions? testData;
  final String? errorMessage;
  final int currentQuestionIndex;
  final Map<int, int> selectedAnswers; // questionId -> optionId
  final TestSubmitResponse? submitResponse;

  const TestState({
    this.status = TestStatus.initial,
    this.testData,
    this.errorMessage,
    this.currentQuestionIndex = 0,
    this.selectedAnswers = const {},
    this.submitResponse,
  });

  TestState copyWith({
    TestStatus? status,
    TestWithQuestions? testData,
    String? errorMessage,
    int? currentQuestionIndex,
    Map<int, int>? selectedAnswers,
    TestSubmitResponse? submitResponse,
  }) {
    return TestState(
      status: status ?? this.status,
      testData: testData ?? this.testData,
      errorMessage: errorMessage ?? this.errorMessage,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      submitResponse: submitResponse ?? this.submitResponse,
    );
  }

  bool get isLoading => status == TestStatus.loading;
  bool get isLoaded => status == TestStatus.loaded;
  bool get hasError => status == TestStatus.error;
  bool get hasTestData => testData != null;
  bool get isSubmitting => status == TestStatus.submitting;
  bool get isSubmitted => status == TestStatus.submitted;
  bool get hasSubmitResponse => submitResponse != null;

  Question? get currentQuestion {
    if (testData == null || currentQuestionIndex >= testData!.questions.length) {
      return null;
    }
    return testData!.questions[currentQuestionIndex];
  }

  int get totalQuestions => testData?.questions.length ?? 0;

  String get progressText {
    if (totalQuestions == 0) return '0/0';
    return '${currentQuestionIndex + 1}/$totalQuestions';
  }

  bool get isFirstQuestion => currentQuestionIndex == 0;
  bool get isLastQuestion => currentQuestionIndex == totalQuestions - 1;

  int? getSelectedOptionId(int questionId) => selectedAnswers[questionId];

  bool isOptionSelected(int questionId, int optionId) =>
      selectedAnswers[questionId] == optionId;
}