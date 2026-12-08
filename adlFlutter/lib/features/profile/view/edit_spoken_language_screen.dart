import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../constants/profile_option_lists.dart';
import '../providers/profile_edit_provider.dart';
import '../../settings/providers/config_provider.dart';

class EditSpokenLanguageScreen extends ConsumerWidget {
  const EditSpokenLanguageScreen({super.key, this.initialLanguage});

  final String? initialLanguage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editSpokenLanguageControllerProvider(initialLanguage);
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
    final languageOptions = ref.watch(languagesProvider);
    final items = languageOptions.isNotEmpty
        ? languageOptions.map((e) => e.name).toList()
        : ProfileOptionLists.spokenLanguages;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppAppBar(
        title: 'Spoken Language',
        backgroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: AppText(
              'Skip',
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Select the language you speak most comfortably',
                style: TextStyles.body1(
                  context,
                ).copyWith(color: Colors.grey.shade600),
              ),
              AppSpacing.sizedBoxLg,
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => AppSpacing.sizedBoxMd,
                  itemBuilder: (context, index) {
                    final language = items[index];
                    final isSelected = language == state.selectedValue;
                    return _SelectionTile(
                      label: language,
                      isSelected: isSelected,
                      onTap: () => controller.select(language),
                    );
                  },
                ),
              ),
              AppSpacing.sizedBoxMd,
              AppButton(
                text: state.isSaving ? 'Saving...' : 'Save',
                isEnabled: state.canSubmit,
                isLoading: state.isSaving,
                width: double.infinity,
                onPressed: state.canSubmit
                    ? () async {
                        final updated = await controller.save();
                        if (!context.mounted || updated == null) return;
                        showSuccessMessage(
                          context,
                          'Spoken language updated successfully',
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
