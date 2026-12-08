import 'dart:math' as math;
import 'dart:math';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/voice_call/providers/voice_call_provider.dart';
import 'package:grandMastii/features/voice_call/widgets/bg_galaxy_look.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../models/voice_call_models.dart';
import '../widgets/rules_sheet.dart';

class CallingScreen extends ConsumerStatefulWidget {
  const CallingScreen({
    super.key,
    required this.duration,
    this.remainingTime,
    this.currentUse,
    this.otherUser,
    required this.state,
  });
  final String duration;
  final String? remainingTime;
  final VoiceCallUserProfile? currentUse;
  final VoiceCallUserProfile? otherUser;
  final VoiceCallState state;

  @override
  ConsumerState<CallingScreen> createState() => _CallingScreenState();
}

class _CallingScreenState extends ConsumerState<CallingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return BgGalaxyLook(
      child: Container(
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.lg,
          bottom: AppSpacing.bottomPad(context),
        ),
        color: Colors.transparent,
        child: Column(
          children: [
            SizedBox(height: AppSpacing.topPad(context) * 2),
            AppSpacing.sizedBoxMd,
            SizedBox(
              width: ScreenSize.width / 1.6,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ProfileColumn(
                    name: widget.currentUse!.name,
                    avatarUrl: widget.currentUse!.avatarUrl ?? '',
                  ),
                  Expanded(
                    child: Container(
                      margin: EdgeInsetsGeometry.only(top: 5),
                      height: 60,
                      child: AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, __) => CustomPaint(
                          painter: FrequencyLinkPainter(
                            progress: _pulse.value,
                            // masterProgress: _controller.value,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _ProfileColumn(
                    name: widget.otherUser!.name,
                    avatarUrl: kPresetAvatars[1],
                    showIdentityButton: false,
                  ),
                ],
              ),
            ),
            // AppSpacing.sizedBoxMd,
            Spacer(),
            AppText(
              textAlign: TextAlign.center,
              'In call hidden identity, You can access each other\'s profiles by showing your identities.',
              style: TextStyles.body(context).copyWith(
                color: AppColor.white.withValues(alpha:.7),
                fontSize: AspectSize.scale(context, 14),
              ),
            ),
            Spacer(),
            AppText(
              widget.duration,
              style: TextStyles.heading1(
                context,
              ).copyWith(color: AppColor.white),
            ),
            AppText(
              'In call',
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.tealAccent),
            ),
            if (widget.remainingTime != null && widget.remainingTime != '--:--' && widget.state.isTimerActive) ...[
              AppSpacing.sizedBoxSm,
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha:0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.red.withValues(alpha:0.5), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.clock,
                      color: Colors.red,
                      size: 16,
                    ),
                    AppSpacing.sizedBoxSm,
                    AppText(
                      widget.remainingTime!,
                      style: TextStyles.body(context).copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            AppSpacing.sizedBoxMd,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                actionButton(
                  onTap: () {
                    ref.read(voiceCallProvider.notifier).toggleMic();
                  },
                  context,
                  state.isMicEnabled ? Icons.mic_outlined : Icons.mic_off,
                  state.isMicEnabled ? 'Microphone on' : 'Microphone off',
                ),
                actionButton(
                  onTap: () {
                    ref.read(voiceCallProvider.notifier).endCall();
                  },
                  context,
                  Icons.call_end,
                  'Hang up',
                  isBgColorAllowed: true,
                ),
                actionButton(
                  onTap: () {
                    ref.read(voiceCallProvider.notifier).toggleSpeaker();
                  },
                  context,
                  state.isSpeakerEnabled
                      ? Icons.volume_up
                      : CupertinoIcons.speaker_slash,
                  state.isSpeakerEnabled ? 'Speaker' : 'Speaker off',
                ),
              ],
            ),
            AppSpacing.sizedBoxLg,
          ],
        ),
      ),
    );
  }

  Widget actionButton(
    BuildContext context,
    IconData icon,
    String label, {
    bool isBgColorAllowed = false,
    void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: ScreenSize.width / 3.5,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(13),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isBgColorAllowed ? AppColor.white.withValues(alpha:.1) : null,
              ),
              child: Icon(
                icon,
                size: AspectSize.scale(context, 35),
                color: AppColor.white,
              ),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              label,
              style: TextStyles.body(context).copyWith(
                color: AppColor.white.withValues(alpha:.8),
                fontSize: AspectSize.scale(context, 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileColumn extends StatelessWidget {
  const _ProfileColumn({
    required this.name,
    required this.avatarUrl,
    this.showIdentityButton = false,
  });

  final String name;
  final String avatarUrl;
  final bool showIdentityButton;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CachedCircleAvatar(
          imageUrl: avatarUrl,
          radius: AspectSize.scale(context, 35),
        ),
        // CircleAvatar(radius: 40, backgroundImage: NetworkImage(avatarUrl)),
        AppSpacing.sizedBoxSm,
        AppText(
          name,
          style: TextStyles.body1(context).copyWith(color: AppColor.white),
        ),
        if (showIdentityButton) ...[
          AppSpacing.sizedBoxMd,
          Container(
            padding: EdgeInsetsGeometry.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColor.primary, Colors.purpleAccent],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: AppText(
              'Show identity',
              style: TextStyles.caption(
                context,
              ).copyWith(color: AppColor.white),
            ),
          ),
        ],
      ],
    );
  }
}

class FrequencyLinkPainter extends CustomPainter {
  FrequencyLinkPainter({required this.progress}) : _rand = Random();

  final double progress;
  final Random _rand;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;

    // NUMBER OF BARS (Equalizer feel)
    const bands = 22; // Increase for more density
    final bandWidth = size.width / bands;

    for (int i = 0; i < bands; i++) {
      final x = i * bandWidth + bandWidth / 2;

      // Realistic randomized amplitude
      final randomAmp = (_rand.nextDouble() * .35 + .65);

      // Darker center, brighter outside
      final centerFactor = 1 - (pow((i - bands / 2).abs() / (bands / 2), 2));
      final amplitude =
          (sin(progress * 3.6 + i * .4) * .5 + 1) *
          size.height *
          0.25 *
          randomAmp *
          (0.4 + centerFactor * 0.6);

      // BAR SHAPE PATH
      final barPath = Path()
        ..moveTo(x, midY - amplitude)
        ..lineTo(x, midY + amplitude);

      // BACK GLOW
      final glowPaint = Paint()
        ..color = AppColor.primary.withValues(alpha:.25)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

      // INNER NEON SHADER
      final neonPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.purpleAccent.shade100,
            AppColor.primary,
            Colors.blueAccent.shade100,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..strokeWidth = 3.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // GLASSY WHITE HIGHLIGHT
      final highlight = Paint()
        ..color = Colors.white.withValues(alpha:.15)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // DRAW
      canvas.drawPath(barPath, glowPaint);
      canvas.drawPath(barPath, neonPaint);
      canvas.drawPath(barPath, highlight);
    }
  }

  @override
  bool shouldRepaint(covariant FrequencyLinkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class StarFieldPainter extends CustomPainter {
  final int starCount = 80;
  final math.Random random = math.Random();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha:0.4);

    for (int i = 0; i < starCount; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.2;

      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
