
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_text.dart';
import '../../routes/route_config.dart';
import '../../utils/app_spacing.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color_const.dart';
import '../conversation_update_banner_provider.dart';

/// A banner widget that displays when conversation is updated
/// Shows for 5 seconds and then automatically disappears
class ConversationUpdateBanner extends ConsumerStatefulWidget {
  const ConversationUpdateBanner({super.key});

  @override
  ConsumerState<ConversationUpdateBanner> createState() =>
      _ConversationUpdateBannerState();
}

class _ConversationUpdateBannerState
    extends ConsumerState<ConversationUpdateBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerState = ref.watch(conversationUpdateBannerProvider);

    // Listen to banner state changes and animate
    ref.listen<ConversationUpdateBannerState>(
      conversationUpdateBannerProvider,
          (previous, next) {
        if (next.isVisible) {
          _animationController.forward();
        } else {
          _animationController.reverse();
        }
      },
    );

    // Initial state
    if (bannerState.isVisible && !_animationController.isAnimating) {
      _animationController.value = 1.0;
    } else if (!bannerState.isVisible && !_animationController.isAnimating) {
      _animationController.value = 0.0;
    }

    // Only show if visible or animating out
    if (!bannerState.isVisible && _animationController.value == 0.0) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SlideTransition(
        position: _slideAnimation,
        child: _ConversationUpdateBannerContent(
          bannerState: bannerState,
          ref: ref,
        ),
      ),
    );
  }
}

class _ConversationUpdateBannerContent extends StatelessWidget {
  final ConversationUpdateBannerState bannerState;
  final WidgetRef ref;

  const _ConversationUpdateBannerContent({
    required this.bannerState,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: GestureDetector(
        onTap: () {
          // Navigate to chat detail screen if we have conversationId and senderName
          // Notice chats (isReadonly): otherUserId can be null, use 0
          if (bannerState.conversationId != null && bannerState.senderName != null) {
            final router = ref.read(appRouterProvider);
            router.push(
              '/chat-detail',
              extra: {
                'conversationId': bannerState.conversationId!,
                'otherUserId': bannerState.otherUserId ?? 0,
                'contactName': bannerState.senderName!,
                'contactAvatarUrl': bannerState.contactAvatarUrl,
                'isReadonly': bannerState.isReadonly,
              },
            );

            // Hide the banner after navigation
            ref.read(conversationUpdateBannerProvider.notifier).hideBanner();
          }
        },
        child: Material(
          elevation: 0,
          // color: Colors.blue.shade600,
          color: Colors.transparent,
          child: Container(
            margin: EdgeInsetsGeometry.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.sm,
            ),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 1),
                  color: Colors.black.withValues(alpha: .5),
                  spreadRadius: .5,
                  blurRadius: 5,
                ),
              ],
              borderRadius: BorderRadiusGeometry.circular(15),
              color: AppColor.primary,
              border: Border.all(color: AppColor.white, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: AspectSize.scale(context, 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        'You have a new message',
                        style: TextStyles.viewAllBtn(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AppSpacing.sizedBoxXs,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            '${bannerState.senderName}:',
                            style: TextStyles.viewAllBtn(context).copyWith(
                                color: Colors.white.withValues(alpha: 1),
                                fontWeight: FontWeight.bold
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AppSpacing.sizedBoxXs,
                          Expanded(
                            child: AppText(
                              '${bannerState.messageContent}',
                              style: TextStyles.viewAllBtn(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.normal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_outlined,
                    color: AppColor.primary,
                    size: AspectSize.scale(context, 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
