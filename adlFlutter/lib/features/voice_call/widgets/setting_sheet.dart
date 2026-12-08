import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingSheet extends StatelessWidget {
  const SettingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsGeometry.only(bottom: AppSpacing.bottomPad(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.md,
              top: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    'Settings',
                    textAlign: TextAlign.center,
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    context.pop();
                  },
                  icon: Icon(Icons.clear, color: AppColor.white),
                ),
              ],
            ),
          ),
          Divider(thickness: .09, color: Colors.grey.withValues(alpha:.4)),
          AppSpacing.sizedBoxSm,
          ListTile(
            title: AppText(
              'Call match',
              style: TextStyles.body(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
            ),
            subtitle: AppText(
              'Close will not call match for you',
              style: TextStyles.body(context).copyWith(
                color: AppColor.white.withValues(alpha:.7),
                fontSize: AspectSize.scale(context, 13),
              ),
            ),
            trailing: Transform.scale(
              scale: 1,
              child: Switch(value: true, onChanged: (v) {}),
            ),
          ),
          SizedBox(height: ScreenSize.height/12,)
        ],
      ),
    );
  }
}
