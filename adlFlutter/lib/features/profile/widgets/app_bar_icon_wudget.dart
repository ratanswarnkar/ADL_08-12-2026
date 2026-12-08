import 'package:flutter/material.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';

Widget appBarIcon(
  BuildContext context,
  String leadingIcon,
  double lSize, {
  void Function()? onTap,
  bool shouldShowAdd = true,
  dynamic value,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.only(
        left: AppSpacing.sm,
        right: 2,
        top: 2,
        bottom: 2,
      ),
      // decoration: BoxDecoration(
      //   color: AppColor.white,
      //   borderRadius: BorderRadius.circular(30),
      // ),
      child: Row(
        children: [
          Image.asset(leadingIcon, scale: lSize),
          AppSpacing.sizedBoxSm,
          AppText(
            '$value',
            style: TextStyles.viewAllBtn(context).copyWith(color: Colors.white),
          ),
          if (shouldShowAdd) ...[
            AppSpacing.sizedBoxSm,
            Icon(
              Icons.add_circle,
              color: AppColor.primary,
              size: AspectSize.scale(context, 22),
            ),
          ],
        ],
      ),
    ),
  );
}
