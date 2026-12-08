import 'package:cached_network_image/cached_network_image.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';
import 'package:grandMastii/features/chat/models/message_delivery_state.dart';
import 'package:grandMastii/features/chat/models/message_type.dart';
import 'package:grandMastii/features/chat/providers/chat_provider.dart';
import 'package:grandMastii/features/chat/providers/conversations_provider.dart';
import 'package:grandMastii/features/chat/utils/conversation_utils.dart';
import 'package:grandMastii/features/profile/models/follower_user.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/app_labels.dart';

class ShareToFriendPopup extends ConsumerStatefulWidget {
  const ShareToFriendPopup({
    super.key,
    required this.friend,
    required this.room,
    required this.hostMember,
    required this.currentUserId,
    required this.onSent,
  });

  final FollowerUser friend;
  final Room room;
  final RoomMember hostMember;
  final int currentUserId;
  final VoidCallback onSent;

  @override
  ConsumerState<ShareToFriendPopup> createState() => _ShareToFriendPopupState();
}

class _ShareToFriendPopupState extends ConsumerState<ShareToFriendPopup> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  static const _defaultMessage = "This room is very interesting, come here";

  @override
  void initState() {
    super.initState();
    _messageController.text = _defaultMessage;
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playStoreUrl = ref.watch(playStoreUrlProvider);
    final url = playStoreUrl.isNotEmpty
        ? playStoreUrl
        : "https://play.google.com/store/apps/details?id=com.fc.adlVoiceChat&hl=en_IN";
    final roomName = widget.room.title.isNotEmpty
        ? widget.room.title
        : 'Amazing Voice Party';
    final roomCode = widget.room.roomCode;
    final hostName = widget.hostMember.name;
    final shareContent =
        '🎉 Join this amazing voice party on ${Label.appName}\n\n🏠 Room: $roomName\n🔑 Code: $roomCode\n👑 Hosted by: $hostName\n\nThe vibes are incredible! Join us for epic conversations.\n\nDownload ${Label.appName}: $url';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: EdgeInsets.all(AppSpacing.md),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                'Share to: ${widget.friend.name}',
                style: TextStyles.heading4(
                  context,
                ).copyWith(fontWeight: FontWeight.w600, color: Colors.black),
              ),
              AppSpacing.sizedBoxMd,
              Container(
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child:
                          widget.room.roomAvatarImg != null &&
                              widget.room.roomAvatarImg!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: widget.room.roomAvatarImg!,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                width: 70,
                                height: 70,
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Icons.mic,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                width: 70,
                                height: 70,
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Icons.mic,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                            )
                          : Container(
                              width: 70,
                              height: 70,
                              color: AppColor.primary.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.mic,
                                color: AppColor.primary,
                                size: 32,
                              ),
                            ),
                    ),
                    AppSpacing.sizedBoxMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            roomName,
                            style: TextStyles.body(context).copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AppSpacing.sizedBoxXs,
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.gold.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: AppText(
                              'Voice chat room',
                              style: TextStyles.caption(context).copyWith(
                                color: AppColor.gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          AppSpacing.sizedBoxXs,
                          AppText(
                            'ID: ${widget.room.id}',
                            style: TextStyles.caption(
                              context,
                            ).copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxMd,
              TextField(
                controller: _messageController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add a message...',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.all(AppSpacing.sm),
                ),
              ),
              AppSpacing.sizedBoxLg,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSending
                      ? null
                      : () => _sendMessage(shareContent),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.gold,
                    foregroundColor: AppColor.white,
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    elevation: 0,
                  ),
                  child: _isSending
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColor.white,
                          ),
                        )
                      : AppText(
                          'send',
                          style: TextStyles.viewAllBtn(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              AppSpacing.sizedBoxSm,
              TextButton(
                onPressed: _isSending
                    ? null
                    : () => Navigator.of(context).pop(),
                child: AppText(
                  'Cancel',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendMessage(String shareContent) async {
    final customMsg = _messageController.text.trim();
    final fullMessage = customMsg.isEmpty
        ? shareContent
        : '$customMsg\n\n$shareContent';

    final senderId = widget.currentUserId;
    if (senderId <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              'Please sign in to send.',
              style: TextStyles.body(context).copyWith(color: AppColor.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _isSending = true);

    try {
      final conversationId = ConversationUtils.generateConversationId(
        senderId,
        widget.friend.id,
      );

      // Use socket + repository directly with our known senderId
      // (ChatController may have 0 if currentUserIdProvider is still loading)
      final socketService = ref.read(chatSocketServiceProvider);
      final chatRepository = ref.read(chatRepositoryProvider);

      final message = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        conversationId: conversationId,
        senderId: senderId,
        recipientId: widget.friend.id,
        type: MessageType.text,
        content: fullMessage,
        deliveryState: MessageDeliveryState.sending,
        timestamp: DateTime.now().toUtc(),
      );

      await socketService.connectChat(userId: senderId);
      await socketService.joinConversation(conversationId, senderId);
      final success = await socketService.sendMessage(message);
      if (success) {
        final sentMessage = message.copyWith(
          deliveryState: MessageDeliveryState.sent,
        );
        await chatRepository.saveMessageLocally(sentMessage);

        // Create/update conversation so it shows in our chat list
        final ids = ConversationUtils.extractUserIds(conversationId);
        if (ids != null && ids.length == 2) {
          final now = DateTime.now().toUtc();
          final conversation = Conversation(
            id: conversationId,
            participant1Id: ids[0],
            participant2Id: ids[1],
            lastMessageId: sentMessage.id,
            lastMessageText: fullMessage,
            lastMessageAt: sentMessage.timestamp,
            unreadCount: 0,
            isArchived: false,
            createdAt: now,
            updatedAt: now,
            otherParticipantId: widget.friend.id,
            otherParticipantName: widget.friend.name,
            otherParticipantAvatar: widget.friend.avatarUrl,
          );
          await chatRepository.saveConversationLocally(conversation);

          // Update chat list UI
          ref
              .read(conversationsProvider.notifier)
              .updateConversation(conversation);
        }
      }
      if (!success) throw Exception('Failed to send');

      if (mounted) widget.onSent();
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              'Failed to send. Please try again.',
              style: TextStyles.body(context).copyWith(color: AppColor.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
