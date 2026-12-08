import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/start_up/provider/feedback_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_button.dart';
import '../controllers/feedback_controller.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  late final TextEditingController _descriptionController;

  List<String> _getCategories(WidgetRef ref) => [
    TranslationKeys.startUpCategoryUnderage.tr(ref),
    TranslationKeys.startUpCategoryAppProblems.tr(ref),
    TranslationKeys.startUpCategorySuggestion.tr(ref),
    TranslationKeys.startUpCategoryHashtag.tr(ref),
    TranslationKeys.startUpCategoryRecharge.tr(ref),
    TranslationKeys.startUpCategoryRoom.tr(ref),
    TranslationKeys.startUpCategoryLogin.tr(ref),
    TranslationKeys.startUpCategoryOthers.tr(ref),
  ];

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final model = ref.watch(feedbackProvider);
    if (_descriptionController.text != model.description) {
      _descriptionController.value = TextEditingValue(
        text: model.description,
        selection: TextSelection.collapsed(offset: model.description.length),
      );
    }
    final theme = Theme.of(context);
    final tabTextStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: AppBarBackButton(),
        titleSpacing: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FeedbackTab(
              label: TranslationKeys.startUpFeedback.tr(ref),
              isActive: model.activeTab == FeedbackTab.feedback,
              onTap: () => model.selectTab(FeedbackTab.feedback),
              textStyle: tabTextStyle,
            ),
            AppSpacing.sizedBoxMd,
            AppSpacing.sizedBoxMd,
            _FeedbackTab(
              label: TranslationKeys.startUpMyFeedback.tr(ref),
              isActive: model.activeTab == FeedbackTab.myFeedback,
              onTap: () => model.selectTab(FeedbackTab.myFeedback),
              textStyle: tabTextStyle,
            ),
          ],
        ),
      ),
      body: SizedBox(
        height: ScreenSize.height,
        width: ScreenSize.width,
        child: AppImageBackground(
          child: SafeArea(
            child: model.activeTab == FeedbackTab.feedback
                ? SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      top: AppSpacing.sm,
                      bottom: AppSpacing.bottomPad(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(
                          text: TranslationKeys.startUpSelectType.tr(ref),
                          theme: theme,
                        ),
                        AppSpacing.sizedBoxSm,
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: _getCategories(ref).map((category) {
                            final isSelected =
                                model.selectedCategory == category;
                            return ChoiceChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (_) => model.selectCategory(category),
                              selectedColor: AppColor.bottomNavDarkBg
                                  .withValues(alpha: 0.2),
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: isSelected
                                    ? Colors.black
                                    : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.7,
                                      ),
                              ),
                              backgroundColor: theme.colorScheme.surfaceVariant
                                  .withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: AppSpacing.xl),
                        _FieldLabel(
                          label: TranslationKeys.startUpDescription.tr(ref),
                          isRequired: true,
                          theme: theme,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          cursorColor: AppColor.primary,
                          style: TextStyle(color: AppColor.primary),
                          controller: _descriptionController,
                          maxLines: 6,
                          maxLength: 200,
                          onChanged: model.updateDescription,
                          decoration: InputDecoration(
                            hintText: TranslationKeys.startUpDescribeIssue.tr(
                              ref,
                            ),
                            filled: true,
                            fillColor: theme.colorScheme.surfaceVariant
                                .withValues(alpha: 0.4),
                            counterText:
                                '${model.description.characters.length}/200',
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl),

                        SizedBox(height: AppSpacing.xl),
                        _SectionTitle(
                          text: TranslationKeys.startUpContactEmail.tr(ref),
                          theme: theme,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AppText(
                          'redacted@example.com',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColor.gold,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl * 2),
                        AppButton(
                          color: AppColor.primary,
                          height: 55,
                          borderRadius: 50,
                          isEnabled: model.canSubmit,
                          isLoading: model.isSubmitting,
                          onPressed: model.canSubmit
                              ? () async {
                                  await model.submitFeedback();
                                  if (!context.mounted) return;

                                  if (model.errorMessage == null) {
                                    showSuccessMessage(
                                      context,
                                      'Feedback submitted successfully.',
                                    );
                                  } else {
                                    showErrorMessage(
                                      context,
                                      model.errorMessage!,
                                    );
                                  }
                                }
                              : null,
                          text: TranslationKeys.startUpSubmit.tr(ref),
                        ),
                      ],
                    ),
                  )
                : _MyFeedbackList(theme: theme, model: model, ref: ref),
          ),
        ),
      ),
    );
  }
}

class _FeedbackTab extends StatelessWidget {
  const _FeedbackTab({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.textStyle,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: AppGradientText(
              label,
              fontSize: AspectSize.scale(context, isActive ? 20 : 18),
              fontWeight: isActive ? FontWeight.bold : FontWeight.bold,
              gradientType: isActive
                  ? AppGradientType.whiteGray
                  : AppGradientType.gold,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: isActive ? 30 : 0,
            decoration: BoxDecoration(
              gradient: isActive
                  ? AppColor.whiteGrayGradient
                  : AppColor.goldGradient,
              // color: isActive ? activeColor : Colors.transparent,
              // borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    this.trailingText,
    this.isRequired = false,
    required this.theme,
  });

  final String label;
  final String? trailingText;
  final bool isRequired;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppText(
          label,
          style: TextStyles.viewAllBtn(
            context,
          ).copyWith(fontWeight: FontWeight.w600, color: AppColor.white),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          AppText(
            '*',
            style: TextStyles.viewAllBtn(
              context,
            ).copyWith(color: AppColor.white),
          ),
        ],
        if (trailingText != null) ...[
          const SizedBox(width: 4),
          AppText(
            trailingText!,
            style: theme.textTheme.bodySmall?.copyWith(color: AppColor.white),
          ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text, required this.theme});

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      fontWeight: FontWeight.w700,
      color: AppColor.white,
      fontSize: 20,
      // style: theme.textTheme.titleMedium?.copyWith(
      //   fontWeight: FontWeight.w700,
      //   color: AppColor.white,
      // ),
    );
  }
}

class _MyFeedbackList extends ConsumerWidget {
  const _MyFeedbackList({
    required this.theme,
    required this.model,
    required this.ref,
  });

  final ThemeData theme;
  final FeedbackViewModel model;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (model.isMyFeedbackLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (model.myFeedbacks.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => model.fetchMyFeedbacks(showLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: ScreenSize.height * 0.25),
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: theme.canvasColor),
            const SizedBox(height: 12),
            Center(
              child: AppText(
                TranslationKeys.startUpNoFeedbackYet.tr(ref),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.cardColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: AppText(
                TranslationKeys.startUpFeedbackWillAppearHere.tr(ref),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.canvasColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => model.fetchMyFeedbacks(showLoader: false),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
        ),
        itemCount: model.myFeedbacks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = model.myFeedbacks[index];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppText(
                        item.status.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    AppText(
                      item.createdAt.split('T').first,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.cardColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AppText(
                  item.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.canvasColor,
                  ),
                ),
                if (item.adminReply != null &&
                    item.adminReply!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: AppText(
                      'Admin reply: ${item.adminReply!}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.canvasColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
