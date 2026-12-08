import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/app_bar_back_button.dart';

class UserHeadSection extends ConsumerWidget {
  final VoidCallback? onHelpTap;

  const UserHeadSection({
    super.key,
    this.onHelpTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              AppBarBackButton(
                btnBgColor: Colors.brown.shade700.withValues(alpha:0.4),
                btnColor: AppColor.white,
              ),
              Expanded(
                child: Center(
                  child: AppText(
                    'User level',
                    style: TextStyles.heading2(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onHelpTap,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.brown.shade700.withValues(alpha:0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.help_outline,
                    color: AppColor.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
