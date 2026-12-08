import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RulesSheet extends StatelessWidget {
  const RulesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      'Welcome to Call Match! You can match with real users and feel to talk with them.',
      'Each match will cost some time. It depends on how many user online now. So please be patient.',
      'For each talk, you will have 4min to talk with hidden identity. If you like to talk longer, you can show your identity and convince the opposite to show as well, Once both sides showing identities, you will get extra talk time.',
      'Also, showing identity can allow the opposite to check your profile and learn you more! Showing each other\'s identities also unlocks the conversation after the call ends.',
      'If you get any abused, provoked or impolite behaviour, please report to us. Also you can rate each call(good or bad) and we will get your feedback.',
    ];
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
                    'Rules',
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
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(items.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md,vertical: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          '${i + 1}.',
                          style: TextStyles.body(context).copyWith(
                            color: AppColor.white.withValues(alpha:.7),
                            fontSize: AspectSize.scale(context, 13),
                          ),
                        ),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          child: AppText(
                            items[i],
                            style: TextStyles.body(context).copyWith(
                              color: AppColor.white.withValues(alpha:.7),
                              fontSize: AspectSize.scale(context, 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
