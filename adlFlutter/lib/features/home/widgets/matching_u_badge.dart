import 'dart:async';
import 'dart:math' as math;

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MatchingUBadge extends StatefulWidget {
  const MatchingUBadge({super.key});

  @override
  State<MatchingUBadge> createState() => _MatchingUBadgeState();
}

class _MatchingUBadgeState extends State<MatchingUBadge>
    with SingleTickerProviderStateMixin {
  static const Duration _avatarSwitchInterval = Duration(seconds: 3);
  static const Duration _avatarAnimationDuration = Duration(milliseconds: 400);

  late final AnimationController _equalizerController;
  Timer? _avatarTimer;
  int _currentIndex = 0;

  List<String> get _avatars => kPresetAvatars;

  @override
  void initState() {
    super.initState();
    _equalizerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _scheduleAvatarCycle();
  }

  void _scheduleAvatarCycle() {
    _avatarTimer?.cancel();
    _avatarTimer = Timer.periodic(_avatarSwitchInterval, (_) {
      if (!mounted || _avatars.isEmpty) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _avatars.length;
      });
    });
  }

  @override
  void dispose() {
    _avatarTimer?.cancel();
    _equalizerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double imageSize = ScreenSize.width / 11;
    final String imageUrl = _avatars.isEmpty
        ? ''
        : _avatars[_currentIndex % _avatars.length];

    return GestureDetector(
      onTap: (){
        context.push(RoutePath.onlineUserScreen);
      },
      child: Container(
        padding: EdgeInsets.only(
          left: AppSpacing.xs + 2,
          right: AppSpacing.xs,
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
          gradient: LinearGradient(
            colors: [AppColor.primary, Colors.red],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: SizedBox(
                width: imageSize,
                height: imageSize,
                child: AnimatedSwitcher(
                  duration: _avatarAnimationDuration,
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    final offsetAnimation = Tween<Offset>(
                      begin: const Offset(0.4, 0),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: offsetAnimation,
                        child: child,
                      ),
                    );
                  },
                  child: imageUrl.isEmpty
                      ? const SizedBox.shrink(key: ValueKey('empty-avatar'))
                      : CachedImage(
                          height: imageSize,
                          width: imageSize,
                          imageUrl: imageUrl,
                          key: ValueKey(imageUrl),
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 16,
                      child: _EqualizerBars(
                        controller: _equalizerController,
                        color: Colors.white,
                      ),
                    ),
                    AppSpacing.sizedBoxSm,
                    AppText(
                      '20',
                      style: TextStyles.viewAllBtn(
                        context,
                      ).copyWith(color: AppColor.white),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
                AppText(
                  'Matching with you',
                  style: TextStyles.caption2(context).copyWith(
                    color: AppColor.white.withValues(alpha:.7),
                    fontSize: AspectSize.scale(context, 10),
                  ),
                ),
              ],
            ),
            SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right,
              color: Colors.white,
              size: AspectSize.scale(context, 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _EqualizerBars extends StatelessWidget {
  const _EqualizerBars({required this.controller, required this.color});

  final AnimationController controller;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final bars = List.generate(3, (index) {
          final phase = (controller.value + index * 0.25) % 1.0;
          final normalized = math.sin(phase * 2 * math.pi).abs();
          final height = 8 + (normalized * 10); // between 8 and 18
          return Container(
            width: 2.5,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        });

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            bars[0],
            SizedBox(width: 3),
            bars[1],
            SizedBox(width: 3),
            bars[2],
          ],
        );
      },
    );
  }
}
