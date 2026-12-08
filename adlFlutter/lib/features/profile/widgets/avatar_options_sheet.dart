import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/color_const.dart';
import '../../../../shared/widgets/app_text.dart';

class AvatarOptionsSheet extends StatelessWidget {
  const AvatarOptionsSheet({
    super.key,
    this.onUploadGif,
    this.onUploadPic,
    this.onChangeAvatar,
    this.onAvatarHistory,
  });

  final VoidCallback? onUploadGif;
  final VoidCallback? onUploadPic;
  final VoidCallback? onChangeAvatar;
  final VoidCallback? onAvatarHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
      ),
      child: Container(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        decoration: const BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25),
            bottom: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container(
            //   width: 60,
            //   height: 5,
            //   decoration: BoxDecoration(
            //     color: Colors.grey.shade500,
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            // ),
            // AppSpacing.sizedBoxSm,
            // _AvatarOptionTile(
            //   label: 'Upload GIF avatar',
            //   icon: Icons.gif_box_outlined,
            //   onTap: onUploadGif,
            //   enabled: false,
            //   trailing: Row(
            //     mainAxisSize: MainAxisSize.min,
            //     children: [
            //       const Icon(Icons.lock_outline, size: 18, color: Colors.grey),
            //       AppSpacing.sizedBoxSm,
            //       Container(
            //         padding: const EdgeInsets.symmetric(
            //           horizontal: 8,
            //           vertical: 4,
            //         ),
            //         decoration: BoxDecoration(
            //           color: theme.colorScheme.primary.withValues(alpha:.12),
            //           borderRadius: BorderRadius.circular(12),
            //         ),
            //         child: AppText(
            //           'New',
            //           style: TextStyles.caption(context).copyWith(
            //             color: theme.colorScheme.primary,
            //             fontWeight: FontWeight.w600,
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            _AvatarOptionTile(
              label: 'Upload pic Avatar',
              icon: Icons.cloud_upload_outlined,
              onTap: onUploadPic,
            ),
            // _AvatarOptionTile(
            //   label: 'Change Avatar',
            //   icon: Icons.auto_awesome,
            //   onTap: onChangeAvatar,
            // ),
            // _AvatarOptionTile(
            //   label: 'Avatar history',
            //   icon: Icons.history,
            //   onTap: onAvatarHistory,
            // ),
            AppSpacing.sizedBoxLg,
            AppButton(
              onPressed: () {
                context.pop();
              },
              text: 'Cancel',
              textColor: Colors.black,
              fontWeight: FontWeight.normal,
              color: Colors.grey.shade200,
              isEnabled: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarOptionTile extends StatelessWidget {
  const _AvatarOptionTile({
    required this.label,
    required this.icon,
    this.onTap,
    this.trailing,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withValues(alpha: .05),
              child: Icon(icon, color: Colors.black),
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: AppText(
                label,
                style: TextStyles.body(context).copyWith(
                  color: enabled
                      ? theme.colorScheme.onSurface
                      : Colors.grey.shade500,
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (trailing == null)
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
