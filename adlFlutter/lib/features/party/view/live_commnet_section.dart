import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/vip/providers/vip_provider.dart';
import 'package:grandMastii/features/party/providers/live_chat_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';

import '../models/live_chat_responce.dart';

class LiveCommentSection extends ConsumerStatefulWidget {
  const LiveCommentSection({super.key});

  @override
  ConsumerState<LiveCommentSection> createState() => _LiveCommentSectionState();
}

class _LiveCommentSectionState extends ConsumerState<LiveCommentSection> {
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatMessages = ref.watch(liveChatProvider);
    final currentUserId = ref.read(localUserProvider).value?.id.toString();

    if (chatMessages.length > _lastMessageCount) {
      _lastMessageCount = chatMessages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToBottom();
      });
    }

    return Container(
      decoration: BoxDecoration(
        // color: AppColor.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              itemCount: chatMessages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeMessage(context),
                      AppSpacing.sizedBoxMd,
                    ],
                  );
                }

                final message = chatMessages[index - 1];
                final isCurrentUser = message.userId == currentUserId;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _buildChatMessage(
                    context,
                    message: message,
                    isCurrentUser: isCurrentUser,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeMessage(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppText(
        "Welcome to Live Stream! Please follow community guidelines. 👋",
        style: TextStyles.caption(
          context,
        ).copyWith(color: Colors.amber.shade300, fontSize: 11),
      ),
    );
  }

  Widget _buildChatMessage(
    BuildContext context, {
    required LiveChatMessage message,
    required bool isCurrentUser,
  }) {
    // Check if it's a gift message
    final bool isGift = message.type == 'gift';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // User Avatar
        CachedCircleAvatar(
          imageUrl: message.userImage ?? kPresetAvatars[0],
          radius: AspectSize.scale(context, 14),
        ),
        AppSpacing.sizedBoxMd,

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Name
              AppText(
                message.userName,
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.white.withValues(alpha: 0.7),
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
              AppSpacing.sizedBoxXs,

              // Bubble Content
              isGift
                  ? _buildGiftBubble(context, message)
                  : _buildTextBubble(context, message, isCurrentUser),
            ],
          ),
        ),
      ],
    );
  }

  // --- Normal Text Message Bubble ---
  Widget _buildTextBubble(
    BuildContext context,
    LiveChatMessage message,
    bool isCurrentUser,
  ) {
    final effectiveVipLevelId = _getVipLevelIdForLiveChat(
      int.tryParse(message.userId) ?? 0,
      isCurrentUser,
    );

    final vipBubbleUrl = effectiveVipLevelId > 0
        ? ref.read(vipProvider).getVIPBubbleImage(effectiveVipLevelId)
        : null;

    final hasVipBubble = vipBubbleUrl != null && vipBubbleUrl.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: hasVipBubble ? null : Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        image: hasVipBubble
            ? DecorationImage(
                image: CachedNetworkImageProvider(vipBubbleUrl),
                fit: BoxFit.fill,
              )
            : null,
      ),
      child: AppText(
        message.message,
        style: TextStyles.caption(
          context,
        ).copyWith(color: AppColor.white, fontSize: 12.5),
      ),
    );
  }

  // --- 🔥 Gift Message Bubble (Voice Party Style) ---
  Widget _buildGiftBubble(BuildContext context, LiveChatMessage message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        // Pinkish/Gold gradient for gifts like Voice Party
        gradient: LinearGradient(
          colors: [
            Colors.purple.withValues(alpha: 0.5),
            Colors.orange.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orangeAccent.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            "Sent ",
            style: TextStyles.caption(
              context,
            ).copyWith(color: Colors.white70, fontSize: 12),
          ),
          AppText(
            message
                .message, // This usually contains "Gift Name x Count" from backend
            style: TextStyles.caption(context).copyWith(
              color: Colors.yellowAccent,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 5),
          // Gift Icon (If your model has giftImage, use it, else show a default icon)
          const Icon(Icons.card_giftcard, color: Colors.orangeAccent, size: 16),
        ],
      ),
    );
  }

  int _getVipLevelIdForLiveChat(int userId, bool isCurrentUser) {
    if (isCurrentUser) {
      return ref.read(localUserProvider).value?.vipLevelId ?? 0;
    }
    final profileAsync = ref.watch(visitedUserProfileProvider(userId));
    return profileAsync.whenOrNull(data: (v) => v?.vipLevelId) ?? 0;
  }
}
