import 'package:grandMastii/features/chat/data_source/chat_local_data_source.dart';
import 'package:grandMastii/features/chat/data_source/chat_remote_data_source.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';
import 'package:flutter/foundation.dart';

import '../models/message_page_model.dart';
import '../models/paginatioin_info_model.dart';

/// Repository for chat operations
/// Combines local and remote data sources with LOCAL-FIRST architecture
class ChatRepository {
  final ChatLocalDataSource _localDataSource = ChatLocalDataSource();
  final ChatRemoteDataSource _remoteDataSource = ChatRemoteDataSource();

  /// Expose local data source for direct access when needed
  ChatLocalDataSource get localDataSource => _localDataSource;

  /// Get conversations (from local cache first, then sync with server)
  Future<List<Conversation>> getConversations({
    required int userId,
    bool forceRefresh = false,
  }) async {
    // Load from local cache first
    final localConversations = await _localDataSource.getConversations();
    
    if (!forceRefresh && localConversations.isNotEmpty) {
      // Return local data immediately, but still sync in background
      _syncConversationsInBackground(userId);
      return localConversations;
    }

    // Sync with server
    try {
      final response = await _remoteDataSource.getConversations(userId: userId);
      if (response.isSuccess && response.data != null) {
        final conversations = response.data!;
        
        // Save to local database
        for (final conversation in conversations) {
          await _localDataSource.saveConversation(conversation);
        }
        
        return conversations;
      }
    } catch (e) {
      // If sync fails, return local data
      return localConversations;
    }

    return localConversations;
  }

  /// Sync conversations in background (non-blocking)
  Future<void> _syncConversationsInBackground(int userId) async {
    try {
      final response = await _remoteDataSource.getConversations(userId: userId);
      if (response.isSuccess && response.data != null) {
        final conversations = response.data!;
        
        // Save to local database
        for (final conversation in conversations) {
          await _localDataSource.saveConversation(conversation);
        }
      }
    } catch (e) {
      // Silently fail - local data is already shown
    }
  }

  /// Get conversation by ID from local database only
  /// Note: We don't have a separate API endpoint for single conversation
  /// Conversation data comes from the conversations list or socket updates
  Future<Conversation?> getConversation(String conversationId) async {
    return await _localDataSource.getConversation(conversationId);
  }

  /// Get messages for conversation - LOCAL FIRST ARCHITECTURE
  ///
  /// IMPORTANT: This method ALWAYS returns local data immediately,
  /// then syncs with server in background if needed.
  ///
  /// Flow:
  /// 1. Load from local database (instant)
  /// 2. Return to UI immediately
  /// 3. Fetch from server in background
  /// 4. Update local database
  /// 5. UI will be notified via provider state updates
  ///
  /// Parameters:
  /// - conversationId: The conversation ID
  /// - limit: Number of messages to fetch (default 50)
  /// - beforeSequence: Get messages before this sequence (for loading history)
  /// - afterSequence: Get messages after this sequence (for syncing new messages)
  ///
  /// Returns MessagePage with local data instantly
  Future<MessagePage> getMessages(
    String conversationId, {
    int limit = 50,
    int? beforeSequence,
    int? afterSequence,
  }) async {
    // STEP 1: ALWAYS load from local database first (fast, instant UI update)
    final localMessages = await _localDataSource.getMessages(
      conversationId,
      limit: limit,
    );

    // Build initial MessagePage from local data
    final localMessagePage = MessagePage(
      messages: localMessages,
      pagination: PaginationInfo(
        oldestSequence: localMessages.isNotEmpty ? localMessages.first.sequenceNumber : null,
        newestSequence: localMessages.isNotEmpty ? localMessages.last.sequenceNumber : null,
        hasMore: localMessages.length == limit,
        count: localMessages.length,
        requestedLimit: limit,
      ),
    );

    // STEP 2: Trigger background sync (non-blocking)
    // This updates local database, UI will be notified separately
    _syncMessagesInBackground(
      conversationId,
      limit: limit,
      beforeSequence: beforeSequence,
      afterSequence: afterSequence,
    );

    // STEP 3: Return local data immediately (UI gets instant response)
    return localMessagePage;
  }

  /// Background sync - Fetches from API and updates local database
  /// This runs asynchronously and doesn't block the UI
  Future<void> _syncMessagesInBackground(
    String conversationId, {
    int limit = 50,
    int? beforeSequence,
    int? afterSequence,
  }) async {
    try {
      // Fetch from server in background
      final response = await _remoteDataSource.getMessages(
        conversationId,
        limit: limit,
        beforeSequence: beforeSequence,
        afterSequence: afterSequence,
      );

      if (response.isSuccess && response.data != null) {
        final messagePage = response.data!;
        
        // Update local database (this will trigger UI updates via provider)
        for (final message in messagePage.messages) {
          await _localDataSource.saveMessage(message);
        }
        
        // Log for debugging
        print('✅ Background sync complete: ${messagePage.messages.length} messages updated');
        
        // If there's a gap, log it
        if (messagePage.hasGap && messagePage.gapInfo != null) {
          print('⚠️ Gap detected: ${messagePage.gapInfo!.missingCount} messages missing');
    }
      }
    } catch (e) {
      // Silent fail - local data is already shown to user
      print('❌ Background sync failed: $e');
      // Could emit an event here for retry logic if needed
    }
  }

  /// Get messages with immediate server fetch (for pull-to-refresh)
  /// This is the only method that blocks on API call
  Future<MessagePage> getMessagesWithForcedSync(
    String conversationId, {
    int limit = 50,
    int? beforeSequence,
    int? afterSequence,
  }) async {
    try {
      final response = await _remoteDataSource.getMessages(
        conversationId,
        limit: limit,
        beforeSequence: beforeSequence,
        afterSequence: afterSequence,
      );

      if (response.isSuccess && response.data != null) {
        final messagePage = response.data!;
        
        // Save to local database
        for (final message in messagePage.messages) {
          await _localDataSource.saveMessage(message);
        }
        
        return messagePage;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching from server: $e');
      }
    }

    // Fallback to local data
    final localMessages = await _localDataSource.getMessages(
      conversationId,
      limit: limit,
    );
    
    return MessagePage(
      messages: localMessages,
      pagination: PaginationInfo(
        oldestSequence: localMessages.isNotEmpty ? localMessages.first.sequenceNumber : null,
        newestSequence: localMessages.isNotEmpty ? localMessages.last.sequenceNumber : null,
        hasMore: false,
        count: localMessages.length,
        requestedLimit: limit,
      ),
    );
    }

  /// Legacy method for backward compatibility
  @deprecated
  Future<List<ChatMessage>> getMessagesLegacy(
    String conversationId, {
    int limit = 50,
    String? beforeMessageId,
  }) async {
    final messagePage = await getMessages(
      conversationId,
      limit: limit,
    );
    return messagePage.messages;
  }

  /// Save message locally (optimistic update)
  Future<void> saveMessageLocally(ChatMessage message) async {
    await _localDataSource.saveMessage(message);
  }

  /// Delete message locally
  Future<void> deleteMessageLocally(String messageId) async {
    await _localDataSource.deleteMessage(messageId);
  }

  /// Update message delivery state
  Future<void> updateMessageDeliveryState(
    String messageId,
    String state, {
    DateTime? deliveredAt,
    DateTime? readAt,
  }) async {
    await _localDataSource.updateMessageDeliveryState(
      messageId,
      state,
      deliveredAt: deliveredAt,
      readAt: readAt,
    );
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(
    String conversationId,
    List<String> messageIds,
  ) async {
    // Update locally first
    await _localDataSource.markMessagesAsRead(conversationId, messageIds);
    
    // Update on server (fire and forget)
    try {
      await _remoteDataSource.markMessagesAsRead(conversationId, messageIds);
    } catch (e) {
      // Ignore errors, local update is more important
    }
  }

  /// Update conversation metadata
  Future<void> updateConversationMetadata(
    String conversationId,
    Map<String, dynamic> updates,
  ) async {
    await _localDataSource.updateConversationMetadata(conversationId, updates);
  }

  /// Get unread count
  Future<int> getUnreadCount(String conversationId, int userId) async {
    return await _localDataSource.getUnreadCount(conversationId, userId);
  }

  /// Save conversation locally (from socket updates)
  Future<void> saveConversationLocally(Conversation conversation) async {
    await _localDataSource.saveConversation(conversation);
  }

  /// Get chat history for a conversation from the API
  /// Use getMessages() instead for better functionality
  @deprecated
  Future<List<ChatMessage>> getChatHistory(
    String conversationId, {
    int? limit,
    String? cursor,
    bool saveLocally = true,
  }) async {
    final messagePage = await getMessages(
      conversationId,
      limit: limit ?? 50,
    );
    return messagePage.messages;
  }
}
