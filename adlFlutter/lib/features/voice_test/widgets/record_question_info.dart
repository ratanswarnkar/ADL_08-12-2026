import 'dart:math';
import 'dart:ui';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RecordQuestionInfo extends StatelessWidget {
  const RecordQuestionInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColor.bottomNavDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: AppBarBackButton(
          btnColor: AppColor.white,
          btnBgColor: Colors.black.withValues(alpha: .2),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: const CosmicGradientBg()),
          const GlassOverlay(),
          const StarField(),
          Center(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.lg * 4,
                bottom: AppSpacing.bottomPad(context),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularEqualizer(
                        isActive: true,
                        color: AppColor.primary,
                        size: ScreenSize.width / 2.4,
                      ),
                      glassMicIcon(context),
                    ],
                  ),
                  Spacer(),
                  AppText(
                    'Record your question to unlock the chat, make a match and you will get new friends!',
                    textAlign: TextAlign.center,
                    color: AppColor.white.withValues(alpha: .8),
                    style: TextStyles.body(context),
                  ),
                  AppSpacing.sizedBoxLg,
                  AppButton(
                    text: 'Record my question',
                    isEnabled: true,
                    onPressed: () {
                      context.pop();
                      context.push(RoutePath.voiceTestScreen);
                    },
                  ),
                  AppSpacing.sizedBoxMd,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CosmicGradientBg extends StatelessWidget {
  const CosmicGradientBg({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.2,
          colors: [Color(0xFF0B1026), Color(0xFF050814)],
        ),
      ),
    );
  }
}

class StarField extends StatelessWidget {
  const StarField({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: MediaQuery.of(context).size,
        painter: _StarPainter(),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Random _random = Random(42);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha:.15);

    for (int i = 0; i < 120; i++) {
      final dx = _random.nextDouble() * size.width;
      final dy = _random.nextDouble() * size.height;
      final radius = _random.nextDouble() * 1.5 + 0.3;

      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class GlassOverlay extends StatelessWidget {
  const GlassOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
      child: Container(color: Colors.white.withValues(alpha:0.02)),
    );
  }
}

Widget glassMicIcon(BuildContext context) {
  return Container(
    padding:  EdgeInsets.all(AspectSize.scale(context, 8)),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [Colors.white.withValues(alpha:.25), Colors.white.withValues(alpha:.05)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(color: Colors.white.withValues(alpha:.2)),
    ),
    child: Icon(
      Icons.mic,
      color: Colors.white.withValues(alpha:.5),
      size: AspectSize.scale(context, 90),
    ),
  );
}

class CircularEqualizer extends StatefulWidget {
  final bool isActive;
  final double size;
  final Color color;

  const CircularEqualizer({
    super.key,
    required this.isActive,
    this.size = 120,
    this.color = Colors.green,
  });

  @override
  State<CircularEqualizer> createState() => _CircularEqualizerState();
}

class _CircularEqualizerState extends State<CircularEqualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final int barCount = 32;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _EqualizerPainter(
              progress: _controller.value,
              barCount: barCount,
              isActive: widget.isActive,
              color: widget.color,
              random: _random,
            ),
          );
        },
      ),
    );
  }
}

class _EqualizerPainter extends CustomPainter {
  final double progress;
  final int barCount;
  final bool isActive;
  final Color color;
  final Random random;

  _EqualizerPainter({
    required this.progress,
    required this.barCount,
    required this.isActive,
    required this.color,
    required this.random,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2.8;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < barCount; i++) {
      final angle = (2 * pi / barCount) * i;

      final barHeight = isActive ? random.nextDouble() * 20 + 6 : 4;

      final start = Offset(
        center.dx + cos(angle) * baseRadius,
        center.dy + sin(angle) * baseRadius,
      );

      final end = Offset(
        center.dx + cos(angle) * (baseRadius + barHeight),
        center.dy + sin(angle) * (baseRadius + barHeight),
      );

      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
