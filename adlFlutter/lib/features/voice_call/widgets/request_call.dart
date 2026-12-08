import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/jelly_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../providers/voice_call_provider.dart';

class RequestCall extends ConsumerStatefulWidget {
  const RequestCall({super.key});

  @override
  ConsumerState<RequestCall> createState() => _RequestCallState();
}

class _RequestCallState extends ConsumerState<RequestCall>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Timer? _autoNavigateTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.primary.withValues(alpha:0.3),
                  border: Border.all(color: AppColor.primary, width: 3),
                ),
                child: Icon(
                  CupertinoIcons.search,
                  color: AppColor.white,
                  size: 50,
                ),
              ),
            );
          },
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'Finding a match...',
          style: TextStyles.heading2(context).copyWith(color: AppColor.white),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          'Please wait while we connect you',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.7)),
        ),
        AppSpacing.sizedBoxXl,
        AppButton(
          text: 'Cancel',
          borderRadius: 10,
          width: ScreenSize.width / 3,
          height: 45,
          isEnabled: true,
          shadowAllowed: false,
          color: Colors.red.withValues(alpha:0.4),

          onPressed: () {
            ref.read(voiceCallProvider.notifier).cancelMatching();
          },
        ),
        // ElevatedButton(
        //   onPressed: () =>
        //       ref.read(voiceCallProvider.notifier).cancelMatching(),
        //   style: ElevatedButton.styleFrom(
        //     backgroundColor: Colors.red.withValues(alpha:0.2),
        //     foregroundColor: Colors.red,
        //   ),
        //   child: const Text('Cancel'),
        // ),
      ],
    );
  }
}
