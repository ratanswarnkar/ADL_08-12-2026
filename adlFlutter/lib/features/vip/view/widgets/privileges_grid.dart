import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart' show TextStyles;
import '../../../../core/utils/color_const.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/cached_image.dart';
import '../../../../shared/widgets/shimmer_placeholder.dart';
import '../../providers/vip_provider.dart';

class PrivilegesGridWidget extends ConsumerWidget {
  const PrivilegesGridWidget({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the current level to trigger rebuilds when it changes
    final currentLevel = ref.watch(currentVIPLevelProvider);
    final availablePrivileges = ref.watch(vipProvider).getVIPPrivileges();
    final levelPrivileges = ref
        .watch(vipProvider)
        .getVIPLevelPrivileges(currentLevel);
    return Column(
      children: [
        AppText(
          'Exclusive Privileges',
          style: TextStyles.heading4(context).copyWith(
            color: AppColor.bottomNavDarkBg,
            fontWeight: FontWeight.w400,
          ),
        ),
        AppSpacing.sizedBoxSm,
        AppText(
          '(${levelPrivileges.length}/${availablePrivileges.length})',
          color: AppColor.bottomNavDarkBg,
        ),
        AppSpacing.sizedBoxMd,
        GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
            mainAxisSpacing: 0,
            crossAxisSpacing: 0,
          ),
          itemCount: availablePrivileges.length,
          itemBuilder: (context, index) {
            bool isAvailable = levelPrivileges.contains(
              availablePrivileges[index].id.toString(),
            );
            final c = availablePrivileges[index];
            return privilegeItem(c.name!, c.icon!, context, isAvailable);
          },
        ),
      ],
    );
  }

  Widget privilegeItem(
    String title,
    String iconPath,
    BuildContext context,
    bool isAvailable,
  ) {
    return Container(
      padding: EdgeInsets.all(5),
      child: Stack(
        alignment: AlignmentGeometry.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Column(
              children: [
                Expanded(
                  child: CachedImage(
                    imageUrl: iconPath,
                    fit: BoxFit.contain,
                    placeholder: const ShimmerPlaceholder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                ),
                // AppSpacing.sizedBoxXl,
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.viewAllBtn(
                    context,
                  ).copyWith(color: AppColor.bottomNavDarkBg),
                ),
              ],
            ),
          ),
          // if (!isAvailable)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.white.withValues(alpha: !isAvailable ? .8 : .3),
            ),
          ),
        ],
      ),
    );
  }
}
