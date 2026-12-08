import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:flutter/material.dart';
import '../../core/utils/app_text_styles.dart';
import 'app_text.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? textColor;
  final double elevation;
  final bool automaticallyImplyLeading;
  final void Function()? onTap;

  const AppAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.textColor,
    this.elevation = 0,
    this.automaticallyImplyLeading = true, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: AppBarBackButton(onTap: onTap,),
      title: AppText(
        title,
        style: TextStyles.heading2(context).copyWith(
          fontWeight: FontWeight.normal,
          color:textColor?? Theme.of(context).colorScheme.onSurface
        ),
      ),
      actions: actions,
      centerTitle: centerTitle,
      backgroundColor:backgroundColor?? Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      // backgroundColor: backgroundColor ?? Colors.transparent,
      // foregroundColor: foregroundColor ?? theme.colorScheme.onBackground,
      elevation: elevation,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: automaticallyImplyLeading,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

