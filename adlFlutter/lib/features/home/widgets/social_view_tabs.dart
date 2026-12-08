import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:flutter/material.dart';

class SocialViewTabs extends StatelessWidget implements PreferredSizeWidget {
  const SocialViewTabs({
    super.key,
    required this.tabs,
    required this.height,
    this.labelColor,
    this.shouldIconAllowed = true,
    this.controller,
  });

  final List<String> tabs;
  final double height;
  final Color? labelColor;
  final bool shouldIconAllowed;
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final TabController? resolvedController =
        controller ?? DefaultTabController.of(context);
    assert(
      resolvedController != null,
      'A TabController must be provided via the constructor or DefaultTabController.',
    );

    final baseStyle = TextStyles.body(context).copyWith(color: AppColor.white);

    final listenables = <Listenable>[resolvedController!];
    final animation = resolvedController.animation;
    if (animation != null) {
      listenables.add(animation);
    }

    return AnimatedBuilder(
      animation: Listenable.merge(listenables),
      builder: (context, _) {
        final activeIndex = resolvedController.index;
        final showSettings = activeIndex == 2 && shouldIconAllowed;

        return Container(
          padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: resolvedController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicator: UnderlineTabIndicator(
                    borderSide: const BorderSide(
                      color: AppColor.primary,
                      width: 1,
                    ),
                    insets: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  ),
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerHeight: 0,
                  dividerColor: Colors.transparent,
                  labelPadding: EdgeInsets.only(right: AppSpacing.lg),
                  labelColor: labelColor ?? AppColor.white,
                  unselectedLabelColor: labelColor != null
                      ? Colors.black.withValues(alpha: .7)
                      : AppColor.white.withValues(alpha:.7),
                  labelStyle: baseStyle.copyWith(
                    fontSize: AspectSize.scale(context, 20),
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedLabelStyle: baseStyle.copyWith(
                    fontSize: AspectSize.scale(context, 18),
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: tabs.map((label) => Tab(text: label)).toList(),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: showSettings
                    ? Container(
                        key: const ValueKey('settings-visible'),
                        margin: EdgeInsets.only(left: AppSpacing.sm),
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.grey.withValues(alpha:.18),
                        ),
                        child: const Icon(
                          Icons.settings,
                          color: AppColor.white,
                        ),
                      )
                    : const SizedBox(key: ValueKey('settings-hidden')),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
