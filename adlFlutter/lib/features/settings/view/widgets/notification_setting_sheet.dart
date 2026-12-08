import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/models/translation_keys.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../providers/user_settings_provider.dart';

class NotificationSettingSheet extends ConsumerWidget {
  const NotificationSettingSheet({super.key});

  static const _options = [
    _NotificationOption(
      labelKey: TranslationKeys.settingsPushAll,
      value: 'all',
    ),
    _NotificationOption(
      labelKey: TranslationKeys.settingsPushMessagesMoments,
      value: 'only_message_moments_and_interaction',
    ),
    _NotificationOption(
      labelKey: TranslationKeys.settingsPushMessagesOnly,
      value: 'only_message',
    ),
    _NotificationOption(
      labelKey: TranslationKeys.settingsPushNone,
      value: 'no',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(userSettingsControllerProvider);
    final controller = ref.read(userSettingsControllerProvider.notifier);
    final selected = settingsState.settings?.pushNotification ?? 'all';
    final isSaving = settingsState.isSaving;

    return InsetBottomSheetOverlay(
      widget: [
        for (int index = 0; index < _options.length; index++) ...[
          actionItem(
            context,
            _options[index].labelKey.tr(ref),
            isSelected: selected == _options[index].value,
            isDisabled: isSaving,
            onTap: () async {
              if (_options[index].value == selected || isSaving) {
                context.pop();
                return;
              }
              final success = await controller.updateSettings(
                pushNotification: _options[index].value,
              );
              if (!context.mounted) return;
              if (success) {
                showSuccessMessage(
                  context,
                  TranslationKeys.settingsNotificationUpdated.tr(ref),
                );
                context.pop();
              } else {
                final error =
                    ref.read(userSettingsControllerProvider).errorMessage ??
                    'Failed to update notification preference';
                showErrorMessage(context, error);
              }
            },
          ),
          if (index != _options.length - 1) divider(),
        ],
        if (isSaving) ...[
          AppSpacing.sizedBoxSm,
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: CircularProgressIndicator.adaptive(),
          ),
        ],
        AppSpacing.sizedBoxMd,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: AppButton(
            text: TranslationKeys.commonCancel.tr(ref),
            isEnabled: true,
            color: Colors.grey.shade200,
            textColor: Colors.black,
            onPressed: () => context.pop(),
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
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
        // Row(
        //   children: [
        //     Expanded(
        //       child: AppText(
        //         label,
        //         style: TextStyles.body(context).copyWith(
        //           color: isSelected ? Colors.black : Colors.grey.shade700,
        //           fontSize: AppFontSize.scale(context, 14),
        //           fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        //         ),
        //         textAlign: TextAlign.left,
        //         maxLines: 2,
        //         overflow: TextOverflow.ellipsis,
        //       ),
        //     ),
        //     // if (isSelected)
        //     //   Icon(Icons.check_circle, color: Colors.green.shade500, size: 20),
        //   ],
        // ),
      ),
    );
  }

  Widget divider() {
    return Divider(color: Colors.grey.shade400, thickness: .3, height: 0);
  }
}

class _NotificationOption {
  const _NotificationOption({required this.labelKey, required this.value});

  final String labelKey;
  final String value;
}
