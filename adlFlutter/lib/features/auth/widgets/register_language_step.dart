import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegisterLanguageStep extends ConsumerWidget {
  const RegisterLanguageStep({
    super.key,
    required this.selectedLanguage,
    required this.onLanguageSelected,
    required this.onNext,
    required this.onSkip,
    required this.isNextEnabled,
  });

  final String? selectedLanguage;
  final ValueChanged<String> onLanguageSelected;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final bool isNextEnabled;

  static const List<String> _languageCodes = [
    'English',
    'Hinglish',
    'Marathi',
    'Gujarati',
    'Kannada',
  ];

  List<String> _getLanguageOptions(WidgetRef ref) => [
    TranslationKeys.authLanguageEnglish.tr(ref),
    TranslationKeys.authLanguageHinglish.tr(ref),
    TranslationKeys.authLanguageMarathi.tr(ref),
    TranslationKeys.authLanguageGujarati.tr(ref),
    TranslationKeys.authLanguageKannada.tr(ref),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppText(
            TranslationKeys.authContentLanguage.tr(ref),
            style: TextStyles.heading2(context).copyWith(
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.sm),
          AppText(
            TranslationKeys.authChooseLanguageComfortable.tr(ref),
            style: TextStyles.body1(context).copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha:0.7),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.xl),
          Expanded(
            child: ListView.separated(
              itemCount: _getLanguageOptions(ref).length,
              separatorBuilder: (_, __) => SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final languageCode = _languageCodes[index];
                final language = _getLanguageOptions(ref)[index];
                final bool isSelected = languageCode == selectedLanguage;
                return _LanguageOptionTile(
                  language: language,
                  isSelected: isSelected,
                  onTap: () => onLanguageSelected(languageCode),
                );
              },
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          AppButton(
            text: TranslationKeys.authNext.tr(ref),
            onPressed: isNextEnabled ? onNext : null,
            isEnabled: isNextEnabled,
            width: double.infinity,
          ),
          SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: onSkip,
            child: AppText(
              TranslationKeys.authSkip.tr(ref),
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha:0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.bottomPad(context)),
        ],
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final String language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color outline = theme.colorScheme.primary;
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
                ? outline.withValues(alpha:0.12)
                : theme.colorScheme.onSurface.withValues(alpha:0.05),
            border: Border.all(
              color: isSelected ? outline : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Center(
            child: AppText(
              language,
              style: TextStyles.body(context).copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? outline
                    : theme.colorScheme.onSurface.withValues(alpha:0.7),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


