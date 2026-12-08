import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/profile_edit_provider.dart';

class EditQuestionAnswerScreen extends ConsumerStatefulWidget {
  final int? initialQuestionId;

  const EditQuestionAnswerScreen({super.key, this.initialQuestionId});

  @override
  ConsumerState<EditQuestionAnswerScreen> createState() =>
      _EditQuestionAnswerScreenState();
}

class _EditQuestionAnswerScreenState
    extends ConsumerState<EditQuestionAnswerScreen> {
  static const int maxOptions = 10;
  int? _currentQuestionId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileQuestions = ref.read(profileQuestionsProvider);
      if (profileQuestions.isNotEmpty) {
        final initialId =
            widget.initialQuestionId ?? profileQuestions.first.questionId;
        _currentQuestionId = initialId;
        ref
            .read(editQuestionAnswerControllerProvider(initialId).notifier)
            .selectQuestion(initialId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileQuestions = ref.watch(profileQuestionsProvider);

    if (profileQuestions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColor.white,
        appBar: AppAppBar(backgroundColor: AppColor.white, title: ''),
        body: Center(
          child: AppText(
            'No questions available.',
            style: TextStyles.body(context),
          ),
        ),
      );
    }

    // Use current question ID or default to first question
    final questionId = _currentQuestionId ?? profileQuestions.first.questionId;

    final state = ref.watch(editQuestionAnswerControllerProvider(questionId));
    final controller = ref.read(
      editQuestionAnswerControllerProvider(questionId).notifier,
    );

    // Find the selected question
    final selectedQuestion = profileQuestions.firstWhere(
      (q) => q.questionId == (state.selectedQuestionId ?? questionId),
      orElse: () => profileQuestions.first,
    );

    final selectedCount = state.getSelectedCountForQuestion(
      selectedQuestion.questionId,
    );
    final isMaxReached = selectedCount >= maxOptions;

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        backgroundColor: AppColor.white,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: AppText(
              'Skip',
              style: TextStyles.body1(
                context,
              ).copyWith(color: theme.colorScheme.primary),
            ),
          ),
        ],
        title: '',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSpacing.sizedBoxLg,
          // Selected question display
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppText(
              selectedQuestion.question,
              style: TextStyles.heading3(
                context,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: AppSpacing.md),
          // Options list
          Expanded(
            child: selectedQuestion.options.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: AppText(
                        'No options available for this question.',
                        style: TextStyles.body(context).copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: selectedQuestion.options.map((option) {
                            final isSelected = state
                                .getSelectedOptionsForQuestion(
                                  selectedQuestion.questionId,
                                )
                                .contains(option.optionId);
                            final isDisabled = !isSelected && isMaxReached;
                            return _OptionChip(
                              option: option.optionText,
                              isSelected: isSelected,
                              isDisabled: isDisabled,
                              onTap: () => controller.toggleOption(
                                selectedQuestion.questionId,
                                option.optionId,
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
          ),
          // Bottom button
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColor.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              bottom: true,
              child: AppButton(
                text: 'Save $selectedCount/$maxOptions',
                onPressed: selectedCount > 0 && !state.isSaving
                    ? () async {
                        final success = await controller.save();
                        if (success && context.mounted) {
                          context.pop();
                        }
                      }
                    : null,
                isEnabled: selectedCount > 0 && !state.isSaving,
                isLoading: state.isSaving,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.option,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  final String option;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: isSelected
              ? LinearGradient(
                  colors: [Colors.teal.shade400, Colors.purple.shade400],
                )
              : null,
          color: isSelected
              ? null
              : (isDisabled
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.04)
                    : Colors.transparent),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : theme.colorScheme.onSurface.withValues(alpha: 0.2),
              width: 1.5,
            ),
            color: AppColor.white,
          ),
          child: AppText(
            option,
            style: TextStyles.body1(context).copyWith(
              color: isSelected
                  ? Colors.black
                  : (isDisabled
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.4)
                        : theme.colorScheme.onSurface),
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
