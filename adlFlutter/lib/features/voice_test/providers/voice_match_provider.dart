import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../models/voice_match_models.dart';
import '../repository/voice_test_repository.dart';

enum VoiceMatchStatus {
  initial,
  loading,
  loaded,
  matching,
  matched,
  empty,
  error,
}

class VoiceMatchState {
  const VoiceMatchState({
    this.status = VoiceMatchStatus.initial,
    this.voiceMatchData,
    this.currentQuestionIndex = 0,
    this.selectedAnswers = const [],
    this.matchedAnswers = 0,
    this.totalQuestions = 0,
    this.profilesProcessed = 0,
    this.errorMessage,
  });

  final VoiceMatchStatus status;
  final VoiceMatchData? voiceMatchData;
  final int currentQuestionIndex;
  final List<int> selectedAnswers;
  final int matchedAnswers;
  final int totalQuestions;
  final int profilesProcessed; 
  final String? errorMessage;

  bool get isLoading => status == VoiceMatchStatus.loading;
  bool get isMatching => status == VoiceMatchStatus.matching;
  bool get isMatched => status == VoiceMatchStatus.matched;
  bool get hasSelfProfile => voiceMatchData?.selfProfile != null;
  bool get isComplete => matchedAnswers == totalQuestions && totalQuestions > 0;

  VoiceMatchQuestion? get currentQuestion {
    if (voiceMatchData?.users.isNotEmpty == true) {
      final user = voiceMatchData!.users.first;
      if (currentQuestionIndex < user.questions.length) {
        return user.questions[currentQuestionIndex];
      }
    }
    return null;
  }

  VoiceMatchState copyWith({
    VoiceMatchStatus? status,
    VoiceMatchData? voiceMatchData,
    int? currentQuestionIndex,
    List<int>? selectedAnswers,
    int? matchedAnswers,
    int? totalQuestions,
    int? profilesProcessed,
    String? errorMessage,
  }) {
    return VoiceMatchState(
      status: status ?? this.status,
      voiceMatchData: voiceMatchData ?? this.voiceMatchData,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      matchedAnswers: matchedAnswers ?? this.matchedAnswers,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      profilesProcessed: profilesProcessed ?? this.profilesProcessed,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class VoiceMatchController extends StateNotifier<VoiceMatchState> {
  VoiceMatchController(this.userId, this.ref) : super(const VoiceMatchState()) {
    _repository = VoiceTestRepository();
  }

  final int userId;
  final Ref ref;
  late final VoiceTestRepository _repository;

  Future<void> loadVoiceMatchData(int userId) async {
    state = state.copyWith(status: VoiceMatchStatus.loading);

    try {
      final response = await _repository.getUserQuestions(userId);

      if (response.isSuccess && response.data != null) {
        final data = response.data!.data;

        // Initialize matching state
        final totalQuestions = data.users.isNotEmpty ? data.users.first.questions.length : 0;

        state = state.copyWith(
          status: VoiceMatchStatus.loaded,
          voiceMatchData: data,
          totalQuestions: totalQuestions,
          selectedAnswers: List.filled(totalQuestions, -1), // -1 means not selected
          matchedAnswers: 0,
          currentQuestionIndex: 0,
        );
      } else {
        state = state.copyWith(
          status: VoiceMatchStatus.error,
          errorMessage: response.error?.message ?? 'Failed to load voice match data',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: VoiceMatchStatus.error,
        errorMessage: 'Failed to load voice match data: ${e.toString()}',
      );
    }
  }

  void selectAnswer(int optionId) {
    if (state.currentQuestion == null) return;

    final updatedAnswers = List<int>.from(state.selectedAnswers);
    updatedAnswers[state.currentQuestionIndex] = optionId;

    // Check if answer matches
    final question = state.currentQuestion!;
    final isMatch = question.questionOptionId == optionId;

    final newMatchedAnswers = isMatch ? state.matchedAnswers + 1 : state.matchedAnswers;

    // Check if all questions are answered
    final allAnswered = !updatedAnswers.contains(-1);

    VoiceMatchStatus newStatus;
    if (allAnswered) {
      final isPerfectMatch = newMatchedAnswers == state.totalQuestions;
      if (isPerfectMatch) {
        newStatus = VoiceMatchStatus.matched;
        // Increment profiles processed for matched profiles
        state = state.copyWith(
          selectedAnswers: updatedAnswers,
          matchedAnswers: newMatchedAnswers,
          status: newStatus,
          profilesProcessed: state.profilesProcessed + 1,
        );

        // Acknowledge match to server asynchronously
        _acknowledgeMatchToServer(state.voiceMatchData!.users.first.id);

        return;
      } else {
        // Not a perfect match - automatically proceed to next user
        _moveToNextUser();
        return;
      }
    } else {
      newStatus = VoiceMatchStatus.matching;
    }

    state = state.copyWith(
      selectedAnswers: updatedAnswers,
      matchedAnswers: newMatchedAnswers,
      status: newStatus,
    );
  }

  void nextQuestion() {
    if (state.currentQuestionIndex < state.totalQuestions - 1) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
        status: VoiceMatchStatus.matching,
      );
    } else {
      // All questions answered for current user, move to next user
      _moveToNextUser();
    }
  }

  void skipQuestion() {
    // Skip advances to next question, and if last question, moves to next user
    nextQuestion();
  }

  void _moveToNextUser() {
    if (state.voiceMatchData == null || state.voiceMatchData!.users.isEmpty) {
      return;
    }

    final users = state.voiceMatchData!.users;
    if (users.length <= 1) {
      // No more users available
      state = state.copyWith(
        status: VoiceMatchStatus.empty,
        profilesProcessed: state.profilesProcessed + 1,
      );
      return;
    }

    // Remove the current user and move to next
    final remainingUsers = users.sublist(1);
    final nextUser = remainingUsers.first;

    // Reset state for new user
    final totalQuestions = nextUser.questions.length;

    state = state.copyWith(
      voiceMatchData: VoiceMatchData(
        selfProfile: state.voiceMatchData!.selfProfile,
        users: remainingUsers,
      ),
      currentQuestionIndex: 0,
      selectedAnswers: List.filled(totalQuestions, -1),
      matchedAnswers: 0,
      totalQuestions: totalQuestions,
      profilesProcessed: state.profilesProcessed + 1,
      status: VoiceMatchStatus.matching,
    );
  }

  void continueMatching() {
    // When user chooses to continue matching after a match, move to next user
    _moveToNextUser();
  }

  Future<void> _acknowledgeMatchToServer(int matchedUserId) async {
    try {
      final response = await _repository.acknowledgeMatch(userId, matchedUserId);
      if (response.isSuccess) {
        // Match acknowledged successfully
        print('Match acknowledged to server: $userId <-> $matchedUserId');
      } else {
        // Handle error - could log or show user feedback
        print('Failed to acknowledge match: ${response.error?.message}');
      }
    } catch (e) {
      print('Error acknowledging match: $e');
    }
  }

  void reset() {
    state = const VoiceMatchState();
  }
}

final voiceMatchControllerProvider =
    StateNotifierProvider.family<VoiceMatchController, VoiceMatchState, int>(
  (ref, userId) => VoiceMatchController(userId, ref),
);
