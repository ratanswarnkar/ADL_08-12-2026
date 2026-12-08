import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/social_media/models/post_visibility.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VisibilitySelectionSheet extends ConsumerWidget {
  const VisibilitySelectionSheet({
    super.key,
    required this.selectedVisibility,
  });

  final PostVisibility selectedVisibility;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(color: Colors.transparent),
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
      ),
      alignment: AlignmentGeometry.bottomCenter,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        padding: EdgeInsetsGeometry.only(
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ScreenSize.width / 6,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            AppSpacing.sizedBoxMd,
            optionTile(
              context,
              PostVisibility.public,
              isSelected: selectedVisibility == PostVisibility.public,
            ),
            Divider(color: Colors.grey.shade400, thickness: .3),
            optionTile(
              context,
              PostVisibility.friends,
              isSelected: selectedVisibility == PostVisibility.friends,
            ),
            Divider(color: Colors.grey.shade400, thickness: .3),
            optionTile(
              context,
              PostVisibility.myself,
              isSelected: selectedVisibility == PostVisibility.myself,
            ),
            AppSpacing.sizedBoxMd,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: AppButton(
                text: TranslationKeys.commonCancel.tr(ref),
                isEnabled: true,
                color: Colors.grey.shade200,
                textColor: Colors.black,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget optionTile(
    BuildContext context,
    PostVisibility visibility, {
    bool isSelected = false,
  }) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(visibility),
      child: Container(
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          // color: isSelected
          //     ? AppColor.primary.withValues(alpha:0.1)
          //     : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              visibility.icon,
              color: isSelected ? AppColor.primary : Colors.black,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              visibility.displayName,
              style: TextStyles.body(context).copyWith(
                color: isSelected ? AppColor.primary : Colors.black,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColor.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
