import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart' show AppSpacing;
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/providers/super_beans_provider.dart';

class UserHistoryOptionsSheet extends ConsumerStatefulWidget {
  const UserHistoryOptionsSheet({super.key});

  @override
  ConsumerState<UserHistoryOptionsSheet> createState() =>
      _UserHistoryOptionsSheetState();
}

class _UserHistoryOptionsSheetState extends ConsumerState<UserHistoryOptionsSheet> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(localUserProvider);
    final userId = userAsync.whenOrNull(data: (u) => u?.id);

    final superBeansAsync = userId != null
        ? ref.watch(superBeansProvider(userId))
        : const AsyncValue<dynamic>.loading();

    final beansValue = superBeansAsync.when(
      data: (data) => '${data.superbeans}',
      loading: () => '...',
      error: (_, __) => '--',
    );

    return Container(
      height: ScreenSize.height / 4,
      width: ScreenSize.width,
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
      ),
      decoration: const BoxDecoration(
        color: AppColor.bottomNavDarkBg,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          buildActionTile(
            'Current Beans',
            beansValue,
            Icons.history,
            context,
            () {
              Navigator.pop(context);
              context.push(RoutePath.currentSuperBeanScreen);
            },
            noHeader: false,
          ),
          AppSpacing.sizedBoxMd,
          buildActionTile(
            'History',
            null,
            Icons.history,
            context,
            () {
              Navigator.pop(context);
              context.push(RoutePath.userDetailedHistoryScreen);
            },
            noHeader: true,
          ),
        ],
      ),
    );
  }

  Widget buildActionTile(
    String title,
    String? value,
    IconData icon,
    BuildContext context,
    VoidCallback onTap, {
    bool noHeader = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        width: ScreenSize.width,
        decoration: BoxDecoration(
          color: AppColor.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            if (noHeader)
              Icon(
                icon,
                color: AppColor.white,
                size: AspectSize.scale(context, 18),
              ),
            AppSpacing.sizedBoxSm,
            Text(
              title,
              style: TextStyles.body(context).copyWith(color: AppColor.white),
            ),
            const Spacer(),
            if (value != null) ...[
              Text(
                value,
                style: TextStyles.body(context).copyWith(color: AppColor.white),
              ),
              AppSpacing.sizedBoxXs,
            ],
            if (noHeader)
              Icon(
                Icons.chevron_right,
                color: AppColor.white.withValues(alpha: 0.3),
                size: AspectSize.scale(context, 18),
              ),
          ],
        ),
      ),
    );
  }
}
