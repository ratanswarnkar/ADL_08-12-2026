import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/localization.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../auth/widgets/dob_picker_custom.dart';
import '../providers/local_user_provider.dart';
import '../providers/profile_edit_provider.dart';

class EditDobSheet extends ConsumerStatefulWidget {
  const EditDobSheet({super.key});

  @override
  ConsumerState<EditDobSheet> createState() => _EditDobSheetState();
}

class _EditDobSheetState extends ConsumerState<EditDobSheet> {
  late final DateTime _initialDate;

  @override
  void initState() {
    super.initState();
    final user = ref.read(localUserProvider).value;
    final now = DateTime.now();
    _initialDate = user?.dob != null
        ? DateTime.parse(user!.dob!)
        : DateTime(now.year - 18, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(localUserProvider).value;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final controller = ref.watch(
      editDobControllerProvider(_initialDate).notifier,
    );
    final state = ref.watch(editDobControllerProvider(_initialDate));

    return InsetBottomSheetOverlay(
      pad: EdgeInsetsGeometry.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      widget: [
        AppText(
          TranslationKeys.authSelectBirthday.tr(ref),
          style: TextStyles.heading4(context),
        ),
        AppSpacing.sizedBoxMd,
        DobPickerCustom(
          ref: ref,
          initialDate: state.value,
          onDateChanged: controller.updateValue,
        ),
        AppSpacing.sizedBoxLg,
        if (state.errorMessage != null) ...[
          AppText(
            state.errorMessage!,
            style: TextStyles.body(context).copyWith(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          AppSpacing.sizedBoxSm,
        ],
        Row(
          children: [
            Expanded(
              child: AppButton(
                height: 45,
                text: TranslationKeys.commonCancel.tr(ref),
                isEnabled: !state.isSaving,
                onPressed: () => Navigator.of(context).pop(),
                color: Colors.grey.shade200,
                textColor: Colors.black54,
              ),
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: AppButton(
                height: 45,
                text: TranslationKeys.commonSave.tr(ref),
                isEnabled: state.canSubmit,
                isLoading: state.isSaving,
                onPressed: () async {
                  final success = await controller.submit();
                  if (success && mounted) {
                    if (mounted) {
                      context.pop();
                      showSuccessMessage(
                        context,
                        'Birthday updated successfully',
                      );
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
