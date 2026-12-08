import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/voice_party/models/gift_received.dart';
import 'package:grandMastii/features/voice_party/providers/gift_effect_preference_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/speed_mode_preference_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnimatedGiftBanner extends ConsumerWidget {
  const AnimatedGiftBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if gift effects are enabled locally and speed mode is off
    final giftEffectEnabled = ref.watch(giftEffectPreferenceProvider);
    final speedModeEnabled = ref.watch(speedModePreferenceProvider);
    if (!giftEffectEnabled || speedModeEnabled) {
      return const SizedBox.shrink();
    }

    final roomSocketState = ref.watch(roomSocketProvider);
    final activeGifts = roomSocketState.activeGifts;

    if (activeGifts.isEmpty) {
      return const SizedBox.shrink();
    }

    // Show the most recent gift
    final latestGift = activeGifts.last;

    return Positioned(
      top: 100,
      left: 16,
      right: 16,
      child: _GiftBannerCard(gift: latestGift),
    );
  }
}

class _GiftBannerCard extends StatefulWidget {
  final GiftReceived gift;

  const _GiftBannerCard({required this.gift});

  @override
  State<_GiftBannerCard> createState() => _GiftBannerCardState();
}

class _GiftBannerCardState extends State<_GiftBannerCard>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _sparkleController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _sparkleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    // Main animation controller (entrance + exit)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Pulse animation for continuous effect
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Sparkle animation for gift icon
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Entrance animations
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.1,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 0.4,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.1,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 0.6,
      ),
    ]).animate(_mainController);

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _mainController, curve: Curves.easeOut));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(
          CurvedAnimation(parent: _mainController, curve: Curves.easeOutCubic),
        );

    // Pulse animation
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Sparkle rotation
    _sparkleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sparkleController, curve: Curves.linear),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start entrance animation
    _mainController.forward();

    // Auto-dismiss after duration
    Future.delayed(widget.gift.duration, () {
      if (mounted) {
        _mainController.reverse().then((_) {
          // Animation completed, widget will be removed by parent
        });
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Transform.rotate(
                  angle: _rotationAnimation.value,
                  child: _buildBannerContent(context),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBannerContent(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.amber.shade400.withValues(alpha: 0.95),
            Colors.orange.shade400.withValues(alpha: 0.95),
            Colors.pink.shade300.withValues(alpha: 0.95),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Sender avatar
          _buildAvatar(
            widget.gift.senderData.avatarUrl ?? '',
            widget.gift.senderData.name,
            isSender: true,
          ),

          // Center section with gift and info
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Gift animation with enhanced effects
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Animated arrow behind gift
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(_pulseAnimation.value * 8 - 4, 0),
                          child: Icon(
                            Icons.arrow_forward,
                            color: Colors.white.withValues(alpha: 0.6),
                            size: 25,
                          ),
                        );
                      },
                    ),
                    // Gift animation
                    AnimatedBuilder(
                      animation: _sparkleController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 + (_sparkleAnimation.value * 0.15),
                          child: Transform.rotate(
                            angle: _sparkleAnimation.value * 0.3,
                            child: Container(
                              width: 85,
                              height: 85,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.4),
                                    Colors.transparent,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.amber.withValues(alpha: 0.7),
                                    blurRadius: 25,
                                    spreadRadius: 4,
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    blurRadius: 20,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                              child: CachedImage(
                                imageUrl: widget.gift.gift.animation,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Lucky Gift badge
                if (widget.gift.isLucky)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withValues(alpha: 0.6),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: AppText(
                        'Lucky Gift!',
                        style: TextStyles.caption2(context).copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                // Gift name
                AppText(
                  widget.gift.gift.name,
                  style: TextStyles.body1(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.6),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Diamond value with animation
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_pulseAnimation.value * 0.15 - 0.075),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            Graphics.diamondIcon,
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 4),
                          AppText(
                            '${widget.gift.diamonds}',
                            style: TextStyles.body1(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  offset: const Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Receiver avatar
          _buildAvatar(
            widget.gift.receiverData.avatarUrl ?? '',
            widget.gift.receiverData.name,
            isSender: false,
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String avatarUrl, String name, {required bool isSender}) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_pulseAnimation.value * 0.05 - 0.025),
          child: Column(
            children: [
              // Avatar with glow effect
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.6),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: CachedImage(imageUrl: avatarUrl, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 6),
              // Name badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.95),
                      Colors.white.withValues(alpha: 0.9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: AppText(
                  name,
                  style: TextStyles.caption(context).copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
