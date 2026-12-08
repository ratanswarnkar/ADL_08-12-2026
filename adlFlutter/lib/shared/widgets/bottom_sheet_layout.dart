import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InsetBottomSheetOverlay extends ConsumerWidget {
  final List<Widget> widget;
  final EdgeInsetsGeometry? pad;

  const InsetBottomSheetOverlay({
    super.key,
    required this.widget,
    this.pad
  });


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(color: Colors.transparent),
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
      ),
      alignment: AlignmentGeometry.bottomCenter,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        padding: pad ??EdgeInsetsGeometry.only(
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ScreenSize.width / 8,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            AppSpacing.sizedBoxMd,
            ...widget,
          ],
        ),
      ),
    );
  }
}
