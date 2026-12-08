import 'package:grandMastii/core/utils/color_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/localization.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/profile_edit_provider.dart';

class EditOccupationScreen extends ConsumerWidget {
  const EditOccupationScreen({super.key, this.initialOccupation});

  final String? initialOccupation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occupations = ref.watch(occupationsProvider);
    final provider = editOccupationControllerProvider(initialOccupation);
    final state = ref.watch(provider);
    ref.listen<SingleChoiceEditState>(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          message != previous?.errorMessage) {
        showErrorMessage(context, message);
      }
    });
    final controller = ref.read(provider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: TranslationKeys.profileOccupationTitle.tr(ref),
        backgroundColor: AppColor.white,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: AppText(
              TranslationKeys.commonSkip.tr(ref),
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                TranslationKeys.profileOccupationSubtitle.tr(ref),
                style: TextStyles.body1(
                  context,
                ).copyWith(color: Colors.grey.shade600),
              ),
              AppSpacing.sizedBoxLg,
              if (occupations.isEmpty)
                Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: occupations.length,
                    separatorBuilder: (_, __) => AppSpacing.sizedBoxMd,
                    itemBuilder: (context, index) {
                      final occupation = occupations[index].name;
                      final isSelected = occupation == state.selectedValue;
                      return _SelectionTile(
                        label: occupation,
                        isSelected: isSelected,
                        onTap: () => controller.select(occupation),
                      );
                    },
                  ),
                ),
              AppSpacing.sizedBoxMd,
              AppButton(
                text: TranslationKeys.commonSave.tr(ref),
                isEnabled: state.canSubmit,
                isLoading: state.isSaving,
                width: double.infinity,
                onPressed: state.canSubmit
                    ? () async {
                        final updated = await controller.save();
                        if (!context.mounted || updated == null) return;
                        showSuccessMessage(
                          context,
                          TranslationKeys.profileOccupationSuccess.tr(ref),
                        );
                        context.pop(updated);
                      }
                    : null,
              ),
              AppSpacing.sizedBoxSm,
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: isSelected
                ? outline.withValues(alpha: .12)
                : theme.colorScheme.onSurface.withValues(alpha: .05),
            border: Border.all(
              color: isSelected ? outline : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Center(
            child: AppText(
              label,
              style: TextStyles.body(context).copyWith(
                color: isSelected
                    ? outline
                    : theme.colorScheme.onSurface.withValues(alpha: .6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
