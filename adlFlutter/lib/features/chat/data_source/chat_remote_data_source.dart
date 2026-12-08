import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';

import '../models/gap_info_model.dart';
import '../models/message_page_model.dart';
import '../models/paginatioin_info_model.dart';

/// Remote data source for chat API calls
class ChatRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Get conversations list for a user
  Future<ApiResponse<List<Conversation>>> getConversations({
    required int userId,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.getConversationUsersList(userId),
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        final conversations = (data['conversations'] as List? ?? [])
            .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
            .toList();
        
        return ApiResponse.success(conversations, response.statusCode);
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to fetch conversations'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Get messages for a conversation using sequence-based pagination
  /// 
  /// Parameters:
  /// - conversationId: The conversation ID
  /// - limit: Number of messages to fetch (default 50)
  /// - beforeSequence: Get messages before this sequence number (for history/pagination)
  /// - afterSequence: Get messages after this sequence number (for syncing new messages)
  /// 
  /// If neither beforeSequence nor afterSequence is provided, returns latest messages (initial load)
  Future<ApiResponse<MessagePage>> getMessages(
    String conversationId, {
    int limit = 50,
    int? beforeSequence,
    int? afterSequence,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
      };
      
      if (beforeSequence != null) {
        queryParams['before_sequence'] = beforeSequence;
      }
      
      if (afterSequence != null) {
        queryParams['after_sequence'] = afterSequence;
      }

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.getConversationMessages(conversationId),
        queryParameters: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        
        // Parse messages
        final messages = (data['conversations'] as List? ?? [])
            .map((json) => ChatMessage.fromJson(json as Map<String, dynamic>))
            .toList();
        
        // Parse pagination metadata
        final paginationData = data['pagination'] as Map<String, dynamic>?;
        final pagination = paginationData != null 
            ? PaginationInfo.fromJson(paginationData)
            : null;
        
        // Parse gap info if available
        final hasGap = data['hasGap'] as bool? ?? false;
        final gapInfoData = data['gapInfo'] as Map<String, dynamic>?;
        final gapInfo = gapInfoData != null 
            ? GapInfo.fromJson(gapInfoData)
            : null;
        
        final messagePage = MessagePage(
          messages: messages,
          pagination: pagination,
          hasGap: hasGap,
          gapInfo: gapInfo,
        );
        
        return ApiResponse.success(messagePage, response.statusCode);
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to fetch messages'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Legacy method for backward compatibility
  /// Use getMessages() instead
  // @deprecated
  // Future<ApiResponse<List<ChatMessage>>> getMessagesLegacy(
  //   String conversationId, {
  //   int limit = 50,
  //   String? cursor,
  //   String? beforeMessageId,
  // }) async {
  //   final response = await getMessages(conversationId, limit: limit);
  //   if (response.isSuccess && response.data != null) {
  //     return ApiResponse.success(response.data!.messages, response.statusCode);
  //   }
  //   return ApiResponse.error(response.error ?? ApiError.networkError('Failed to fetch messages'));
  // }

  /// Send message (fallback if WebSocket fails)
  // Future<ApiResponse<ChatMessage>> sendMessage(ChatMessage message) async {
  //   try {
  //     final response = await _apiClient.post<Map<String, dynamic>>(
  //       'chat/conversations/${message.conversationId}/messages',
  //       data: message.toJson(),
  //     );
  //
  //     if (response.isSuccess && response.data != null) {
  //       final sentMessage = ChatMessage.fromJson(response.data!);
  //       return ApiResponse.success(sentMessage, response.statusCode);
  //     } else {
  //       return ApiResponse.error(
  //         response.error ?? ApiError.networkError('Failed to send message'),
  //       );
  //     }
  //   } catch (e) {
  //     return ApiResponse.error(
  //       ApiError.networkError('Unexpected error: ${e.toString()}'),
  //     );
  //   }
  // }

  /// Mark messages as read
  Future<ApiResponse<void>> markMessagesAsRead(
    String conversationId,
    List<String> messageIds,
  ) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        'chat/messages/read',
        data: {
          'conversation_id': conversationId,
          'message_ids': messageIds,
        },
      );

      if (response.isSuccess) {
        return ApiResponse.success(null, response.statusCode);
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to mark messages as read'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Get user presence
  // Future<ApiResponse<Map<String, dynamic>>> getUserPresence(int userId) async {
  //   try {
  //     final response = await _apiClient.get<Map<String, dynamic>>(
  //       'chat/presence/$userId',
  //     );
  //
  //     if (response.isSuccess && response.data != null) {
  //       return ApiResponse.success(response.data!, response.statusCode);
  //     } else {
  //       return ApiResponse.error(
  //         response.error ?? ApiError.networkError('Failed to fetch presence'),
  //       );
  //     }
  //   } catch (e) {
  //     return ApiResponse.error(
  //       ApiError.networkError('Unexpected error: ${e.toString()}'),
  //     );
  //   }
  // }

  /// Get chat history for a conversation (alias for getMessages)
  /// Endpoint: GET conversationschat/{conversationId}
  @deprecated
  Future<ApiResponse<List<ChatMessage>>> getChatHistory(
    String conversationId, {
    int? limit,
    String? cursor,
  }) async {
    final response = await getMessages(conversationId, limit: limit ?? 50);
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!.messages, response.statusCode);
    }
    return ApiResponse.error(response.error ?? ApiError.networkError('Failed to fetch messages'));
  }
}





