import 'package:grandMastii/core/utils/app_sizing.dart';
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

class CompactGiftBanner extends ConsumerWidget {
  const CompactGiftBanner({super.key});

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
      top: ScreenSize.height/10,
      left: 10,
      right: 10,
      child: _CompactGiftBannerCard(gift: latestGift),
    );
  }
}

class _CompactGiftBannerCard extends StatefulWidget {
  final GiftReceived gift;
  
  const _CompactGiftBannerCard({required this.gift});

  @override
  State<_CompactGiftBannerCard> createState() => _CompactGiftBannerCardState();
}

class _CompactGiftBannerCardState extends State<_CompactGiftBannerCard>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _slideController;
  
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideInAnimation;
  late Animation<Offset> _slideOutAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _giftScaleAnimation;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    
    // Main animation controller (entrance + exit)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    // Pulse animation for continuous effect
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    
    // Slide animation for gift
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    // Entrance animations
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.05).chain(
          CurveTween(curve: Curves.elasticOut),
        ),
        weight: 0.5,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.05, end: 1.0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 0.5,
      ),
    ]).animate(_mainController);

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeOut,
    ));

    // Slide in animation (from left)
    _slideInAnimation = Tween<Offset>(
      begin: const Offset(-0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
    ));

    // Slide out animation (to right)
    _slideOutAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.0, 0),
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeInCubic),
    ));

    // Pulse animation
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Gift scale animation
    _giftScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    // Start entrance animation
    _mainController.forward();

    // Auto-dismiss after duration
    Future.delayed(widget.gift.duration, () {
      if (mounted) {
        setState(() {
          _isExiting = true;
        });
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
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use slide out animation when exiting, slide in when entering
    final slideAnimation = _isExiting ? _slideOutAnimation : _slideInAnimation;

    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              // Stop pulsing when exiting
              if (_isExiting) {
                return _buildBannerContent(context);
              }
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: _buildBannerContent(context),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBannerContent(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade400.withValues(alpha: 0.95),
            Colors.blue.shade400.withValues(alpha:0.95),
            Colors.cyan.shade300.withValues(alpha:0.95),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha:0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha:0.3),
            blurRadius: 15,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha:0.3),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sender avatar
          _buildAvatar(
            widget.gift.senderData.avatarUrl ?? '',
            widget.gift.senderData.name,
            isSender: true,
          ),
          
          // Gift image and info section
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gift animation
                AnimatedBuilder(
                  animation: _slideController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _giftScaleAnimation.value,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha:0.4),
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha:0.6),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: CachedImage(
                          imageUrl: widget.gift.gift.animation,
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                // Gift name and diamonds
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Lucky Gift badge
                      if (widget.gift.isLucky)
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withValues(alpha: 0.5),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: AppText(
                            'Lucky Gift!',
                            style: TextStyles.caption2(context).copyWith(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      // Gift name
                      AppText(
                        widget.gift.gift.name,
                        style: TextStyles.body1(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha:0.5),
                              offset: const Offset(0, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Diamond value
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            Graphics.diamondIcon,
                            width: 16,
                            height: 16,
                          ),
                          const SizedBox(width: 4),
                          AppText(
                            '${widget.gift.diamonds}',
                            style: TextStyles.body1(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha:0.5),
                                  offset: const Offset(0, 1),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
    final avtarSize= AspectSize.scale(context, 50);
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar with glow effect
            Container(
              width: avtarSize,
              height: avtarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha:0.5),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha:0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: CachedImage(
                  imageUrl: avatarUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 6),
            // Name badge
            Container(
              width: avtarSize,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha:0.9),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha:0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: AppText(
                name,
                style: TextStyles.caption2(context).copyWith(
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }
}
