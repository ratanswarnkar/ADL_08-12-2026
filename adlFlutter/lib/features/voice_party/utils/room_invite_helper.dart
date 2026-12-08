import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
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

class RoomInviteHelper {
  const RoomInviteHelper._();

  static Future<bool> sendRoomInviteToFriend({
    required WidgetRef ref,
    required FollowerUser friend,
    required Room room,
    required RoomMember hostMember,
    required int currentUserId,
  }) async {
    if (currentUserId <= 0) return false;

    final playStoreUrl = ref.read(playStoreUrlProvider);
    final url = playStoreUrl.isNotEmpty
        ? playStoreUrl
        : 'https://play.google.com/store/apps/details?id=com.fc.adlVoiceChat&hl=en_IN';

    final roomName = room.title.isNotEmpty ? room.title : 'Amazing Voice Party';
    final shareContent =
        '🎉 Join this amazing voice party on ${Label.appName}\n\n'
        '🏠 Room: $roomName\n'
        '🔑 Code: ${room.roomCode}\n'
        '👑 Hosted by: ${hostMember.name}\n\n'
        'The vibes are incredible! Join us for epic conversations.\n\n'
        'Download ${Label.appName}: $url';

    try {
      final conversationId = ConversationUtils.generateConversationId(
        currentUserId,
        friend.id,
      );

      final socketService = ref.read(chatSocketServiceProvider);
      final chatRepository = ref.read(chatRepositoryProvider);

      final message = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        conversationId: conversationId,
        senderId: currentUserId,
        recipientId: friend.id,
        type: MessageType.text,
        content: shareContent,
        deliveryState: MessageDeliveryState.sending,
        timestamp: DateTime.now().toUtc(),
      );

      await socketService.connectChat(userId: currentUserId);
      await socketService.joinConversation(conversationId, currentUserId);
      final success = await socketService.sendMessage(message);
      if (!success) return false;

      final sentMessage = message.copyWith(
        deliveryState: MessageDeliveryState.sent,
      );
      await chatRepository.saveMessageLocally(sentMessage);

      final ids = ConversationUtils.extractUserIds(conversationId);
      if (ids != null && ids.length == 2) {
        final now = DateTime.now().toUtc();
        final conversation = Conversation(
          id: conversationId,
          participant1Id: ids[0],
          participant2Id: ids[1],
          lastMessageId: sentMessage.id,
          lastMessageText: shareContent,
          lastMessageAt: sentMessage.timestamp,
          unreadCount: 0,
          isArchived: false,
          createdAt: now,
          updatedAt: now,
          otherParticipantId: friend.id,
          otherParticipantName: friend.name,
          otherParticipantAvatar: friend.avatarUrl,
        );
        await chatRepository.saveConversationLocally(conversation);
        ref
            .read(conversationsProvider.notifier)
            .updateConversation(conversation);
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}
