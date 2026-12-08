import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/auth/providers/register_state.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/color_const.dart';

extension _GenderPalette on GenderSelection {
  String label(WidgetRef ref) {
    switch (this) {
      case GenderSelection.female:
        return TranslationKeys.authFemale.tr(ref);
      case GenderSelection.male:
        return TranslationKeys.authMale.tr(ref);
    }
  }

  String get icon {
    switch (this) {
      case GenderSelection.female:
        return Graphics.female;
      case GenderSelection.male:
        return Graphics.male;
    }
  }

  Color backgroundColor(BuildContext context) {
    final theme = Theme.of(context);
    switch (this) {
      case GenderSelection.female:
        return const Color(0xFFFFE5EC);
      case GenderSelection.male:
        return theme.colorScheme.primary.withValues(alpha: 0.1);
    }
  }

  Color accentColor(BuildContext context) {
    switch (this) {
      case GenderSelection.female:
        return const Color(0xFFE91E63);
      case GenderSelection.male:
        return const Color(0xFF3F51B5);
    }
  }
}

class RegisterGenderStep extends ConsumerWidget {
  const RegisterGenderStep({
    super.key,
    required this.selectedGender,
    required this.onGenderTap,
  });

  final GenderSelection? selectedGender;
  final ValueChanged<GenderSelection> onGenderTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: AppSpacing.xl),
          AppGradientText(
            TranslationKeys.authYourGender.tr(ref),
            gradientType: AppGradientType.gold,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            TranslationKeys.authPleaseTellAppGender
                .tr(ref)
                .replaceAll('{0}', Label.appName),
            style: TextStyles.body(context).copyWith(color: AppColor.gold),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: GenderSelection.values
                .map(
                  (gender) => Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                    ),
                    child: _GenderCard(
                      gender: gender,
                      isSelected: gender == selectedGender,
                      onTap: () => onGenderTap(gender),
                      ref: ref,
                    ),
                  ),
                )
                .toList(),
          ),
          const Spacer(),
          AppText(
            TranslationKeys.authGenderCannotChange.tr(ref),
            style: TextStyles.caption(context).copyWith(color: theme.hintColor),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.bottomPad(context) + AppSpacing.lg),
        ],
      ),
    );
  }
}

class _GenderCard extends ConsumerWidget {
  const _GenderCard({
    required this.gender,
    required this.isSelected,
    required this.onTap,
    required this.ref,
  });

  final GenderSelection gender;
  final bool isSelected;
  final VoidCallback onTap;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accent = gender.accentColor(context);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            width: ScreenSize.width / 3.5,
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.only(top: AppSpacing.md),
            decoration: BoxDecoration(
              // color: gender.backgroundColor(context),
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isSelected ? accent : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: accent.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: Image.asset(gender.icon),
          ),
          SizedBox(height: AppSpacing.sm),
          AppText(
            gender.label(ref),
            style: TextStyles.body(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppColor.bottomNavDarkBg,
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterGenderConfirmationDialog extends ConsumerWidget {
  const RegisterGenderConfirmationDialog({
    super.key,
    required this.gender,
    required this.onCancel,
    required this.onConfirm,
  });

  final GenderSelection gender;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accent = gender.accentColor(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: gender.backgroundColor(context),
              backgroundImage: AssetImage(gender.icon),
            ),
            SizedBox(height: AppSpacing.md),
            AppText(
              gender.label(ref),
              style: TextStyles.body(
                context,
              ).copyWith(color: accent, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSpacing.lg),
            AppText(
              TranslationKeys.authCarefulSelectingGender.tr(ref),
              style: TextStyles.heading4(
                context,
              ).copyWith(color: theme.colorScheme.onSurface),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              TranslationKeys.authVoiceVerificationWarning.tr(ref),
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      side: BorderSide(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.1,
                        ),
                      ),
                      backgroundColor: theme.colorScheme.surfaceVariant
                          .withValues(alpha: 0.4),
                    ),
                    child: AppText(
                      TranslationKeys.authBack.tr(ref),
                      style: TextStyles.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: theme.colorScheme.primary,
                    ),
                    child: AppText(
                      TranslationKeys.authConfirm.tr(ref),
                      style: TextStyles.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
