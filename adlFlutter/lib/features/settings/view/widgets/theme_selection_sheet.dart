import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/theme/models/app_theme.dart';
import 'package:grandMastii/core/theme/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/models/translation_keys.dart';
import '../../../../core/utils/app_sizing.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/bottom_sheet_layout.dart';

class ThemeSelectionSheet extends ConsumerWidget {
  const ThemeSelectionSheet({
    super.key,
    required this.currentTheme,
  });

  final AppTheme currentTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeController = ref.read(themeControllerProvider.notifier);
    
    return InsetBottomSheetOverlay(
      widget: [
        _buildThemeOption(
          context,
          ref,
          AppTheme.image,
          AppTheme.image.displayName,
          currentTheme == AppTheme.image,
          onTap: () async {
            await themeController.setTheme(AppTheme.image);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
        divider(),
        _buildThemeOption(
          context,
          ref,
          AppTheme.gradient,
          AppTheme.gradient.displayName,
          currentTheme == AppTheme.gradient,
          onTap: () async {
            await themeController.setTheme(AppTheme.gradient);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: AppButton(
            text: TranslationKeys.commonCancel.tr(ref),
            isEnabled: true,
            color: Colors.grey.shade200,
            textColor: Colors.black,
            onPressed: () => context.pop(),
          ),
        ),
      ],
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    String label,
    bool isSelected,
    {required VoidCallback onTap}
  ) {
    return actionItem(
      context,
      label,
      isSelected: isSelected,
      onTap: onTap,
    );
  }

  Widget actionItem(
    BuildContext context,
    String label, {
    bool isSelected = false,
    bool isDisabled = false,
    void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        alignment: AlignmentGeometry.center,
        width: double.infinity,
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.lg,
          top: AppSpacing.lg,
        ),
        child: AppText(
          label,
          style: TextStyles.body(context).copyWith(
            color: isSelected ? Colors.black : Colors.grey.shade700,
            fontSize: AspectSize.scale(context, 14),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          textAlign: TextAlign.left,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget divider() {
    return Divider(color: Colors.grey.shade400, thickness: .3, height: 0);
  }
}
