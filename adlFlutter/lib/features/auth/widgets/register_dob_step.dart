import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/auth/widgets/dob_picker_custom.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/color_const.dart';

class RegisterDobStep extends ConsumerStatefulWidget {
  const RegisterDobStep({super.key, this.initialDate, required this.onNext});

  final DateTime? initialDate;
  final ValueChanged<DateTime> onNext;

  @override
  ConsumerState<RegisterDobStep> createState() => _RegisterDobStepState();
}

class _RegisterDobStepState extends ConsumerState<RegisterDobStep> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = widget.initialDate ?? DateTime(now.year - 18, 1, 1);
  }

  //
  @override
  void didUpdateWidget(covariant RegisterDobStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null &&
        widget.initialDate != oldWidget.initialDate) {
      setState(() {
        _selectedDate = widget.initialDate!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: AppSpacing.xl),
          AppGradientText(
            TranslationKeys.authSelectBirthday.tr(ref),
            gradientType: AppGradientType.gold,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            TranslationKeys.authPleaseTellAppBirthday
                .tr(ref)
                .replaceAll('{0}', Label.appName),
            style: TextStyles.body(context).copyWith(color: AppColor.gold),
          ),
          SizedBox(height: AppSpacing.xl),
          DobPickerCustom(
            ref: ref,
            initialDate: widget.initialDate,
            onDateChanged: (date) {
              setState(() {
                _selectedDate = date;
              });
            },
          ),
          const Spacer(),
          SizedBox(height: AppSpacing.lg),
          Align(
            alignment: AlignmentGeometry.centerRight,
            child: AppButton(
              width: ScreenSize.width / 3,
              iconAlign: 'right',
              text: TranslationKeys.authNext.tr(ref),
              icon: Icons.arrow_forward_rounded,
              isEnabled: true,
              shadowAllowed: false,
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              onPressed: () => widget.onNext(_selectedDate),
            ),
          ),
          SizedBox(height: AppSpacing.bottomPad(context)),
        ],
      ),
    );
  }
}
