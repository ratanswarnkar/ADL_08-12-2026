import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/features/agency/my_agency/models/agency.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';
import 'package:grandMastii/features/chat/models/message_delivery_state.dart';
import 'package:grandMastii/features/chat/models/message_type.dart';
import 'package:grandMastii/features/chat/providers/chat_provider.dart';
import 'package:grandMastii/features/chat/providers/conversations_provider.dart';
import 'package:grandMastii/features/chat/utils/conversation_utils.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';

class AgencyInviteHelper {
  const AgencyInviteHelper._();

  static Future<bool> sendAgencyInvite({
    required WidgetRef ref,
    required int recipientId,
    required String recipientName,
    String? recipientAvatar,
    required Agency agency,
    required String inviterName,
    required int currentUserId,
  }) async {
    if (currentUserId <= 0 || recipientId <= 0 || agency.id <= 0) {
      return false;
    }

    final playStoreUrl = ref.read(playStoreUrlProvider);
    final url = playStoreUrl.isNotEmpty
        ? playStoreUrl
        : 'https://play.google.com/store/apps/details?id=com.fc.adlVoiceChat&hl=en_IN';

    final agencyName =
        agency.agencyName.isNotEmpty ? agency.agencyName : 'Agency';
    final agencyCode = (agency.agencyCode ?? '').trim();

    final shareContent =
        '🏢 Agency Invite on ${Label.appName}\n\n'
        'Agency: $agencyName\n'
        '🆔 Agency ID: ${agency.id}\n'
        '${agencyCode.isNotEmpty ? '📋 Code: $agencyCode\n' : ''}'
        'Invited by: $inviterName\n\n'
        'Tap this message to join the agency.\n\n'
        'Download ${Label.appName}: $url';

    try {
      final conversationId = ConversationUtils.generateConversationId(
        currentUserId,
        recipientId,
      );

      final socketService = ref.read(chatSocketServiceProvider);
      final chatRepository = ref.read(chatRepositoryProvider);

      final message = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        conversationId: conversationId,
        senderId: currentUserId,
        recipientId: recipientId,
        type: MessageType.text,
        content: shareContent,
        deliveryState: MessageDeliveryState.sending,
        timestamp: DateTime.now().toUtc(),
        metadata: {
          'type': 'agency_invite',
          'agency_id': agency.id,
          if (agencyCode.isNotEmpty) 'agency_code': agencyCode,
          'agency_name': agencyName,
        },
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
          otherParticipantId: recipientId,
          otherParticipantName: recipientName,
          otherParticipantAvatar: recipientAvatar,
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
