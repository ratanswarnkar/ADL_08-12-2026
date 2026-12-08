import 'dart:math';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/models/voice_test_question.dart';
import 'package:grandMastii/features/settings/models/voice_test_question_option.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/voice_test/models/voice_match_models.dart';
import 'package:grandMastii/features/voice_test/providers/voice_match_provider.dart';
import 'package:grandMastii/features/voice_test/providers/voice_test_provider.dart';
import 'package:grandMastii/features/voice_test/view/add_voice_test_screen.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'dart:async';

import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

class QuesScreen extends ConsumerStatefulWidget {
  const QuesScreen({super.key});

  @override
  ConsumerState<QuesScreen> createState() => _QuesScreenState();
}

class _QuesScreenState extends ConsumerState<QuesScreen> {
  String? bgImage;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bgImage = ref.read(getRandomBgProvider)();

      // Load voice match data to check for self profile
      final userAsync = ref.read(localUserProvider);
      if (userAsync.value != null) {
        final userId = userAsync.value!.id;
        ref
            .read(voiceMatchControllerProvider(userId).notifier)
            .loadVoiceMatchData(userId);
      }

      // Initialize voice test only if no self profile exists
      final voiceTestState = ref.read(voiceTestControllerProvider);
      final voiceTestController = ref.read(
        voiceTestControllerProvider.notifier,
      );
      if (voiceTestState.status == VoiceTestStatus.notStarted) {
        voiceTestController.initializeTest();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final voiceTestState = ref.watch(voiceTestControllerProvider);
    final voiceTestController = ref.read(voiceTestControllerProvider.notifier);

    // Check for self profile questions from voice match API
    final userAsync = ref.watch(localUserProvider);
    final hasUser = userAsync.value != null;

    VoiceMatchData? voiceMatchData;
    List<dynamic> selfProfileQuestions = [];

    if (hasUser) {
      final userId = userAsync.value!.id;
      final voiceMatchState = ref.watch(voiceMatchControllerProvider(userId));
      voiceMatchData = voiceMatchState.voiceMatchData;
      selfProfileQuestions = voiceMatchData?.selfProfile?.questions ?? [];
    }

    // Determine if we should show self profile questions or random questions
    final shouldShowSelfProfile = selfProfileQuestions.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          AbsorbPointer(
            absorbing: voiceTestState.isSubmitting,
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(bgImage ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  top: AppSpacing.topPad(context),
                  bottom: AppSpacing.bottomPad(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _TopBar(
                      progressValue: shouldShowSelfProfile
                          ? (selfProfileQuestions.isNotEmpty ? 1.0 : 0.0)
                          : voiceTestState.progress,
                      questionCount: shouldShowSelfProfile
                          ? selfProfileQuestions.length
                          : voiceTestState.answers.length,
                      totalQuestions: shouldShowSelfProfile
                          ? selfProfileQuestions.length
                          : voiceTestState.selectedQuestions.length,
                      onMicTap: () {},
                    ),
                    AppSpacing.sizedBoxLg,
                    // AppSpacing.sizedBoxMd,
                    _ProfileCard(theme: theme),
                    AppSpacing.sizedBoxLg,
                    if (shouldShowSelfProfile &&
                        selfProfileQuestions.isNotEmpty)
                      ...selfProfileQuestions.asMap().entries.map((entry) {
                        final index = entry.key;
                        final question = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.lg),
                          child: _QuestionCardViewOnly(
                            question: question,
                            index: index,
                          ),
                        );
                      })
                    else if (voiceTestState.selectedQuestions.isNotEmpty)
                      ...voiceTestState.selectedQuestions.asMap().entries.map((
                        entry,
                      ) {
                        final index = entry.key;
                        final question = entry.value;
                        final isAnswered =
                            index < voiceTestState.answers.length;
                        final answer = isAnswered
                            ? voiceTestState.answers[index]
                            : null;

                        return Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.lg),
                          child: _QuestionCardWithEdit(
                            question: question,
                            isAnswered: isAnswered,
                            selectedOption: answer?.selectedOption,
                            onEdit: () => _navigateToAddVoiceTest(
                              context,
                              question,
                              (selectedOption, audioUrl) {
                                voiceTestController.answerCurrentQuestion(
                                  selectedOption,
                                  audioUrl,
                                );
                              },
                            ),
                          ),
                        );
                      }),
                    if (!shouldShowSelfProfile &&
                        voiceTestState.answers.length ==
                            voiceTestState.selectedQuestions.length) ...[
                      Spacer(),
                      Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xl),
                        child: AppButton(
                          text: voiceTestState.isSubmitting
                              ? 'Submitting...'
                              : 'Submit Voice Test',
                          onPressed: voiceTestState.isSubmitting
                              ? null
                              : () => _submitTest(context, voiceTestController),
                          isEnabled: !voiceTestState.isSubmitting,
                          height: 45,
                          color: AppColor.primary,
                          isLoading: voiceTestState.isSubmitting,
                        ),
                      ),
                    ] else if (shouldShowSelfProfile) ...[
                      Spacer(),
                      Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xl),
                        child: AppButton(
                          text: 'Continue to Matching',
                          onPressed: () {
                            context.pop();
                          },
                          isEnabled: true,
                          height: 45,
                          color: AppColor.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Loading overlay when submitting
          ...[
            if (voiceTestState.isSubmitting)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.7),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                        SizedBox(height: AppSpacing.lg),
                        AppText(
                          'Submitting your voice test...',
                          style: TextStyles.body(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  void _navigateToAddVoiceTest(
    BuildContext context,
    VoiceTestQuestion question,
    Function(String selectedOption, String? audioUrl) onComplete,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            AddVoiceTestScreen(question: question, onComplete: onComplete),
      ),
    );
  }

  void _submitTest(BuildContext context, VoiceTestController controller) async {
    try {
      await controller.submitTest();

      // Refresh the voice match data to include the newly submitted user
      final userAsync = ref.read(localUserProvider);
      if (userAsync.value != null) {
        final userId = userAsync.value!.id;
        // Pre-load the voice match data so it's ready when we navigate
        ref
            .read(voiceMatchControllerProvider(userId).notifier)
            .loadVoiceMatchData(userId);
      }

      context.showIOSInfoDialog(
        title: 'Voice Test Completed!',
        message:
            'Thank you for completing the voice test. Your responses have been submitted successfully.',
        onConfirm: () {
          context.pop();
          context.pop();
          context.pop();
        },
      );
    } catch (e) {
      showErrorMessage(context, 'Failed to submit test. Please try again.');
    }
  }
}

class _QuestionCardViewOnly extends ConsumerStatefulWidget {
  const _QuestionCardViewOnly({required this.question, required this.index});

  final dynamic question; // VoiceMatchQuestion
  final int index;

  @override
  ConsumerState<_QuestionCardViewOnly> createState() =>
      _QuestionCardViewOnlyState();
}

class _QuestionCardViewOnlyState extends ConsumerState<_QuestionCardViewOnly>
    with TickerProviderStateMixin {
  late final AudioPlayer _player;
  late final AudioPlaybackCoordinator _playbackCoordinator;
  bool _isPlaying = false;
  // bool _isLoading = false;
  bool _hasCompleted = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _playbackCoordinator = AudioPlaybackCoordinator.instance;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _setupAudioPlayer();
  }

  Future<void> _setupAudioPlayer() async {
    if (widget.question.voiceUrl != null) {
      try {
        await _player.setUrl(widget.question.voiceUrl!);

        _playerStateSub = _player.playerStateStream.listen((state) {
          if (mounted) {
            setState(() {
              _isPlaying = state.playing;
              _hasCompleted =
                  state.processingState == ProcessingState.completed;
              if (_hasCompleted) {
                _animationController.stop();
                _animationController.reset();
              }
              // Stop animation if paused (either by user or by coordinator)
              if (!state.playing &&
                  state.processingState != ProcessingState.completed) {
                _animationController.stop();
                _animationController.reset();
              }
            });
          }
        });

        _positionSub = _player.positionStream.listen((position) {
          if (mounted) {
            setState(() => _position = position);
          }
        });

        _durationSub = _player.durationStream.listen((duration) {
          if (mounted && duration != null) {
            setState(() => _duration = duration);
          }
        });
      } catch (e) {
        debugPrint('Error setting up audio player: $e');
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player.dispose();
    _playbackCoordinator.release(_player);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get the selected answer text
    final questions = ref.watch(voiceTestQuestionsProvider);
    final questionData = questions.firstWhere(
      (q) => q.id == widget.question.questionId,
      orElse: () => VoiceTestQuestion(
        id: widget.question.questionId,
        question: widget.question.question,
        status: 1,
        createdAt: '',
        options: [],
      ),
    );

    final selectedOption = questionData.options.firstWhere(
      (opt) => opt.id == widget.question.questionOptionId,
      orElse: () => VoiceTestQuestionOption(
        id: widget.question.questionOptionId,
        questionId: widget.question.questionId,
        option: 'Unknown option',
        status: 1,
        createdAt: '',
      ),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            offset: const Offset(0, 24),
            blurRadius: 48,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  widget.question.question,
                  style: TextStyles.body(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
              // Voice play button for user's recorded answer
              if (widget.question.voiceUrl != null)
                Padding(
                  padding: EdgeInsets.only(left: AppSpacing.md,),
                  child: _VoicePlayButton(
                    voiceUrl: widget.question.voiceUrl!,
                    questionId: widget.question.questionId,
                  ),
                ),
            ],
          ),

          AppSpacing.sizedBoxSm,

          // Selected Answer & Voice Status Display
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Answer Header
                Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColor.primary, size: 18),
                    AppSpacing.sizedBoxSm,
                    AppText(
                      'Your Selected Answer:',
                      style: TextStyles.caption(context).copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                AppSpacing.sizedBoxSm,

                // Answer Text
                Container(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText(
                          selectedOption.option,
                          style: TextStyles.body(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Voice Recording Status
                if (widget.question.voiceUrl != null) ...[
                  AppSpacing.sizedBoxSm,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.green.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mic, color: Colors.green, size: 14),
                        AppSpacing.sizedBoxXs,
                        AppText(
                          'Voice recorded',
                          style: TextStyles.caption(context).copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VoicePlayButton extends StatefulWidget {
  const _VoicePlayButton({required this.voiceUrl, required this.questionId});

  final String voiceUrl;
  final int questionId;

  @override
  State<_VoicePlayButton> createState() => _VoicePlayButtonState();
}

class _VoicePlayButtonState extends State<_VoicePlayButton>
    with TickerProviderStateMixin {
  late final AudioPlayer _player;
  late final AudioPlaybackCoordinator _playbackCoordinator;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasCompleted = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _playbackCoordinator = AudioPlaybackCoordinator.instance;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _setupAudioPlayer();
  }

  Future<void> _setupAudioPlayer() async {
    try {
      await _player.setUrl(widget.voiceUrl);

      _playerStateSub = _player.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
            _hasCompleted = state.processingState == ProcessingState.completed;
            if (_hasCompleted) {
              _animationController.stop();
              _animationController.reset();
            }
          });
        }
      });

      _positionSub = _player.positionStream.listen((position) {
        if (mounted) {
          setState(() => _position = position);
        }
      });

      _durationSub = _player.durationStream.listen((duration) {
        if (mounted && duration != null) {
          setState(() => _duration = duration);
        }
      });
    } catch (e) {
      debugPrint('Error setting up audio player: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player.dispose();
    _playbackCoordinator.release(_player);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlayback,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _isPlaying ? _scaleAnimation.value : 1.0,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isPlaying
                    ? Colors.red.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.2),
                border: Border.all(
                  color: _isPlaying
                      ? Colors.red.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.3),
                  width: _isPlaying ? 2 : 1,
                ),
                boxShadow: _isPlaying
                    ? [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.4),
                          blurRadius: 15,
                          spreadRadius: 3,
                        ),
                      ]
                    : null,
              ),
              child: _buildIcon(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIcon() {
    if (_isLoading) {
      return const CircularProgressIndicator(
        color: Colors.white,
        strokeWidth: 2,
      );
    }

    if (_hasCompleted) {
      return const Icon(Icons.replay, color: Colors.white, size: 20);
    }

    return Icon(
      _isPlaying ? Icons.pause : Icons.play_arrow,
      color: Colors.white,
      size: 20,
    );
  }

  Future<void> _togglePlayback() async {
    try {
      if (_hasCompleted) {
        // Replay from beginning - activate coordinator first
        await _playbackCoordinator.activate(_player);
        await _player.seek(Duration.zero);
        await _player.play();
        setState(() {
          _hasCompleted = false;
          _animationController.repeat(reverse: true);
        });
      } else if (_isPlaying) {
        await _player.pause();
        _animationController.stop();
        _animationController.reset();
      } else {
        // Starting playback - activate coordinator first to pause any other players
        await _playbackCoordinator.activate(_player);
        setState(() => _isLoading = true);
        await _player.play();
        setState(() => _isLoading = false);
        _animationController.repeat(reverse: true);
      }
    } catch (e) {
      debugPrint('Error toggling playback: $e');
      setState(() => _isLoading = false);
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.progressValue,
    required this.questionCount,
    required this.totalQuestions,
    required this.onMicTap,
  });

  final double progressValue;
  final int questionCount;
  final int totalQuestions;
  final VoidCallback onMicTap;

  @override
  Widget build(BuildContext context) {
    // final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppBarBackButton(
              btnBgColor: Colors.white.withValues(alpha: 0.12),
              btnColor: AppColor.white,
              marginAllowed: false,
            ),
            AppText(
              '$questionCount / $totalQuestions',
              style: TextStyles.body1(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: 40),
          ],
        ),
        AppSpacing.sizedBoxSm,
        SizedBox(
          width: ScreenSize.width / 2,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 12,
              valueColor: const AlwaysStoppedAnimation(AppColor.primary),
              backgroundColor: Colors.white.withValues(alpha: 0.2),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends ConsumerWidget {
  const _ProfileCard({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileRef = ref.watch(localUserProvider).value;
    return Column(
      children: [
        CachedCircleAvatar(
          imageUrl: profileRef!.avatarUrl ?? '',
          radius: AspectSize.scale(context, 50),
        ),

        AppSpacing.sizedBoxSm,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: profileRef.gender == 'male'
                        ? AppColor.activeBlue
                        : Colors.pinkAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (profileRef.gender == 'male')
                        const Icon(Icons.male, size: 16, color: Colors.white)
                      else
                        const Icon(Icons.female, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      AppText(
                        '${profileRef.age}',
                        style: TextStyles.caption(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.sizedBoxXs,
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppText(
                    '${profileRef.name}',
                    style: TextStyles.body(context).copyWith(
                      height: 1,
                      color: AppColor.primary,
                      // fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ],
    );
  }
}

class _QuestionCardWithEdit extends StatelessWidget {
  const _QuestionCardWithEdit({
    required this.question,
    required this.isAnswered,
    this.selectedOption,
    required this.onEdit,
  });

  final VoiceTestQuestion question;
  final bool isAnswered;
  final String? selectedOption;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.xs,
        top: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAnswered
              ? Colors.green.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            offset: const Offset(0, 24),
            blurRadius: 48,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.graphic_eq_rounded,
                  color: Colors.white,
                  size: AspectSize.scale(context, 16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question.question,
                  style: TextStyles.body(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: Icon(
                  isAnswered ? Icons.edit : Icons.mic,
                  color: isAnswered ? Colors.green : Colors.white,
                  size: 24,
                ),
                tooltip: isAnswered ? 'Edit answer' : 'Record answer',
              ),
            ],
          ),
          AppSpacing.sizedBoxMd,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isAnswered && selectedOption != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.green.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 16,
                            ),
                            SizedBox(width: AppSpacing.xs),
                            AppText(
                              'Answered: $selectedOption',
                              style: TextStyles.caption(context).copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      AppText(
                        'Not answered yet',
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: Colors.white.withValues(alpha: 0.6)),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.bar_chart_rounded,
                color: isAnswered
                    ? Colors.green.withValues(alpha: 0.7)
                    : Colors.white54,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
