import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';

class UploadGifScreen extends StatelessWidget {
  const UploadGifScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: 'Upload GIF Avatar',
        backgroundColor: AppColor.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.bottomPad(context),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.gif_box_outlined,
                  size: 64,
                  color: AppColor.primary.withValues(alpha: 0.5),
                ),
              ),
              AppSpacing.sizedBoxXl,
              AppText(
                'GIF Avatars Coming Soon!',
                style: TextStyles.heading3(context),
                textAlign: TextAlign.center,
              ),
              AppSpacing.sizedBoxMd,
              AppText(
                'We\'re working on bringing animated GIF avatars to make your profile more fun and expressive. Stay tuned!',
                style: TextStyles.body(
                  context,
                ).copyWith(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              AppSpacing.sizedBoxXl,
              AppButton(
                text: 'Back to Profile',
                onPressed: () => context.pop(),
                color: Colors.grey.shade200,
                textColor: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
