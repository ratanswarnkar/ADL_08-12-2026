import 'package:flutter/material.dart';
import '../../core/utils/app_sizing.dart';
import '../../core/utils/app_spacing.dart';
import '../../core/utils/app_text_styles.dart';
import '../../core/utils/color_const.dart';
import '../../generated/assets.dart' show Assets;
import 'app_text.dart';

class NoDataWidget extends StatelessWidget {
  const NoDataWidget({
    super.key,
    required this.message,
    required this.content,
    this.didTb = false,
    this.hadMargin = true,
    this.textColor,
  });
  final String message;
  final String content;
  final bool didTb;
  final bool hadMargin;
  final Color? textColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: hadMargin
          ? EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.lg,
            )
          : null,
      width: ScreenSize.width,
      decoration: BoxDecoration(
        // color: didTb ? Colors.transparent : AppColor.white,
        // borderRadius: BorderRadius.circular(12),
        // border: didTb
        //     ? null
        //     : Border.all(color: Colors.grey.withValues(alpha: .2)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Image.asset(Assets.iconsEmptyBox, scale: 6),
            // AppSpacing.sizedBoxSm,
            AppText(
              message,
              style: TextStyles.heading4(context).copyWith(color: Colors.white),
            ),
            SizedBox(height: AppSpacing.xs),
            AppText(content, textAlign: TextAlign.center, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
