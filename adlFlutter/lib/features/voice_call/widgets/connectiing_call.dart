import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../models/voice_call_models.dart';
import '../providers/voice_call_provider.dart';

class ConnectingCall extends ConsumerStatefulWidget {
  final VoiceCallState state;
  const ConnectingCall(this.state, {super.key});

  @override
  ConsumerState<ConnectingCall> createState() => _ConnectingCallState();
}

class _ConnectingCallState extends ConsumerState<ConnectingCall>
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
    final match = widget.state.currentMatch;
    final otherUser = match?.getOtherUserProfile(1);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Connecting animation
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
                  color: Colors.blue.withValues(alpha:0.3),
                  border: Border.all(color: Colors.blue, width: 3),
                ),
                child: Icon(
                  CupertinoIcons.phone_fill,
                  color: Colors.blue,
                  size: 50,
                ),
              ),
            );
          },
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'Connecting...',
          style: TextStyles.heading2(context).copyWith(color: AppColor.white),
        ),
        AppSpacing.sizedBoxMd,
        // Show user info if available
        if (otherUser != null) ...[
          CachedCircleAvatar(imageUrl: otherUser.avatarUrl??'', radius: AspectSize.scale(context, 40)),
          AppSpacing.sizedBoxMd,
          AppText(
            otherUser.name,
            style: TextStyles.heading3(context).copyWith(color: AppColor.white),
          ),
        ],
        AppSpacing.sizedBoxMd,
        AppText(
          'Establishing secure connection...',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.7)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
