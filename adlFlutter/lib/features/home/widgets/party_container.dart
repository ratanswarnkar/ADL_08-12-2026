import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

class PartyContainer extends StatelessWidget {
  final List<Color> color;
  final String imageIcon;
  final void Function()? onTap;
  final String label;
  final double? w;
  final double? h;
  const PartyContainer({
    super.key,
    required this.color,
    required this.imageIcon,
    this.onTap,
    required this.label, this.w, this.h,
  });

  @override
  Widget build(BuildContext context) {
    final width = w?? ScreenSize.width / 2.28;
    final height =h?? width / 1.7;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.md),
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: color),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              label,
              style: TextStyles.heading4(context).copyWith(
                color: AppColor.white,
                fontWeight: FontWeight.bold,
                fontSize: AspectSize.scale(context, width/11),
              ),
            ),
            Spacer(),
            SizedBox(
              height: height / 1.6,
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColor.white.withValues(alpha:.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.navigate_next_outlined,
                      color: AppColor.white,
                      size: AspectSize.scale(context, 20),
                    ),
                  ),
                  Spacer(),
                  Image.asset(imageIcon, scale: .8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
