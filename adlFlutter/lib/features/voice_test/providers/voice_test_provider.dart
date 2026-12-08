import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../../auth/models/user_data.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../settings/models/voice_test_question.dart';
import '../repository/voice_test_repository.dart';
import '../../settings/providers/config_provider.dart';

class VoiceTestAnswer {
  final VoiceTestQuestion question;
  final String selectedOption;
  final String? audioUrl;
  final Duration? recordingDuration;

  const VoiceTestAnswer({
    required this.question,
    required this.selectedOption,
    this.audioUrl,
    this.recordingDuration,
  });

  Map<String, dynamic> toJson() {
    return {
      'question_id': question.id,
      'selected_option': selectedOption,
      'audio_url': audioUrl,
      'recording_duration_seconds': recordingDuration?.inSeconds,
    };
  }
}

enum VoiceTestStatus {
  notStarted,
  inProgress,
  submitting,
  completed,
  error,
}

class VoiceTestState {
  const VoiceTestState({
    this.status = VoiceTestStatus.notStarted,
    this.selectedQuestions = const [],
    this.currentQuestionIndex = 0,
    this.answers = const [],
    this.errorMessage,
  });

  final VoiceTestStatus status;
  final List<VoiceTestQuestion> selectedQuestions;
  final int currentQuestionIndex;
  final List<VoiceTestAnswer> answers;
  final String? errorMessage;

  bool get isCompleted => status == VoiceTestStatus.completed;
  bool get isSubmitting => status == VoiceTestStatus.submitting;
  bool get hasCurrentQuestion => currentQuestionIndex < selectedQuestions.length;
  VoiceTestQuestion? get currentQuestion =>
      hasCurrentQuestion ? selectedQuestions[currentQuestionIndex] : null;
  double get progress => selectedQuestions.isEmpty ? 0.0 :
      (currentQuestionIndex + (answers.length > currentQuestionIndex ? 1 : 0)) /
      selectedQuestions.length;

  VoiceTestState copyWith({
    VoiceTestStatus? status,
    List<VoiceTestQuestion>? selectedQuestions,
    int? currentQuestionIndex,
    List<VoiceTestAnswer>? answers,
    String? errorMessage,
  }) {
    return VoiceTestState(
      status: status ?? this.status,
      selectedQuestions: selectedQuestions ?? this.selectedQuestions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class VoiceTestController extends StateNotifier<VoiceTestState> {
  VoiceTestController(this.questions, this.user, this.ref) : super(const VoiceTestState());

  final List<VoiceTestQuestion> questions;
  final UserData? user;
  final Ref ref;
  static const int _questionsCount = 2;

  final VoiceTestRepository _repository = VoiceTestRepository();

  Future<void> initializeTest() async {
    try {
      state = state.copyWith(status: VoiceTestStatus.inProgress);

      // Get random questions from config
      final selectedQuestions = _selectRandomQuestions(_questionsCount);

      if (selectedQuestions.isEmpty) {
        state = state.copyWith(
          status: VoiceTestStatus.error,
          errorMessage: 'No questions available. Please check your connection and try again.',
        );
        return;
      }

      state = state.copyWith(
        selectedQuestions: selectedQuestions,
        currentQuestionIndex: 0,
        answers: [],
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: VoiceTestStatus.error,
        errorMessage: 'Failed to initialize voice test: ${e.toString()}',
      );
    }
  }

  List<VoiceTestQuestion> _selectRandomQuestions(int count) {
    if (questions.isEmpty) return [];

    final random = Random();
    final selectedIndices = <int>{};
    final selectedQuestions = <VoiceTestQuestion>[];

    while (selectedQuestions.length < count && selectedIndices.length < questions.length) {
      final index = random.nextInt(questions.length);
      if (!selectedIndices.contains(index)) {
        selectedIndices.add(index);
        selectedQuestions.add(questions[index]);
      }
    }

    return selectedQuestions;
  }

  void answerCurrentQuestion(String selectedOption, String? audioUrl) {
    if (!state.hasCurrentQuestion) return;

    final currentQuestion = state.currentQuestion!;
    final answer = VoiceTestAnswer(
      question: currentQuestion,
      selectedOption: selectedOption,
      audioUrl: audioUrl,
    );

    final updatedAnswers = [...state.answers];
    if (state.currentQuestionIndex < updatedAnswers.length) {
      updatedAnswers[state.currentQuestionIndex] = answer;
    } else {
      updatedAnswers.add(answer);
    }

    final nextIndex = state.currentQuestionIndex + 1;
    final newStatus = nextIndex >= state.selectedQuestions.length
        ? VoiceTestStatus.completed
        : VoiceTestStatus.inProgress;

    state = state.copyWith(
      answers: updatedAnswers,
      currentQuestionIndex: nextIndex,
      status: newStatus,
    );
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < state.selectedQuestions.length) {
      state = state.copyWith(currentQuestionIndex: index);
    }
  }

  void reset() {
    state = const VoiceTestState();
  }

  Future<void> submitTest() async {
    if (state.answers.length != state.selectedQuestions.length) {
      state = state.copyWith(
        status: VoiceTestStatus.error,
        errorMessage: 'Please complete all questions before submitting.',
      );
      return;
    }

    if (user == null) {
      state = state.copyWith(
        status: VoiceTestStatus.error,
        errorMessage: 'User not authenticated. Please log in again.',
      );
      return;
    }

    // Set submitting status to show loading
    state = state.copyWith(status: VoiceTestStatus.submitting);

    try {
      // Submit each answer to the API
      for (final answer in state.answers) {
        // Find the selected option to get the answerId
        final selectedOption = answer.question.options.firstWhere(
          (option) => option.option == answer.selectedOption,
          orElse: () => throw Exception('Selected option not found'),
        );

        final response = await _repository.submitVoiceTestResponse(
          userId: user!.id,
          questionId: answer.question.id,
          answerId: selectedOption.id,
          voiceUrl: answer.audioUrl ?? '',
        );

        if (!response.isSuccess) {
          throw Exception(response.error?.message ?? 'Failed to submit response');
        }
      }

      // All responses submitted successfully
      state = state.copyWith(status: VoiceTestStatus.completed);
    } catch (e) {
      state = state.copyWith(
        status: VoiceTestStatus.error,
        errorMessage: 'Failed to submit test: ${e.toString()}',
      );
    }
  }
}

final voiceTestControllerProvider =
    StateNotifierProvider<VoiceTestController, VoiceTestState>(
  (ref) {
    final questions = ref.watch(voiceTestQuestionsFromConfigProvider);
    final user = ref.watch(localUserProvider).value;
    return VoiceTestController(questions, user, ref);
  },
);

final voiceTestQuestionsFromConfigProvider = Provider<List<VoiceTestQuestion>>((ref) {
  return ref.watch(voiceTestQuestionsProvider);
});
