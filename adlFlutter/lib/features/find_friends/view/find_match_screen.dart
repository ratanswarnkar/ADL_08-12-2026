import 'dart:math' as math;

import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';

class FindFriendScreen extends StatefulWidget {
  const FindFriendScreen({super.key});

  @override
  State<FindFriendScreen> createState() => _FindFriendScreenState();
}

class _FindFriendScreenState extends State<FindFriendScreen>
    with TickerProviderStateMixin {
  late AnimationController _slidingController;
  late AnimationController _flipController;
  late Animation<double> _slideAnimation;
  int _selectedIndex = -1;
  bool _isFlipped = false;
  final int _totalCards = 8; // More cards for smooth sliding effect

  @override
  void initState() {
    super.initState();

    // Sliding animation controller - longer duration for smooth continuous sliding
    _slidingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    // Flip animation controller
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slidingController, curve: Curves.linear),
    );

    _startAnimation();
  }

  void _startAnimation() {
    // Start sliding animation - continuous linear movement
    _slidingController.repeat();

    // After 3.5 seconds, stop sliding and select center card
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        _slidingController.stop();
        // Find the card that's currently at center position
        _selectCenterCard();
      }
    });
  }

  void _selectCenterCard() {
    // Find the card closest to center based on current slide position
    final baseCardWidth = ScreenSize.width / 3.5;
    final cardSpacing = AppSpacing.md;
    final centerIndex = _totalCards ~/ 2;
    final centerX = ScreenSize.width / 2;
    final slideProgress = _slidingController.value;
    final slideOffset = -slideProgress * (baseCardWidth + cardSpacing) * 2;

    int closestIndex = centerIndex;
    double minDistance = double.infinity;

    // Find which card is closest to center
    for (int i = 0; i < _totalCards; i++) {
      final indexFromCenter = i - centerIndex;
      final baseOffset = indexFromCenter * (baseCardWidth + cardSpacing);
      final leftOffset = centerX + baseOffset + slideOffset - baseCardWidth / 2;
      final cardCenterX = leftOffset + baseCardWidth / 2;
      final distance = (cardCenterX - centerX).abs();

      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }

    // Select the closest card to center
    setState(() {
      _selectedIndex = closestIndex;
    });

    // Start flip animation after a brief delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _flipController.forward();
        setState(() {
          _isFlipped = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _slidingController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    return Scaffold(
      // extendBody: true,
      // extendBodyBehindAppBar: true,
      body: Container(
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: ScreenSize.height / 7,
          bottom: AppSpacing.bottomPad(context) + 10,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
            colors: [
              Colors.purpleAccent.withValues(alpha: .5),
              AppColor.primary.withValues(alpha: .3),
              Colors.purpleAccent.withValues(alpha: .1),
              AppColor.primary.withValues(alpha: 0),
              AppColor.primary.withValues(alpha: 0),
              AppColor.primary.withValues(alpha: 0),
            ],
          ),
        ),
        child: Column(
          children: [
            // Sliding cards
            if (_isFlipped) ...[
              AppText(
                'Match Successfully',
                style: TextStyles.heading2(context).copyWith(
                  color: AppColor.primary,
                  fontSize: AspectSize.scale(context, 24),
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.sizedBoxXs,
              AppText(
                '95% Match',
                style: TextStyles.heading4(context).copyWith(
                  color: Colors.grey.shade800,
                  // fontSize: AppFontSize.scale(context, 14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else
              AppText(
                'Finding your perfect match',
                style: TextStyles.body(context).copyWith(
                  color: Colors.grey.shade800,
                  fontSize: AspectSize.scale(context, 16),
                  fontWeight: FontWeight.w600,
                ),
              ),

            // AppSpacing.sizedBoxLg,
            Expanded(
              child: AnimatedBuilder(
                animation: Listenable.merge([_slideAnimation, _flipController]),
                builder: (context, child) {
                  final baseCardWidth = ScreenSize.width / 3.5;
                  final baseCardHeight = ScreenSize.width / 2.5;
                  final centerIndex = _totalCards ~/ 2;
                  final centerX = ScreenSize.width / 2;

                  // Calculate card spacing
                  final cardSpacing = AppSpacing.md;

                  // Calculate sliding offset - continuous left movement
                  final slideProgress = _slidingController.value;
                  final slideOffset = _isFlipped
                      ? 0.0
                      : -slideProgress * (baseCardWidth + cardSpacing) * 2;

                  return Center(
                    child: SizedBox(
                      height: baseCardHeight * 1.3, // Extra height for scaling
                      width: double.infinity,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: List.generate(_totalCards, (index) {
                          // Hide non-selected cards after flip
                          if (_isFlipped && index != _selectedIndex) {
                            return const SizedBox.shrink();
                          }

                          // Calculate position from center
                          final indexFromCenter = index - centerIndex;
                          final baseOffset =
                              indexFromCenter * (baseCardWidth + cardSpacing);

                          // Calculate final position
                          double leftOffset;
                          if (_isFlipped && index == _selectedIndex) {
                            leftOffset = centerX - (baseCardWidth * 1.2) / 2;
                          } else {
                            leftOffset =
                                centerX +
                                baseOffset +
                                slideOffset -
                                baseCardWidth / 2;
                          }

                          // Calculate scale and opacity based on distance from center
                          double scale = 1.0;
                          double opacity = 1.0;

                          if (!_isFlipped) {
                            final distanceFromCenter =
                                (leftOffset + baseCardWidth / 2 - centerX)
                                    .abs();
                            final maxDistance = ScreenSize.width / 2;
                            final normalizedDistance =
                                (distanceFromCenter / maxDistance).clamp(
                                  0.0,
                                  1.0,
                                );

                            // Center card is bigger (scale 1.2), side cards scale down
                            if (distanceFromCenter < baseCardWidth * 0.5) {
                              // Center card
                              scale = 1.2;
                              opacity = 1.0;
                            } else {
                              // Side cards scale down based on distance
                              scale =
                                  1.2 -
                                  (normalizedDistance *
                                      0.4); // Scale from 1.2 to 0.8
                              opacity =
                                  1.0 -
                                  (normalizedDistance *
                                      0.5); // Fade out cards far from center
                            }
                          } else if (index == _selectedIndex) {
                            scale = 1.2;
                            opacity = 1.0;
                          }

                          return AnimatedPositioned(
                            duration: _isFlipped
                                ? const Duration(milliseconds: 500)
                                : Duration.zero,
                            curve: Curves.easeInOut,
                            left: leftOffset,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: opacity.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: _isFlipped ? scale * 1.6 : scale,
                                child: SizedBox(
                                  width: baseCardWidth,
                                  height: baseCardHeight,
                                  child: _buildCard(index),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  );
                },
              ),
            ),

            // "Finding your perfect match" text

            // Cancel button
            if (!_isFlipped) ...[
              AppButton(
                width: ScreenSize.width / 1.3,
                text: 'Cancel',
                onPressed: () => Navigator.of(context).pop(),
                textColor: Colors.grey.shade800,
                color: Colors.grey.shade300,
                borderRadius: 50,
                isEnabled: true,
              ),
            ] else ...[
              AppButton(
                width: ScreenSize.width / 1.3,
                text: 'Done',
                onPressed: () => context.pop(),
                borderRadius: 50,
                // height: 50,
                isEnabled: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard(int index) {
    final isSelected = index == _selectedIndex;

    // Hide non-selected cards after flip
    if (_isFlipped && !isSelected) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _flipController,
      builder: (context, child) {
        if (isSelected && _flipController.value > 0) {
          // Flip animation
          final flipProgress = _flipController.value;
          final angle = flipProgress * math.pi;

          // Calculate opacity for smooth transition
          final frontOpacity = flipProgress < 0.5
              ? 1.0 - (flipProgress * 2)
              : 0.0;
          final backOpacity = flipProgress > 0.5
              ? (flipProgress - 0.5) * 2
              : 0.0;

          return Stack(
            alignment: Alignment.center,
            children: [
              // Front side (question card)
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                child: Opacity(
                  opacity: frontOpacity,
                  child: Transform.scale(
                    scale: 1.0,
                    child: _buildQuestionCard(index),
                  ),
                ),
              ),
              // Back side (profile card) - flipped 180 degrees initially
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle + math.pi),
                child: Opacity(
                  opacity: backOpacity,
                  child: Transform.scale(
                    scale: 1.0,
                    alignment: AlignmentGeometry.center,
                    child: _buildProfileCard(index),
                  ),
                ),
              ),
            ],
          );
        }
        return _buildQuestionCard(index);
      },
    );
  }

  Widget _buildQuestionCard(int index) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColor.white.withValues(alpha: 0.9),
          width: 2,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColor.primary.withValues(alpha: 0.85),
            AppColor.primary.withValues(alpha: 0.65),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withValues(alpha: 0.2),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Pattern overlay
          Positioned.fill(
            child: CustomPaint(painter: _DiamondPatternPainter()),
          ),
          // Question mark
          Center(
            child: AppText(
              '?',
              style: TextStyles.heading1(context).copyWith(
                color: AppColor.white,
                fontSize: AspectSize.scale(context, 70),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Star decorations
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.sm,
            child: Icon(
              CupertinoIcons.star_fill,
              color: AppColor.white.withValues(alpha: 0.9),
              size: 24,
            ),
          ),
          Positioned(
            bottom: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Icon(
              CupertinoIcons.star_fill,
              color: AppColor.white.withValues(alpha: 0.9),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(int index) {
    // Sample profile data - you can replace with actual data
    final matchPercentage = 95;
    final profileImageUrl = 'https://randomuser.me/api/portraits/women/19.jpg';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        image: DecorationImage(
          image: AssetImage(Assets.assets.images.bgProfileCard.path),
          fit: BoxFit.contain,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withValues(alpha: 0.2),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 0),
          ),
        ],
        // color: Colors.red
      ),
      alignment: AlignmentGeometry.center,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Profile picture
            Container(
              width: ScreenSize.width / 7,
              height: ScreenSize.width / 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(image: NetworkImage(profileImageUrl)),
                shape: BoxShape.rectangle,
                border: Border.all(color: AppColor.white, width: 1.5),
              ),
            ),
            AppSpacing.sizedBoxSm,
            // Match percentage
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                  '$matchPercentage%',
                  style: TextStyles.body(context).copyWith(
                    color: Colors.black,
                    fontSize: AspectSize.scale(context, 8),
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                AppSpacing.sizedBoxXs,
                Container(
                  padding: EdgeInsetsGeometry.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.pinkAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: AlignmentGeometry.center,
                  child: AppText(
                    'Male',
                    style: TextStyles.caption2(context).copyWith(
                      color: AppColor.white,
                      fontSize: AspectSize.scale(context, 7),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              'Rachita',
              style: TextStyles.body(context).copyWith(
                color: Colors.black,
                fontSize: AspectSize.scale(context, 8),
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Pattern painter for the diamond/checkered pattern
class _DiamondPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColor.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final spacing = 15.0;
    final halfSpacing = spacing / 2;

    // Draw diagonal lines
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(i + halfSpacing, 0),
        Offset(i + halfSpacing + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
