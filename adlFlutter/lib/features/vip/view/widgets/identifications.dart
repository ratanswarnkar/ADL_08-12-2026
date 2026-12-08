import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/cached_image.dart' show CachedImage;
import '../../../../shared/widgets/shimmer_placeholder.dart';
import '../../../settings/models/vip_level_identification_model.dart';

class IdentificationsWidget extends StatefulWidget {
  const IdentificationsWidget({super.key, required this.content});
  final VIPLevelIdentificationModel content;
  @override
  State<IdentificationsWidget> createState() => _IdentificationsWidgetState();
}

class _IdentificationsWidgetState extends State<IdentificationsWidget> {
  @override
  Widget build(BuildContext context) {
    final appBarColor = Color(0xfff5db95).withValues(alpha: .8);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          begin: AlignmentGeometry.topCenter,
          end: AlignmentGeometry.bottomCenter,
          colors: [Colors.yellow.withValues(alpha: .7), appBarColor],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: AlignmentGeometry.topCenter,
              end: AlignmentGeometry.bottomCenter,
              colors: [
                Colors.orangeAccent.withValues(alpha: .1),
                CupertinoColors.black.withValues(alpha: .3),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                alignment: AlignmentGeometry.center,
                // height: ScreenSize.height*0.08,
                //   width: ScreenSize.width*0.35,
                child: CachedImage(
                  imageUrl: widget.content.identificationImage ?? '',
                  fit: BoxFit.contain,
                  width: ScreenSize.width * 0.35,
                  height: ScreenSize.height * 0.08,
                  borderRadius: BorderRadius.circular(12),
                  placeholder: ShimmerPlaceholder(
                    width: ScreenSize.width * 0.35,
                    height: ScreenSize.height * 0.08,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              AppText(
                widget.content.identificationName ?? '',
                style: TextStyles.viewAllBtn(
                  context,
                ).copyWith(color: appBarColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
