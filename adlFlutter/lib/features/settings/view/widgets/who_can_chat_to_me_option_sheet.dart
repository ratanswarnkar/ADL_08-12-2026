import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/models/translation_keys.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/bottom_sheet_layout.dart';
import '../settings_screen.dart';

class OptionSelectionSheet extends ConsumerWidget {
  const OptionSelectionSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selectedValue,
  });

  final String title;
  final List<SheetOption> options;
  final String selectedValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InsetBottomSheetOverlay(
      widget: [
        ...List.generate(options.length, (i) {
          final option = options[i];
          return Column(
            children: [
              actionItem(
                context,
                option.label,
                onTap: () => Navigator.of(context).pop(option.value),
              ),
              if (i < (options.length - 1)) divider(),
            ],
          );
        }),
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
