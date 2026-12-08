import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/chat/utils/conversation_utils.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/models/voice_test_question.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/voice_test/models/voice_match_models.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../voice_call/widgets/bg_galaxy_look.dart';
import '../providers/voice_match_provider.dart';
import '../widgets/answer_option_btn.dart';
import '../widgets/voice_play_icon.dart';

class FindVoiceTestMatch extends ConsumerStatefulWidget {
  const FindVoiceTestMatch({super.key});

  @override
  ConsumerState<FindVoiceTestMatch> createState() => _FindVoiceTestMatchState();
}

class _FindVoiceTestMatchState extends ConsumerState<FindVoiceTestMatch> {
  @override
  void initState() {
    super.initState();
    _resetAndLoadData();
  }

  void _resetAndLoadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userAsync = ref.read(localUserProvider);
      if (userAsync.value != null) {
        final userId = userAsync.value!.id;
        final controller = ref.read(
          voiceMatchControllerProvider(userId).notifier,
        );

        // Reset state for fresh start when navigating back to screen
        controller.reset();

        // Then load fresh data
        controller.loadVoiceMatchData(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(localUserProvider);
    if (userAsync.value == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final userId = userAsync.value!.id;
    final voiceMatchState = ref.watch(voiceMatchControllerProvider(userId));
    final voiceMatchController = ref.read(
      voiceMatchControllerProvider(userId).notifier,
    );

    return Scaffold(
      backgroundColor: AppColor.bottomNavDarkBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: AppBarBackButton(
          btnBgColor: Colors.white.withValues(alpha: .08),
          btnColor: AppColor.white,
        ),
        actions: [
          // Profile count indicator
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: AppText(
              '${voiceMatchState.profilesProcessed}/10',
              style: TextStyles.caption(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          AppSpacing.sizedBoxMd,
          GestureDetector(
            onTap: () {
              context.push(RoutePath.recordQuestionInfo);
            },
            child: Container(
              width: ScreenSize.width / 11,
              height: ScreenSize.width / 11,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Icon(
                CupertinoIcons.mic,
                color: Colors.white,
                size: AspectSize.scale(context, 20),
              ),
            ),
          ),
          AppSpacing.sizedBoxMd,
        ],
      ),
      body: BgGalaxyLook(
        child: _buildBody(voiceMatchState, voiceMatchController, userId),
      ),
    );
  }

  Widget _buildBody(
    VoiceMatchState state,
    VoiceMatchController controller,
    int userId,
  ) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.white, strokeWidth: 2),
      );
    }

    if (state.status == VoiceMatchStatus.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppText(
              'Error: ${state.errorMessage ?? 'Unknown error'}',
              style: TextStyles.body(context).copyWith(color: Colors.white),
            ),
            AppSpacing.sizedBoxLg,
            AppButton(
              text: 'Retry',
              onPressed: _resetAndLoadData,
              isEnabled: true,
            ),
          ],
        ),
      );
    }

    if (state.isMatched) {
      return _buildMatchedScreen(state, controller, userId);
    }

    if (state.voiceMatchData == null || state.voiceMatchData!.users.isEmpty) {
      return _buildNoUsersScreen();
    }

    return _buildMatchingScreen(state, controller);
  }

  Widget _buildMatchedScreen(
    VoiceMatchState state,
    VoiceMatchController controller,
    int userId,
  ) {
    final matchedUser = state.voiceMatchData!.users.first;

    return Container(
      alignment: Alignment.center,
      child: Container(
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        // height: ScreenSize.height / 2,
        margin: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(35),
            bottomLeft: Radius.circular(35),
          ),
          gradient: LinearGradient(
            colors: [Colors.purple.shade900, Colors.blue.shade900],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: ScreenSize.width / 4,
              height: ScreenSize.width / 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: CachedCircleAvatar(
                imageUrl: matchedUser.avatar,
                radius: AspectSize.scale(context, 50),
              ),
            ),
            AppSpacing.sizedBoxLg,
            AppText(
              '🎉 Profile Matched! 🎉',
              style: TextStyles.heading2(context).copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'You matched with ${matchedUser.name}!',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: Colors.white.withValues(alpha: 0.9)),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxXl,
            // Action buttons row
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Back  ',
                    onPressed: () {
                      controller.continueMatching();
                    },
                    icon: Icons.arrow_back_sharp,
                    isEnabled: true,
                    color: Colors.grey.withValues(alpha: 0.3),
                    height: 45,
                    mainAxisAlignment: MainAxisAlignment.center,
                  ),
                ),
                AppSpacing.sizedBoxMd,
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: 'Start Chatting',
                    onPressed: () {
                      final conversationId =
                          ConversationUtils.generateConversationId(
                            userId,
                            matchedUser.id,
                          );
                      context.push(
                        RoutePath.chatDetail,
                        extra: {
                          'conversationId': conversationId,
                          'otherUserId': matchedUser.id,
                          'contactName': matchedUser.name,
                          'contactAvatarUrl': matchedUser.avatar,
                        },
                      );
                    },
                    isEnabled: true,
                    color: AppColor.primary,
                    height: 45,
                    icon: CupertinoIcons.chat_bubble_text,
                    mainAxisAlignment: MainAxisAlignment.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoUsersScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.refresh,
              size: 80,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            AppSpacing.sizedBoxLg,
            AppText(
              'No more users yet',
              style: TextStyles.heading3(context).copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'Please try again later...',
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.white.withValues(alpha: 0.7)),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxXl,
            AppButton(
              width: ScreenSize.width / 2,
              text: 'Back to home',
              onPressed: _resetAndLoadData,
              isEnabled: true,
              color: AppColor.primary,
              height: 45,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchingScreen(
    VoiceMatchState state,
    VoiceMatchController controller,
  ) {
    final currentQuestion = state.currentQuestion;
    final matchedUser = state.voiceMatchData!.users.first;

    if (currentQuestion == null) {
      return const Center(child: AppText('No questions available'));
    }

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.topPad(context) + kToolbarHeight,
        bottom: AppSpacing.bottomPad(context),
      ),
      child: Column(
        children: [
          // User info
          _buildUserInfo(matchedUser),

          AppSpacing.sizedBoxXl,

          // Question card
          _buildQuestionCard(currentQuestion, matchedUser),

          AppSpacing.sizedBoxXl,

          // Answer options
          _buildAnswerOptions(state, controller),
        ],
      ),
    );
  }

  void _onAnswerSelected(int optionId, VoiceMatchController controller) {
    // Select the answer
    controller.selectAnswer(optionId);
  }

  Widget _buildUserInfo(VoiceMatchUser user) {
    final imageSize = ScreenSize.width / 6;
    return Column(
      children: [
        Container(
          width: imageSize,
          height: imageSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            image: DecorationImage(
              image: NetworkImage(user.avatar),
              fit: BoxFit.cover,
            ),
          ),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          user.name,
          style: TextStyles.heading3(context).copyWith(color: Colors.white),
        ),
        // AppSpacing.sizedBoxMd,
        Column(
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              user.gender,
              style: TextStyles.viewAllBtn(
                context,
              ).copyWith(color: Colors.white.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestionCard(VoiceMatchQuestion question, VoiceMatchUser user) {
    return Container(
      // padding: EdgeInsets.all(AppSpacing.lg),
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.speaker,
                  color: AppColor.white,
                  size: AspectSize.scale(context, 15),
                ),
              ),
              AppSpacing.sizedBoxSm,
              Expanded(
                child: AppText(
                  question.question,
                  style: TextStyles.body(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(width: ScreenSize.width / 10),
            ],
          ),
          if (question.voiceUrl != null) ...[
            AppSpacing.sizedBoxMd,
            Align(
              alignment: AlignmentGeometry.centerRight,
              child: VoicePlayButton(
                voiceUrl: question.voiceUrl!,
                questionId: question.questionId,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerOptions(
    VoiceMatchState state,
    VoiceMatchController controller,
  ) {
    final currentQuestion = state.currentQuestion;
    if (currentQuestion == null) return const SizedBox();

    // Get options from local config
    final questions = ref.watch(voiceTestQuestionsProvider);
    final questionData = questions.firstWhere(
      (q) => q.id == currentQuestion.questionId,
      orElse: () => VoiceTestQuestion(
        id: currentQuestion.questionId,
        question: currentQuestion.question,
        status: 1,
        createdAt: '',
        options: [],
      ),
    );

    // Check if user has selected an answer for current question
    final hasSelectedAnswer =
        state.selectedAnswers[state.currentQuestionIndex] != -1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Choose your preferred answer:',
          style: TextStyles.body(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        AppSpacing.sizedBoxMd,
        ...questionData.options.map((option) {
          final isSelected =
              state.selectedAnswers[state.currentQuestionIndex] == option.id;
          final isCorrectMatch = currentQuestion.questionOptionId == option.id;

          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: AnswerOptionButton(
              option: option.option,
              isSelected: isSelected,
              isCorrectMatch: isCorrectMatch && isSelected,
              onTap: () => _onAnswerSelected(option.id, controller),
            ),
          );
        }),
        // Next/Skip button
        SizedBox(height: ScreenSize.height / 5),
        Align(
          alignment: AlignmentGeometry.centerRight,
          child: Padding(
            padding: EdgeInsets.only(top: AppSpacing.lg),
            child: AppButton(
              width: ScreenSize.width / 4,
              text: hasSelectedAnswer ? 'Next' : 'Skip',
              onPressed: hasSelectedAnswer
                  ? () => controller.nextQuestion()
                  : () => controller.skipQuestion(),
              isEnabled: true,
              color: hasSelectedAnswer
                  ? AppColor.primary
                  : Colors.grey.withValues(alpha: .3),
              height: 45,
              icon: CupertinoIcons.arrow_right,
              iconAlign: 'right',
            ),
          ),
        ),
      ],
    );
  }
}
