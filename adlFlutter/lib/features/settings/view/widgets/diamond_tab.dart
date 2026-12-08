import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/settings/view/widgets/diamond_exchange_sheet.dart';
import 'package:grandMastii/features/settings/view/widgets/wallet_banner_slider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/color_const.dart';

import '../../../../shared/widgets/app_button.dart';

class DiamondTabContent extends ConsumerStatefulWidget {
  final bool shouldShowLvlCard;
  const DiamondTabContent({super.key, this.shouldShowLvlCard = true});

  @override
  ConsumerState<DiamondTabContent> createState() => _DiamondTabContentState();
}

class _DiamondTabContentState extends ConsumerState<DiamondTabContent> {
  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final diamonds = wallet?.gold ?? 0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: AlignmentGeometry.bottomCenter,
          colors: !widget.shouldShowLvlCard
              ? [AppColor.white, AppColor.white]
              : [Color(0xfffff3c4), Color(0xffffffff), Color(0xffffffff)],
          stops: widget.shouldShowLvlCard ? [0.0, 0.28, 1.0] : null,
        ),
      ),
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.shouldShowLvlCard)
                  Container(
                    height: ScreenSize.height * 0.13,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: Offset(2, 5),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipPath(
                          clipper: _SpeechBubbleClipper(),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xfff97316),
                                  Color(0xffffb347),
                                  Color(0xffffcc33),
                                  // Colors.purple.withValues(alpha: 3),
                                  // AppColor.primary.withValues(alpha: 1.2),
                                ],
                              ),
                            ),
                            padding: EdgeInsetsGeometry.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,

                                  children: [
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            Image.asset(
                                              Graphics.goldCoinIcon,
                                              scale: 16,
                                            ),
                                            AppSpacing.sizedBoxSm,
                                            AppText(
                                              'balance :',
                                              style: TextStyles.body(context)
                                                  .copyWith(
                                                    color: AppColor.white,
                                                    height: 0,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        AppText(
                                          '$diamonds',
                                          style: TextStyles.heading1(context)
                                              .copyWith(
                                                color: AppColor.white,
                                                height: 0,
                                              ),
                                        ),
                                      ],
                                    ),
                                    AppButton(
                                      isEnabled: true,
                                      gradientColors: [
                                        Color(
                                          0xfff97316,
                                        ).withValues(alpha: 0.9),
                                        Color(
                                          0xffffb347,
                                        ).withValues(alpha: 0.9),
                                        Color(0xffffcc33),
                                        // Colors.purple.shade100,
                                        // AppColor.primary.withValues(alpha: 0.8),
                                      ],
                                      text: 'Diamond Record',

                                      textColor: Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fSize: 8,
                                      height: 24,
                                      width: 100,
                                      shadowAllowed: true,
                                      border: Border.all(color: Colors.white54),
                                    ),
                                  ],
                                ),

                                AppSpacing.sizedBoxSm,
                              ],
                            ),
                          ),
                        ),

                        Positioned.fill(
                          child: CustomPaint(
                            painter: _SpeechBubbleBorderPainter(),
                            child: Container(),
                          ),
                        ),
                      ],
                    ),
                  ),
                AppSpacing.sizedBoxMd,
                WalletBannerSlider(),
                AppSpacing.sizedBoxLg,
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => DiamondExchangeSheet(),
                      );
                    },
                    icon: Icon(Icons.swap_horiz, color: AppColor.white),
                    label: AppText(
                      'Exchange coin',
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      // Color(0xfff97316),
                      // Color(0xffffb347),
                      // Color(0xffffcc33),
                      backgroundColor: Color(0xffffb347),
                      padding: EdgeInsetsGeometry.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                AppSpacing.sizedBoxSm,
                AppText(
                  'Exchange diamonds for gold',
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.grey.shade600),
                ),
                SizedBox(height: AppSpacing.bottomPad(context) * 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeechBubbleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final topLeftRadius = 16.0;
    final topRightRadius = 16.0;
    final bottomRadius = 0.0;
    final tailWidth = 20.0;
    final tailHeight = 12.0;

    path.moveTo(topLeftRadius, 0);

    path.lineTo(size.width - topRightRadius, 0);

    path.quadraticBezierTo(size.width, 0, size.width, topRightRadius);

    path.lineTo(size.width, size.height - tailHeight - bottomRadius);

    path.quadraticBezierTo(
      size.width,
      size.height - tailHeight,
      size.width - bottomRadius,
      size.height - tailHeight,
    );

    path.lineTo(size.width / 2 + tailWidth / 2, size.height - tailHeight);

    // Curved tail with 5px radius
    path.quadraticBezierTo(
      size.width / 2 + tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 + 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width / 2 - 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight,
    );

    path.lineTo(bottomRadius, size.height - tailHeight);

    path.quadraticBezierTo(
      0,
      size.height - tailHeight,
      0,
      size.height - tailHeight - bottomRadius,
    );

    path.lineTo(0, topLeftRadius);

    path.quadraticBezierTo(0, 0, topLeftRadius, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _SpeechBubbleBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final topLeftRadius = 16.0;
    final topRightRadius = 16.0;
    final bottomRadius = 0.0;
    final tailWidth = 20.0;
    final tailHeight = 12.0;

    // Full border path matching the clipper with proper radius
    path.moveTo(topLeftRadius, 0);
    path.lineTo(size.width - topRightRadius, 0);

    // Top-right rounded corner
    path.quadraticBezierTo(size.width, 0, size.width, topRightRadius);

    // Right edge
    path.lineTo(size.width, size.height - tailHeight - bottomRadius);

    // Bottom-right corner
    path.quadraticBezierTo(
      size.width,
      size.height - tailHeight,
      size.width - bottomRadius,
      size.height - tailHeight,
    );

    // Bottom edge (left side of tail)
    path.lineTo(size.width / 2 + tailWidth / 2, size.height - tailHeight);

    // Curved tail with 5px radius
    path.quadraticBezierTo(
      size.width / 2 + tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 + 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width / 2 - 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight,
    );

    // Bottom edge (right side of tail)
    path.lineTo(bottomRadius, size.height - tailHeight);

    // Bottom-left corner
    path.quadraticBezierTo(
      0,
      size.height - tailHeight,
      0,
      size.height - tailHeight - bottomRadius,
    );

    // Left edge
    path.lineTo(0, topLeftRadius);

    // Top-left rounded corner
    path.quadraticBezierTo(0, 0, topLeftRadius, 0);

    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
