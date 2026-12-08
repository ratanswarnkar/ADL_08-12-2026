import 'package:flutter/material.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';

class ProfileColumn extends StatelessWidget {
  const ProfileColumn({
    required this.name,
    required this.avatarUrl,
    this.showIdentityButton = false,
  });

  final String name;
  final String avatarUrl;
  final bool showIdentityButton;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(radius: 40, backgroundImage: NetworkImage(avatarUrl)),
        AppSpacing.sizedBoxSm,
        AppText(
          name,
          style: TextStyles.body1(context).copyWith(color: AppColor.white),
        ),
        if (showIdentityButton) ...[
          AppSpacing.sizedBoxMd,
          Container(
            padding: EdgeInsetsGeometry.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColor.primary, Colors.purpleAccent],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: AppText(
              'Show identity',
              style: TextStyles.caption(
                context,
              ).copyWith(color: AppColor.white),
            ),
          ),
        ],
      ],
    );
  }
}