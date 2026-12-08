import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/localization.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_text.dart';

class SystemLanguageScreen extends ConsumerWidget {
  const SystemLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(currentLocaleProvider);
    final localizationController = ref.read(localizationControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: TranslationKeys.settingsSystemLanguage.tr(ref),
        backgroundColor: AppColor.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                TranslationKeys.settingsSelectPreferredLanguage.tr(ref),
                style: TextStyles.body1(context).copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              AppSpacing.sizedBoxLg,
              Expanded(
                child: ListView.separated(
                  itemCount: AppLocale.values.length,
                  separatorBuilder: (_, __) => AppSpacing.sizedBoxSm,
                  itemBuilder: (context, index) {
                    final locale = AppLocale.values[index];
                    final isSelected = locale == currentLocale;
                    return _LanguageSelectionTile(
                      locale: locale,
                      isSelected: isSelected,
                      onTap: () {
                        // Change language immediately
                        localizationController.setLocale(locale);
                        // Pop back to settings
                        Future.delayed(const Duration(milliseconds: 100), () {
                          if (context.mounted) {
                            context.pop();
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              AppSpacing.sizedBoxSm,
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageSelectionTile extends StatelessWidget {
  const _LanguageSelectionTile({
    required this.locale,
    required this.isSelected,
    required this.onTap,
  });

  final AppLocale locale;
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
                ? outline.withValues(alpha:.12)
                : theme.colorScheme.onSurface.withValues(alpha:.05),
            border: Border.all(
              color: isSelected ? outline : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  locale.displayName,
                  style: TextStyles.body(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? outline
                        : theme.colorScheme.onSurface.withValues(alpha:.7),
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: outline,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

