import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/vip/providers/vip_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Data for the user who joined - from roomnewuser:join event or self-join
class UserJoinAnimationData {
  final int userId;
  final String name;
  final String? avatarUrl;
  final int vipLevelId;
  final String? entryEffectUrl;

  const UserJoinAnimationData({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.vipLevelId = 0,
    this.entryEffectUrl,
  });
}

class UserJoinAnimation extends ConsumerStatefulWidget {
  final UserJoinAnimationData? joinData;

  const UserJoinAnimation({super.key, this.joinData});

  @override
  ConsumerState<UserJoinAnimation> createState() => _UserJoinAnimationState();
}

class _UserJoinAnimationState extends ConsumerState<UserJoinAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5500), // 👈 pehle 4000 tha
    );

    /// 🔥 Slide Animation (Right ➜ Center ➜ Left)
    _slideAnimation = TweenSequence<Offset>([
      // Right ➜ Center (slow entry)
      TweenSequenceItem(
        tween: Tween(
          begin: const Offset(1.5, 0),
          end: const Offset(0, 0),
        ).chain(CurveTween(curve: Curves.easeOutCubic)), // smoother
        weight: 30,
      ),

      // 🔥 Center pe zyada rukna
      TweenSequenceItem(
        tween: ConstantTween(const Offset(0, 0)),
        weight: 40, // 👈 pehle 30 tha (ab zyada hold)
      ),

      // Center ➜ Left (slow exit)
      TweenSequenceItem(
        tween: Tween(
          begin: const Offset(0, 0),
          end: const Offset(-1.5, 0),
        ).chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 30,
      ),
    ]).animate(_controller);

    /// 🔥 Scale Animation (thoda bada feel)
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.8,
          end: 1.1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.1), // center pe bada rahe
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.1,
          end: 0.9,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
    ]).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Join animation always shows - it's a one-time entry effect, not affected by speed mode
    // (speed mode only hides gift/effect spam)

    final data = widget.joinData;
    final name = data?.name ?? 'User';
    final avatarUrl = data?.avatarUrl ?? kPresetAvatars[0];
    final vipLevelId = data?.vipLevelId ?? 0;

    // VIP entry effect from API config, else fallback to local asset background
    final vipEffectUrl = vipLevelId > 0
        ? ref.read(vipProvider).getVIPEntryEffectImage(vipLevelId)
        : null;
    final effectUrl = (vipEffectUrl != null && vipEffectUrl.trim().isNotEmpty)
        ? vipEffectUrl
        : null;
    final isNetworkEffectUrl =
        effectUrl != null &&
        (effectUrl.startsWith('http://') || effectUrl.startsWith('https://'));

    final cardWidth = ScreenSize.width * 0.58;
    final cardHeight = ScreenSize.height * 0.13;
    final avatarSize = (cardWidth * 0.2).clamp(26.0, 38.0);
    return Positioned.fill(
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Center(
            child: Container(
              // padding: EdgeInsets.only(top: 10),
              width: cardWidth * 1.8, // 👈 size bada kiya
              height: cardHeight * 0.5,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isNetworkEffectUrl)
                    CachedImage(imageUrl: effectUrl, fit: BoxFit.contain)
                  else
                    Image.asset(
                      Assets.assets.images.room.entryEffect.path,
                      fit: BoxFit.contain,
                    ),

                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          margin: EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.6),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.4),
                                blurRadius: 4,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: CachedImage(
                              imageUrl: avatarUrl,
                              width: avatarSize * 0.6,
                              height: avatarSize * 0.6,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        AppSpacing.sizedBoxXs,
                        AppText(
                          name,
                          style: TextStyles.caption2(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.bold,
                            fontSize: (avatarSize * 0.45).clamp(9.0, 12.0),
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                offset: const Offset(0, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        AppSpacing.sizedBoxXs,
                        AppText(
                          Label.userEnteredRoomText,
                          style: TextStyles.caption2(context).copyWith(
                            color: AppColor.white.withValues(alpha: 0.95),
                            fontWeight: FontWeight.w600,
                            fontSize: (avatarSize * 0.35).clamp(7.0, 10.0),
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                offset: const Offset(0, 1),
                                blurRadius: 1,
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
