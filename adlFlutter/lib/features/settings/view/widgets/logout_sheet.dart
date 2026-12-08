import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/models/translation_keys.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/color_const.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';

class LogoutConfirmationSheet extends ConsumerWidget {
  const LogoutConfirmationSheet({
    required this.onCancel,
    required this.onConfirm,
  });

  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: AppSpacing.bottomPad(context),
      ),
      decoration: const BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            AppSpacing.sizedBoxLg,
            AppText(
              TranslationKeys.settingsLogOutQuestion.tr(ref),
              style: TextStyles.heading3(context),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              TranslationKeys.settingsLogOutMessage.tr(ref),
              textAlign: TextAlign.center,
              style: TextStyles.body1(
                context,
              ).copyWith(color: Colors.grey.shade600),
            ),
            AppSpacing.sizedBoxLg,
            AppButton(
              text: TranslationKeys.settingsLogOut.tr(ref),
              width: double.infinity,
              onPressed: onConfirm,
              color: Colors.redAccent,
              isEnabled: true,
            ),
            AppSpacing.sizedBoxSm,
            TextButton(
              onPressed: onCancel,
              child: AppText(
                TranslationKeys.commonCancel.tr(ref),
                style: TextStyles.heading4(
                  context,
                ).copyWith(color: Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


