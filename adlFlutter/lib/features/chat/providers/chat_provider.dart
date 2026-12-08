import 'dart:async';
import 'package:flutter/material.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:logger/logger.dart';
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/message_delivery_state.dart';
import 'package:grandMastii/features/chat/models/presence_status.dart';
import 'package:grandMastii/features/chat/repository/chat_repository.dart';
import 'package:grandMastii/core/api/services/socket_service.dart';
import 'package:grandMastii/features/chat/providers/chat_state.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';

import '../models/message_type.dart';

/// Provider for ChatRepository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

/// Provider for SocketService (used for chat)
final chatSocketServiceProvider = Provider<SocketService>((ref) {
  return SocketService();
});

/// Provider for current user ID
final currentUserIdProvider = FutureProvider<int?>((ref) async {
  final authLocalDataSource = AuthLocalDataSource();
  final user = await authLocalDataSource.getCurrentUser();
  return user?.id;
});

/// Chat controller/provider for managing chat state
class ChatController extends StateNotifier<ChatState> {
  ChatController(
    this._repository,
    this._socketService,
    this._conversationId,
    this._currentUserId,
  ) : super(ChatState.initial()) {
    _initialize();
  }

  // Track if provider is disposed to prevent state updates after disposal
  bool _isDisposed = false;

  // Compatibility property for mounted checks (StateNotifier doesn't have built-in mounted)
  bool get mounted => !_isDisposed;

  // Efficiency tracking
  bool _isScreenVisible = true; // Assume visible when created
  DateTime? _lastVisibilityChange;

  final ChatRepository _repository;
  final SocketService _socketService;
  final String _conversationId;
  final int _currentUserId;
  final Logger _logger = Logger();

  Timer? _typingTimer;
  final Map<String, Timer> _messageTimeoutTimers =
      {}; // Track timeouts for sent messages
  static const Duration _typingTimeout = Duration(seconds: 3);
  static const Duration _messageAckTimeout = Duration(seconds: 10);

  /// Initialize chat - LOCAL FIRST ARCHITECTURE
  ///
  /// Flow:
  /// 1. Load from local database → Update UI immediately
  /// 2. Connect to socket
  /// 3. Background sync with server
  /// 4. UI updates automatically when new data arrives
  Future<void> _initialize() async {
    if (!mounted) return;

    state = state.copyWith(
      status: ChatStatus.loading,
      currentUserId: _currentUserId,
    );

    try {
      // STEP 1: Load conversation metadata (fast)
      final conversation = await _repository.getConversation(_conversationId);

      if (!mounted) return;

      // STEP 2: Load messages from LOCAL database first (instant UI update)
      final messagePage = await _repository.getMessages(_conversationId);

      if (!mounted) return;

      // STEP 3: Update UI with local data immediately
      state = state.copyWith(
        status: ChatStatus.loaded,
        conversation: conversation,
        messages: messagePage.messages,
        hasMoreMessages: messagePage.hasMoreMessages,
        clearError: true,
      );
      // STEP 4: Connect socket (for real-time updates)
      await _socketService.connectChat(userId: _currentUserId);

      if (!mounted) return;

      // STEP 5: Setup socket listeners (before joining)
      _setupSocketListeners();

      // STEP 6: Join conversation room with retry logic
      bool joinSuccess = false;
      int retryCount = 0;
      const maxRetries = 3;

      while (!joinSuccess && retryCount < maxRetries && mounted) {
        try {
          joinSuccess = await _socketService.joinConversation(
            _conversationId,
            _currentUserId,
          );

          if (joinSuccess) {
            _logger.i('✅ Successfully joined conversation: $_conversationId');
            break;
          } else {
            retryCount++;
            if (retryCount < maxRetries) {
              _logger.w('Failed to join conversation (attempt $retryCount/$maxRetries): $_conversationId, retrying...');
              await Future.delayed(Duration(seconds: retryCount)); // Exponential backoff
            }
          }
        } catch (e) {
          retryCount++;
          _logger.e('Error joining conversation (attempt $retryCount/$maxRetries): $e');
          if (retryCount < maxRetries) {
            await Future.delayed(Duration(seconds: retryCount));
          }
        }
      }

      if (!joinSuccess) {
        _logger.e('Failed to join conversation after $maxRetries attempts: $_conversationId');
        if (mounted) {
          state = state.copyWith(
            status: ChatStatus.error,
            errorMessage: 'Failed to join conversation after multiple attempts',
          );
        }
        return; // Don't proceed with sync if we can't join
      }

      // STEP 7: Background sync with server (non-blocking, updates local DB)
      // UI will be notified when local DB is updated
      _syncWithServer();

      _logger.i('✅ Chat initialized: Local data shown, background sync in progress');
    } catch (e) {
      print(e);
      _logger.e('Error initializing chat: $e');
      if (mounted) {
        state = state.copyWith(
          status: ChatStatus.error,
          errorMessage: e.toString(),
        );
      }
    }
  }

  initTriggerConversationUsersList() async {
    final conversation = await _repository.getConversation(_conversationId);

    if (!mounted) return;
    final messagePage = await _repository.getMessages(_conversationId);

    if (!mounted) return;

    // STEP 3: Update UI with local data immediately
    state = state.copyWith(
      status: ChatStatus.loaded,
      conversation: conversation,
      messages: messagePage.messages,
      hasMoreMessages: messagePage.hasMoreMessages,
      clearError: true,
    );

  }

  /// Setup socket event listeners
  /// IMPORTANT: Must be called BEFORE joinConversation
  void _setupSocketListeners() {
    // Listen for previous messages
    _socketService.onPreviousMessages(_conversationId, (messages) {
      _handlePreviousMessages(messages);
    });

    // Listen for new messages (including acknowledgments)
    _socketService.onNewMessage(_conversationId, (message) {
      _handleNewMessage(message);
    });

    // Listen for message delivery
    _socketService.onMessageDelivered(_conversationId, (
      messageId,
      deliveredAt,
    ) {
      _handleMessageDelivered(messageId, deliveredAt);
    });

    // Listen for read receipts
    _socketService.onMessagesRead(_conversationId, (
      messageIds,
      readBy,
      readAt,
    ) {
      _handleMessagesRead(messageIds, readBy, readAt);
    });

    // Listen for typing indicators
    _socketService.onTypingIndicator(_conversationId, (userId, isTyping) {
      _handleTypingIndicator(userId, isTyping);
    });

    // Listen for presence updates
    _socketService.onPresenceUpdate(_conversationId, (presence) {
      _handlePresenceUpdate(presence);
    });

    // Listen for conversation metadata updates (sent after joining)
    _socketService.onConversationMetadata(_conversationId, (metadata) {
      _handleConversationMetadataUpdate(metadata);
    });
  }

  /// Handle previous messages from socket
  void _handlePreviousMessages(List<ChatMessage> messages) {
    if (!mounted) return;

    // If screen is not visible, don't process events at all for true efficiency
    if (!_isScreenVisible) {
      _logger.d('📱 [EFFICIENCY] Skipping previous messages processing (screen not visible): ${messages.length} messages');
      return;
    }

    _logger.i('📥 Received ${messages.length} previous messages from socket');

    if (messages.isEmpty) {
      _logger.d('No previous messages to handle');
      return;
    }

    // Merge with existing messages, avoiding duplicates
    final existingIds = state.messages.map((m) => m.id).toSet();
    final newMessages = messages
        .where((m) => !existingIds.contains(m.id))
        .toList();

    _logger.d('Found ${newMessages.length} new messages (${messages.length - newMessages.length} duplicates)');

    if (newMessages.isNotEmpty) {
      // Save to local database first
      for (final message in newMessages) {
        _repository.saveMessageLocally(message).then((_) {
          _logger.d('✅ Saved message to local DB: ${message.id}');
        }).catchError((e) {
          _logger.e('❌ Failed to save message locally: $e');
        });
      }

      // Update UI state
      final allMessages = [...state.messages, ...newMessages];

      // Sort by sequence number if available, otherwise by timestamp
      allMessages.sort((a, b) {
        if (a.sequenceNumber != null && b.sequenceNumber != null) {
          return a.sequenceNumber!.compareTo(b.sequenceNumber!);
        }
        return a.timestamp.compareTo(b.timestamp);
      });

      if (mounted) {
        state = state.copyWith(messages: allMessages);
        _logger.i('✅ UI updated with ${newMessages.length} previous messages. Total: ${allMessages.length}');
      }
    }
  }

  /// Handle new message from socket - Updates local DB and UI
  ///
  /// Flow:
  /// 1. Receive message from socket
  /// 2. Save to local database immediately
  /// 3. Update UI state (only if screen is visible for efficiency)
  ///
  /// UI never calls API directly - everything goes through local DB
  void _handleNewMessage(ChatMessage message) {
    if (_isDisposed) return;

    // If screen is not visible, don't process events at all for true efficiency
    if (!_isScreenVisible) {
      _logger.d('📱 [EFFICIENCY] Skipping message processing entirely (screen not visible): ${message.id}');
      return;
    }

    final contentPreview = message.content.length > 30 ? '${message.content.substring(0, 30)}...' : message.content;
    _logger.i('📨 [CHAT PROVIDER] Received message from socket: ${message.id} from user ${message.senderId}, content: "$contentPreview"');

    // Check for duplicates
    if (state.messages.any((m) => m.id == message.id)) {
      _logger.d('⚠️ Duplicate message ignored: ${message.id}');
      return;
    }

    // Note: Message acknowledgment is now handled in ChatSocketService via Completer
    // This handler is still called for both acknowledgments and incoming messages
    // The acknowledgment completer is completed in _handleMessageAcknowledgment

    // STEP 1: Save to local database immediately (background)
    _repository.saveMessageLocally(message).then((_) {
      _logger.i('✅ Message saved to local DB: ${message.id}');
    }).catchError((e) {
      _logger.e('❌ Failed to save message locally: $e');
    });

    // STEP 2: Update UI state immediately
    // If this is our own message, it's already been acknowledged via Completer
    // We still process it to update the UI with server's message data
    if (message.senderId == _currentUserId) {
      _logger.d(
        '📨 Received own message back from server, updating local message',
      );

      // Find and update matching message with server's data
      ChatMessage? matchedMessage;
      int matchedIndex = -1;

      for (int i = 0; i < state.messages.length; i++) {
        final msg = state.messages[i];
        // Match by content and timestamp (server might assign new ID)
        if (msg.senderId == _currentUserId &&
            msg.content == message.content &&
            (msg.deliveryState == MessageDeliveryState.sending ||
                msg.deliveryState == MessageDeliveryState.sent) &&
            (msg.timestamp.difference(message.timestamp).inSeconds.abs() <
                10)) {
          matchedMessage = msg;
          matchedIndex = i;
          break;
        }
      }

      if (matchedMessage != null) {
        // Update the matched message with server's ID and data
        final serverMessage = message.copyWith(
          deliveryState: MessageDeliveryState.sent,
        );

        final updatedMessages = List<ChatMessage>.from(state.messages);
        updatedMessages[matchedIndex] = serverMessage;

        if (mounted) {
          state = state.copyWith(messages: updatedMessages);
          _logger.d('✅ Updated own message with server data');
        }

        // IMPORTANT: Delete the client message first, then save server message
        // This prevents duplicates when app restarts
        final clientMessageId = matchedMessage.id;
        if (clientMessageId != message.id) {
          _logger.d('🗑️ Deleting client message with ID: $clientMessageId');
          _repository.deleteMessageLocally(clientMessageId);
        }

        _repository.saveMessageLocally(serverMessage);

        _logger.d(
          '✅ Updated local message with server data, server ID: ${message.id}',
        );
      } else {
        // No match found - save server's message as new message
        _logger.w(
          '⚠️ No matching local message found, adding server message as new',
        );
        final updatedMessages = [
          ...state.messages,
          message.copyWith(deliveryState: MessageDeliveryState.sent),
        ];
        // Sort by timestamp to maintain correct order
        updatedMessages.sort((a, b) {
          if (a.sequenceNumber != null && b.sequenceNumber != null) {
            return a.sequenceNumber!.compareTo(b.sequenceNumber!);
          }
          return a.timestamp.compareTo(b.timestamp);
        });

        if (mounted) {
          state = state.copyWith(messages: updatedMessages);
          _logger.i('✅ Added new message to UI');
        }

        // Save to local database
        _repository.saveMessageLocally(
          message.copyWith(deliveryState: MessageDeliveryState.sent),
        );
      }

      return;
    }

    // This is a message from someone else
    _logger.i('📬 New message from other user: ${message.senderId}');

    // Always save to database (critical for data integrity)
    _repository.saveMessageLocally(message);

    // Update conversation metadata
    _repository.updateConversationMetadata(_conversationId, {
      'last_message_id': message.id,
      'last_message_text': message.content,
      'last_message_at': message.timestamp,
    });

    // Update conversation in local DB for conversation list
    // Socket conversation_updated event will also update it, but this ensures immediate sync
    _updateConversationInList(message);

    // Auto-mark as delivered if message is for current user
    if (message.recipientId == _currentUserId) {
      _socketService.markMessagesAsRead(_conversationId, [
        message.id,
      ], _currentUserId);
    }

    // Only update UI if screen is visible (efficiency optimization)
    if (_shouldProcessUIUpdates()) {
      // Add message to state
      final updatedMessages = [...state.messages, message];

      // Sort by sequence number if available, otherwise by timestamp
      updatedMessages.sort((a, b) {
        if (a.sequenceNumber != null && b.sequenceNumber != null) {
          return a.sequenceNumber!.compareTo(b.sequenceNumber!);
        }
        return a.timestamp.compareTo(b.timestamp);
      });

      if (!_isDisposed) {
        state = state.copyWith(messages: updatedMessages);
        _logger.i('✅ UI updated with new message. Total: ${updatedMessages.length}');
      }
    } else {
      _logger.d('📱 [EFFICIENCY] Skipping UI update for new message (screen not visible)');
    }

    // Auto-scroll if user is at bottom (only if visible)
    if (_shouldProcessUIUpdates() && state.isUserAtBottom) {
      // Trigger scroll to bottom (handled by UI)
    }
  }

  /// Handle message delivery confirmation
  void _handleMessageDelivered(String messageId, DateTime deliveredAt) {
    if (!mounted) return;

    // If screen is not visible, don't process events at all for true efficiency
    if (!_isScreenVisible) {
      _logger.d('📱 [EFFICIENCY] Skipping delivery processing (screen not visible): $messageId');
      return;
    }

    _logger.i('📥 [MESSAGE DELIVERED] Updating message $messageId to delivered status');

    final updatedMessages = state.messages.map((msg) {
      _logger.d('📥 [MESSAGE DELIVERED] Checking message: ${msg.id} (sender: ${msg.senderId})');
      if (msg.id == messageId) {
        _logger.i('📥 [MESSAGE DELIVERED] Found message $messageId, updating to delivered');
        return msg.copyWith(
          deliveryState: MessageDeliveryState.delivered,
          deliveredAt: deliveredAt,
        );
      }
      return msg;
    }).toList();

    final wasUpdated = updatedMessages.any((msg) => msg.id == messageId && msg.deliveryState == MessageDeliveryState.delivered);

    if (mounted) {
      state = state.copyWith(messages: updatedMessages);
      if (wasUpdated) {
        _logger.i('✅ [MESSAGE DELIVERED] UI updated: message $messageId status changed to delivered');
      } else {
        _logger.w('⚠️ [MESSAGE DELIVERED] Message $messageId not found in current state for delivery update');
      }
    }

    // Update in database
    _repository.updateMessageDeliveryState(
      messageId,
      MessageDeliveryState.delivered.value,
      deliveredAt: deliveredAt,
    );
  }

  /// Handle read receipts
  void _handleMessagesRead(
    List<String> messageIds,
    int readBy,
    DateTime readAt,
  ) {
    if (!mounted) return;

    final updatedMessages = state.messages.map((msg) {
      if (messageIds.contains(msg.id) && msg.senderId == _currentUserId) {
        return msg.copyWith(
          deliveryState: MessageDeliveryState.read,
          readAt: readAt,
          isRead: true,
        );
      }
      return msg;
    }).toList();

    if (mounted) {
      state = state.copyWith(messages: updatedMessages);
    }

    // Update in database
    for (final messageId in messageIds) {
      _repository.updateMessageDeliveryState(
        messageId,
        MessageDeliveryState.read.value,
        readAt: readAt,
      );
    }
  }

  /// Handle typing indicator
  void _handleTypingIndicator(int userId, bool isTyping) {
    if (_isDisposed || userId == _currentUserId) return; // Don't show own typing

    // If screen is not visible, don't process events at all for true efficiency
    if (!_isScreenVisible) {
      _logger.d('📱 [EFFICIENCY] Skipping typing processing (screen not visible): user $userId');
      return;
    }

    final updatedTypingUsers = Map<int, bool>.from(state.typingUsers);
    if (isTyping) {
      updatedTypingUsers[userId] = true;

      // Auto-stop typing after timeout
      _typingTimer?.cancel();
      _typingTimer = Timer(_typingTimeout, () {
        if (!_isDisposed) {
          updatedTypingUsers[userId] = false;
          state = state.copyWith(typingUsers: updatedTypingUsers);
        }
      });
    } else {
      updatedTypingUsers.remove(userId);
    }

    if (!_isDisposed) {
      state = state.copyWith(typingUsers: updatedTypingUsers);
    }
  }

  /// Handle presence update
  void _handlePresenceUpdate(UserPresence presence) {
    if (!mounted) return;

    // If screen is not visible, don't process events at all for true efficiency
    if (!_isScreenVisible) {
      _logger.d('📱 [EFFICIENCY] Skipping presence processing (screen not visible): user ${presence.userId}');
      return;
    }

    final updatedPresences = Map<int, UserPresence>.from(state.userPresences);
    updatedPresences[presence.userId] = presence;

    if (mounted) {
      state = state.copyWith(userPresences: updatedPresences);
    }
  }

  /// Handle conversation metadata update
  void _handleConversationMetadataUpdate(Map<String, dynamic> metadata) {
    if (!mounted) return;

    // If screen is not visible, don't process events at all for true efficiency
    if (!_isScreenVisible) {
      _logger.d('📱 [EFFICIENCY] Skipping metadata processing (screen not visible)');
      return;
    }

    if (state.conversation != null) {
      final updatedConversation = state.conversation!.copyWith(
        unreadCount:
            metadata['unreadCount'] as int? ?? state.conversation!.unreadCount,
      );

      if (mounted) {
        state = state.copyWith(conversation: updatedConversation);
      }
    }
  }

  /// Send a message
  Future<void> sendMessage(
    String content, {
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? fileName,
    int? fileSize,
    String? mimeType,
  }) async {
    // Notice chats are read-only - user can only view, not send
    if (state.conversation?.isReadonly == true) {
      return;
    }

    // Ensure we're connected and joined to conversation before sending
    if (!_socketService.isConnected) {
      _logger.w('Socket not connected, attempting to connect...');
      await _socketService.connectChat(userId: _currentUserId);
    }

    // Ensure we're joined to the conversation
    if (!_socketService.isConnected) {
      if (mounted) {
        state = state.copyWith(
          status: ChatStatus.error,
          errorMessage: 'Cannot send message: Socket not connected',
        );
      }
      return;
    }

    final messageId = DateTime.now().millisecondsSinceEpoch.toString();

    // Get recipient ID from conversation or extract from conversation ID
    int recipientId = 0;
    if (state.conversation != null) {
      recipientId = state.conversation!.getOtherParticipantId(_currentUserId) ?? 0;
    } else {
      // Extract from conversation ID format: conv_12_21
      final parts = _conversationId.replaceFirst('conv_', '').split('_');
      if (parts.length == 2) {
        final id1 = int.tryParse(parts[0]);
        final id2 = int.tryParse(parts[1]);
        if (id1 == _currentUserId && id2 != null) {
          recipientId = id2;
        } else if (id2 == _currentUserId && id1 != null) {
          recipientId = id1;
        }
      }
    }

    // If recipientId is 0, server will extract it from conversation ID

    final message = ChatMessage(
      id: messageId,
      conversationId: _conversationId,
      senderId: _currentUserId,
      recipientId: recipientId,
      type: type,
      content: content,
      deliveryState: MessageDeliveryState.sending,
      timestamp: DateTime.now().toUtc(), // Always use UTC for consistency
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: fileSize,
      mimeType: mimeType,
    );

    if (!mounted) return;

    // Optimistic update - keep in "sending" state until server confirms
    final updatedMessages = [...state.messages, message];
    // Sort by timestamp to maintain correct order
    updatedMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    state = state.copyWith(
      messages: updatedMessages,
      status: ChatStatus.sending,
    );

    // Save locally
    await _repository.saveMessageLocally(message);

    // Set timeout to detect if server doesn't acknowledge
    final timeoutTimer = Timer(_messageAckTimeout, () {
      if (!mounted) return;

      // Check if message is still in "sending" state
      final stillSending = state.messages.any(
        (msg) =>
            msg.id == messageId &&
            msg.deliveryState == MessageDeliveryState.sending,
      );

      if (stillSending) {
        // Update to failed state
        final updatedMessages = state.messages.map((msg) {
          if (msg.id == messageId) {
            return msg.copyWith(
              deliveryState: MessageDeliveryState.failed,
              errorMessage: 'Server did not acknowledge message',
            );
          }
          return msg;
        }).toList();

        if (mounted) {
          state = state.copyWith(
            messages: updatedMessages,
            status: ChatStatus.error,
            errorMessage: 'Message not delivered to server',
          );
        }
      }

      // Clean up timer
      _messageTimeoutTimers.remove(messageId);
    });

    // Store timeout timer
    _messageTimeoutTimers[messageId] = timeoutTimer;

    try {
      // Send via socket and wait for acknowledgment
      final acknowledged = await _socketService.sendMessage(
        message,
        clientMessageId: messageId,
        onServerResponse: (serverResponse) {
          if (serverResponse != null && serverResponse['success'] == true) {
            _logger.i('📤 [MESSAGE SENT] ACK received with server response: $serverResponse');
            // Extract server message data
            final serverMessageData = serverResponse['data'] as Map<String, dynamic>?;
            final serverMessageId = serverMessageData?['id']?.toString();
            _logger.i('📤 [MESSAGE SENT] Server message data: $serverMessageData, server ID: $serverMessageId');

            // Update the message with server data
            if (mounted && serverMessageData != null && serverMessageId != null) {
              final updatedMessages = state.messages.map((msg) {
                if (msg.id == messageId) {
                  _logger.i('📤 [MESSAGE ACK] Updating message $messageId with server data: ID=$serverMessageId');
                  return ChatMessage.fromJson(serverMessageData).copyWith(
                    deliveryState: MessageDeliveryState.sent,
                  );
                }
                return msg;
              }).toList();

              state = state.copyWith(messages: updatedMessages);
            }
          }
        },
      );

      if (!mounted) return;

      if (acknowledged) {
        // Cancel timeout timer
        _messageTimeoutTimers[messageId]?.cancel();
        _messageTimeoutTimers.remove(messageId);

        // If server response wasn't processed in callback, update to sent state
        final needsUpdate = !state.messages.any((msg) => msg.id == messageId && msg.deliveryState != MessageDeliveryState.sending);
        if (needsUpdate) {
        final updatedMessages = state.messages.map((msg) {
          if (msg.id == messageId) {
            return msg.copyWith(deliveryState: MessageDeliveryState.sent);
          }
          return msg;
        }).toList();

        if (mounted) {
          state = state.copyWith(
            messages: updatedMessages,
            status: ChatStatus.loaded,
          );
          }
        }

        // Update in database
        await _repository.updateMessageDeliveryState(
          messageId,
          MessageDeliveryState.sent.value,
        );
      } else {
        // Timeout - server didn't acknowledge
        // Update to failed state
        final updatedMessages = state.messages.map((msg) {
          if (msg.id == messageId) {
            return msg.copyWith(
              deliveryState: MessageDeliveryState.failed,
              errorMessage: 'Server did not acknowledge message',
            );
          }
          return msg;
        }).toList();

        if (mounted) {
          state = state.copyWith(
            messages: updatedMessages,
            status: ChatStatus.error,
            errorMessage: 'Message not delivered to server',
          );
        }

        // Clean up timer
        _messageTimeoutTimers.remove(messageId);
      }
    } catch (e) {
      _messageTimeoutTimers[messageId]?.cancel();
      _messageTimeoutTimers.remove(messageId);
      _logger.e('❌ Error sending message: $e');
      _logger.e('❌ Error type: ${e.runtimeType}');
      _logger.e('❌ Error stack trace: ${StackTrace.current}');

      if (!mounted) return;

      // Update to failed state
      final updatedMessages = state.messages.map((msg) {
        if (msg.id == messageId) {
          return msg.copyWith(
            deliveryState: MessageDeliveryState.failed,
            errorMessage: e.toString(),
          );
        }
        return msg;
      }).toList();

      if (mounted) {
        state = state.copyWith(
          messages: updatedMessages,
          status: ChatStatus.error,
          errorMessage: 'Failed to send message',
        );
      }
    }
  }

  /// Send a media message (image, audio, etc.)
  Future<void> sendMediaMessage({
    required String mediaUrl,
    required MessageType mediaType,
    String? caption,
    String? fileName,
    int? fileSize,
    String? mimeType,
  }) async {
    await sendMessage(
      caption ?? '',
      type: mediaType,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: fileSize,
      mimeType: mimeType,
    );
  }

  /// Send typing indicator
  void sendTypingIndicator(bool isTyping) {
    _socketService.sendTypingIndicator(
      _conversationId,
      _currentUserId,
      isTyping,
    );
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(List<String> messageIds) async {
    if (!mounted) return;

    await _repository.markMessagesAsRead(_conversationId, messageIds);
    _socketService.markMessagesAsRead(
      _conversationId,
      messageIds,
      _currentUserId,
    );

    if (!mounted) return;

    // Update state
    final updatedMessages = state.messages.map((msg) {
      if (messageIds.contains(msg.id)) {
        return msg.copyWith(
          deliveryState: MessageDeliveryState.read,
          readAt: DateTime.now().toUtc(),
          isRead: true,
        );
      }
      return msg;
    }).toList();

    if (mounted) {
      state = state.copyWith(messages: updatedMessages);
    }
  }

  /// Load more messages (pagination) - Sequence-based
  Future<void> loadMoreMessages() async {
    if (!mounted || state.isLoadingMore || !state.hasMoreMessages) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      // Get the oldest message's sequence number
      final oldestMessage = state.messages.isNotEmpty ? state.messages.first : null;
      final oldestSequence = oldestMessage?.sequenceNumber;

      if (oldestSequence == null) {
        // No sequence number available, can't paginate
        if (mounted) {
          state = state.copyWith(
            isLoadingMore: false,
            hasMoreMessages: false,
          );
        }
        return;
      }

      // Fetch messages before this sequence
      final messagePage = await _repository.getMessages(
        _conversationId,
        beforeSequence: oldestSequence,
        limit: 50,
      );

      if (!mounted) return;

      if (messagePage.messages.isEmpty) {
        if (mounted) {
          state = state.copyWith(
            isLoadingMore: false,
            hasMoreMessages: false,
          );
        }
        return;
      }

      // Prepend to existing messages (no need to sort, already ordered)
      final allMessages = [...messagePage.messages, ...state.messages];

      if (mounted) {
        state = state.copyWith(
          messages: allMessages,
          isLoadingMore: false,
          hasMoreMessages: messagePage.hasMoreMessages,
        );
      }
    } catch (e) {
      _logger.e('Error loading more messages: $e');
      if (mounted) {
        state = state.copyWith(
          isLoadingMore: false,
          errorMessage: e.toString(),
        );
      }
    }
  }

  /// Sync with server - Background operation that updates local DB
  ///
  /// Flow:
  /// 1. Check newest message sequence in local DB
  /// 2. Fetch newer messages from server
  /// 3. Save to local database
  /// 4. Immediately reload from local DB and update UI
  ///
  /// This ensures UI always works with local data
  Future<void> _syncWithServer() async {
    try {
      // STEP 1: Get current state from LOCAL database
      final localMessages = await _repository.localDataSource.getMessages(
        _conversationId,
        limit: 1,
      );

      final newestSequence = localMessages.isNotEmpty
          ? localMessages.last.sequenceNumber
          : null;

      _logger.i('🔄 Starting background sync. Newest local seq: $newestSequence');

      // STEP 2: Trigger background sync (updates local DB)
      if (newestSequence != null) {
        // This calls the background sync method which updates local DB
        await _repository.getMessages(
          _conversationId,
          afterSequence: newestSequence,
          limit: 100,
        );
      } else {
        // No local data, fetch initial set
        await _repository.getMessages(
          _conversationId,
          limit: 50,
        );
      }

      _logger.i('✅ Background sync complete, reloading from local DB...');

      // STEP 3: Immediately reload from local DB and update UI
      await _reloadMessagesFromLocalDB();
      _logger.i('✅ Sync process complete: messages synced and UI updated');
    } catch (e) {
      _logger.e('❌ Error syncing with server: $e');
    }
  }

  /// Reload messages from local database and update UI
  /// This is called after background syncs complete to refresh the UI
  Future<void> _reloadMessagesFromLocalDB() async {
    try {
      _logger.d('🔄 Reloading messages from local DB...');

      // Load all messages from local database
      final updatedMessages = await _repository.localDataSource.getMessages(
        _conversationId,
        limit: 500, // Load more messages to ensure we get everything
      );

      _logger.i('🔄 Loaded ${updatedMessages.length} messages from DB, current state has ${state.messages.length} messages');

      if (!mounted) return;

      // Debug: Log current state message IDs
      final existingIds = state.messages.map((m) => m.id).toSet();
      _logger.d('🔄 Current state IDs: ${existingIds.take(3).join(", ")}${existingIds.length > 3 ? "..." : ""}');

      // Debug: Log DB message IDs
      final dbIds = updatedMessages.map((m) => m.id).toSet();
      _logger.d('🔄 DB message IDs: ${dbIds.take(3).join(", ")}${dbIds.length > 3 ? "..." : ""}');

      // Strategy: Use DB messages as base, but preserve optimistic updates that are still sending
      final optimisticMessages = state.messages
          .where((m) => m.deliveryState == MessageDeliveryState.sending)
          .where((m) => !dbIds.contains(m.id)) // Only keep ones not in DB yet
          .toList();

      _logger.i('🔄 DB has ${updatedMessages.length} messages, preserving ${optimisticMessages.length} truly optimistic messages');

      // Combine: DB messages + truly optimistic messages
      final allMessages = [...updatedMessages, ...optimisticMessages];

      // Sort by sequence number if available, then by timestamp
        allMessages.sort((a, b) {
          if (a.sequenceNumber != null && b.sequenceNumber != null) {
            return a.sequenceNumber!.compareTo(b.sequenceNumber!);
          }
          return a.timestamp.compareTo(b.timestamp);
        });

      final oldCount = state.messages.length;
      final newCount = allMessages.length;

      // Only update if there are actual changes
      if (newCount != oldCount || !identical(state.messages, allMessages)) {
        if (mounted) {
          state = state.copyWith(messages: allMessages);
          _logger.i('✅ UI updated from local DB: $newCount messages (was $oldCount), preserved ${optimisticMessages.length} optimistic');
          _logger.i('✅ State updated, UI should rebuild now');
        }
      } else {
        _logger.d('🔄 No changes needed, message list is up to date');
      }
    } catch (e) {
      _logger.e('❌ Error reloading from local DB: $e');
    }
  }

  /// Update scroll position
  void updateScrollPosition(bool isAtBottom) {
    if (!mounted) return;
    state = state.copyWith(isUserAtBottom: isAtBottom);
  }

  /// Explicitly leave the conversation (useful for manual cleanup)
  void leaveConversation() {
    debugPrint('👋 [CHAT PROVIDER] Manually leaving conversation: $_conversationId for user: $_currentUserId');
    _logger.i('👋 [CHAT PROVIDER] Manually leaving conversation: $_conversationId');
    _socketService.leaveConversation(_conversationId, _currentUserId);
  }

  /// Ensure conversation is joined (useful when screen becomes visible again)
  Future<void> ensureConversationJoined() async {
    if (!mounted) return;

    _logger.i('🔄 [CHAT PROVIDER] Ensuring conversation is joined: $_conversationId');

    try {
      // Check if socket is connected
      if (!_socketService.isConnected) {
        _logger.i('🔌 [CHAT PROVIDER] Socket not connected, connecting...');
        await _socketService.connectChat(userId: _currentUserId);
      }

      // Check if we're already in the conversation
      final isInConversation = _socketService.isInConversation(_conversationId);
      if (!isInConversation) {
        _logger.i('🔄 [CHAT PROVIDER] Not in conversation, joining...');
        final joinSuccess = await _socketService.joinConversation(
          _conversationId,
          _currentUserId,
        );

        if (joinSuccess) {
          _logger.i('✅ [CHAT PROVIDER] Successfully rejoined conversation: $_conversationId');
        } else {
          _logger.w('⚠️ [CHAT PROVIDER] Failed to rejoin conversation: $_conversationId');
        }
      } else {
        _logger.i('✅ [CHAT PROVIDER] Already in conversation: $_conversationId');
      }
    } catch (e) {
      _logger.e('❌ [CHAT PROVIDER] Error ensuring conversation joined: $e');
    }
  }

  /// Check if socket listeners are properly set up (for debugging)
  bool _areListenersActive() {
    // This is a simple check - in a real implementation you might want to
    // check if the socket actually has listeners for this conversation
    return _socketService.isInConversation(_conversationId);
  }

  /// Update screen visibility status for efficiency optimization
  void updateScreenVisibility(bool isVisible) {
    final oldValue = _isScreenVisible;
    if (oldValue == isVisible) return; // No change

    _isScreenVisible = isVisible;
    _lastVisibilityChange = DateTime.now();

    _logger.i('👁️ [CHAT PROVIDER] Screen visibility changed: $_conversationId -> ${isVisible ? 'VISIBLE' : 'HIDDEN'} (was ${oldValue ? 'VISIBLE' : 'HIDDEN'})');

    if (!isVisible) {
      // Screen is hidden - we could optimize here if needed
      // For now, we keep listeners active but could pause non-critical updates
      _logger.d('👁️ [CHAT PROVIDER] Screen hidden, maintaining socket connection for efficiency');
    } else {
      // Screen became visible - ensure everything is active
      _logger.d('👁️ [CHAT PROVIDER] Screen visible, ensuring full chat functionality');
    }
  }

  /// Check if we should process UI updates (for efficiency)
  bool _shouldProcessUIUpdates() {
    final shouldUpdate = _isScreenVisible && mounted;
    _logger.d('📱 [EFFICIENCY] _shouldProcessUIUpdates: visible=$_isScreenVisible, mounted=$mounted, result=$shouldUpdate');
    return shouldUpdate;
  }

  /// Get current efficiency status
  Map<String, dynamic> getEfficiencyStatus() {
    return {
      'conversation_id': _conversationId,
      'is_mounted': mounted,
      'is_screen_visible': _isScreenVisible,
      'last_visibility_change': _lastVisibilityChange?.toIso8601String(),
      'is_connected': _socketService.isConnected,
      'is_in_conversation': _socketService.isInConversation(_conversationId),
      'active_timers': _messageTimeoutTimers.length,
      'has_typing_timer': _typingTimer?.isActive ?? false,
      'listeners_active': _areListenersActive(),
    };
  }

  /// Refresh messages - Pull-to-refresh action
  /// This is the ONLY method that blocks on API call
  Future<void> refresh() async {
    if (!mounted) return;

    try {
      _logger.i('🔄 Manual refresh triggered');

      // Use forced sync method (blocks on API)
      final messagePage = await _repository.getMessagesWithForcedSync(
        _conversationId,
        limit: 100,
      );

      if (!mounted) return;

      // Reload from local DB after sync
      final localMessages = await _repository.localDataSource.getMessages(
        _conversationId,
        limit: 100,
      );

        if (mounted) {
          state = state.copyWith(
          messages: localMessages,
          hasMoreMessages: messagePage.hasMoreMessages,
          );
        _logger.i('✅ Manual refresh complete');
      }
    } catch (e) {
      _logger.e('❌ Error during manual refresh: $e');
    }
  }

  /// Fetch chat history (deprecated - use getMessages in provider)
  @deprecated
  Future<void> fetchChatHistory({int? limit, String? cursor}) async {
    await refresh();
  }

  /// Update conversation in conversations list when new message arrives
  void _updateConversationInList(ChatMessage message) {
    // This will be handled by socket conversation_updated event
    // But we can also update locally for immediate UI feedback
    if (state.conversation != null) {
      final updatedConversation = state.conversation!.copyWith(
        lastMessageId: message.id,
        lastMessageText: message.content,
        lastMessageAt: message.timestamp,
        updatedAt: DateTime.now().toUtc(),
      );

      // Save to local DB
      _repository.saveConversationLocally(updatedConversation);
    }
  }

  @override
  void dispose() {
    debugPrint('🧹 [CHAT PROVIDER] STARTING DISPOSE - Chat provider for conversation: $_conversationId');
    _logger.i('🧹 [CHAT PROVIDER] STARTING DISPOSE - Chat provider for conversation: $_conversationId');

    // Mark as disposed to prevent further state updates
    _isDisposed = true;

    _typingTimer?.cancel();

    // Cancel all message timeout timers
    for (final timer in _messageTimeoutTimers.values) {
      timer.cancel();
    }
    _messageTimeoutTimers.clear();

    // Clean up all socket listeners for this conversation
    debugPrint('🧹 [CHAT PROVIDER] Removing socket listeners for conversation: $_conversationId');
    _socketService.offNewMessage(_conversationId);
    _socketService.offMessageDelivered(_conversationId);
    _socketService.offMessagesRead(_conversationId);
    _socketService.offTypingIndicator(_conversationId);
    _socketService.offPresenceUpdate(_conversationId);
    _socketService.offConversationMetadata(_conversationId);
    _socketService.offPreviousMessages(_conversationId);

    // Leave the conversation room
    debugPrint('👋 [CHAT PROVIDER] Leaving conversation: $_conversationId for user: $_currentUserId');
    _socketService.leaveConversation(_conversationId, _currentUserId);
    _logger.i('👋 [CHAT PROVIDER] Left conversation: $_conversationId for user: $_currentUserId');

    debugPrint('✅ [CHAT PROVIDER] DISPOSE COMPLETED - Chat provider for conversation: $_conversationId');
    _logger.i('✅ [CHAT PROVIDER] DISPOSE COMPLETED - Chat provider for conversation: $_conversationId');

    super.dispose();
  }
}

/// Provider for chat controller
final chatProvider =
    StateNotifierProvider.family<ChatController, ChatState, String>((
      ref,
      conversationId,
    ) {
      final repository = ref.watch(chatRepositoryProvider);
      final socketService = ref.watch(chatSocketServiceProvider);
      final currentUserIdAsync = ref.watch(currentUserIdProvider);

      return currentUserIdAsync.when(
        data: (userId) {
          if (userId == null) {
            return ChatController(repository, socketService, conversationId, 0);
          }
          return ChatController(
            repository,
            socketService,
            conversationId,
            userId,
          );
        },
        loading: () =>
            ChatController(repository, socketService, conversationId, 0),
        error: (_, __) =>
            ChatController(repository, socketService, conversationId, 0),
      );
    });
