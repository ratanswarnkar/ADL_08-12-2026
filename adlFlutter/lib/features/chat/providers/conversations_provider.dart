import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:logger/logger.dart';
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';
import 'package:grandMastii/features/chat/repository/chat_repository.dart';
import 'package:grandMastii/features/chat/providers/chat_provider.dart';
import 'package:grandMastii/core/api/services/socket_service.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/core/connectivity/conversation_update_banner_provider.dart';

/// State class for conversations list
class ConversationsState {
  const ConversationsState({
    required this.conversations,
    required this.isLoading,
    required this.error,
    required this.lastUpdated,
    required this.isRefreshing,
  });

  final List<Conversation> conversations;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;
  final bool isRefreshing;

  ConversationsState copyWith({
    List<Conversation>? conversations,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
    bool? isRefreshing,
    bool clearError = false,
  }) {
    return ConversationsState(
      conversations: conversations ?? this.conversations,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  // Initial empty state
  factory ConversationsState.initial() {
    return const ConversationsState(
      conversations: [],
      isLoading: false,
      error: null,
      lastUpdated: null,
      isRefreshing: false,
    );
  }
}

/// Notifier for managing conversations list
class ConversationsNotifier extends StateNotifier<ConversationsState> {
  ConversationsNotifier(
    this._repository,
    this._authLocalDataSource,
    this._socketService,
    this._ref,
  )   : _logger = Logger(),
        super(ConversationsState.initial()) {
    initialize();
  }

  final ChatRepository _repository;
  final AuthLocalDataSource _authLocalDataSource;
  final SocketService _socketService;
  final Ref _ref;
  final Logger _logger;
  
  int? _currentUserId;
  bool _socketListenerSetup = false;

  /// Initialize - load from local DB first, then sync with API and setup socket
  Future<void> initialize() async {
    try {
      final user = await _authLocalDataSource.getCurrentUser();
      if (user?.id == null) {
        _logger.w('[ConversationsNotifier] No user found');
        return;
      }

      _currentUserId = user!.id;

      // Load from local DB first (immediate UI update)
      _logger.i('[ConversationsNotifier] Loading conversations from local DB');
      final localConversations = await _repository.getConversations(
        userId: _currentUserId!,
        forceRefresh: false,
      );

      if (localConversations.isNotEmpty) {
        state = state.copyWith(
          conversations: localConversations,
          lastUpdated: DateTime.now(),
          clearError: true,
        );
        _logger.i('[ConversationsNotifier] Loaded ${localConversations.length} conversations from local DB');
      }

      // Setup socket listener for real-time updates
      _setupSocketListener();

      // Sync with API in background
      _syncWithServer(_currentUserId!);
    } catch (e) {
      _logger.e('[ConversationsNotifier] Error initializing: $e');
      state = state.copyWith(error: e.toString());
    }
  }

  /// Setup socket listener for conversation updates
  void _setupSocketListener() {
    if (_socketListenerSetup || _currentUserId == null) {
      return;
    }

    try {
      // Connect socket and subscribe to conversation updates with logging
      _socketService.connectChat(userId: _currentUserId!).then((_) {
        _socketService.subscribeConversations(_currentUserId!, onConversationUpdate: (conversationData) {
          _logger.i('🔔 [CONVERSATIONS PROVIDER] Conversation updated: ${conversationData['id']}');
        _handleConversationUpdate(conversationData);
        });
      });

      _socketListenerSetup = true;
      _logger.i('[ConversationsNotifier] Socket listener setup complete');
    } catch (e) {
      _logger.e('[ConversationsNotifier] Error setting up socket listener: $e');
    }
  }

  /// Handle conversation update from socket
  void _handleConversationUpdate(Map<String, dynamic> conversationData) {
    try {
      _logger.i('[ConversationsNotifier] Received conversation update from socket');
      _logger.d('[ConversationsNotifier] Raw data: last_message="${conversationData['last_message']}", unread_count=${conversationData['unread_count']}, trigger=${conversationData['trigger']}');

      // Parse conversation from socket data first to get message details
      final conversation = Conversation.fromJson(conversationData);
      _logger.i('[ConversationsNotifier] Parsed conversation: ${conversation.id}, lastMessage="${conversation.lastMessageText}", unread=${conversation.unreadCount}');

      // Check if user is currently viewing this conversation
      final activeConversationId = _ref.read(activeConversationProvider);
      final isViewingThisConversation = activeConversationId == conversation.id;

      // Only show banner if user is not currently viewing this conversation
      if (!isViewingThisConversation) {
        _logger.i('[ConversationsNotifier] Showing banner for conversation: ${conversation.id}');
        _ref.read(conversationUpdateBannerProvider.notifier).showBanner(
          messageContent: conversation.lastMessageText,
          senderName: conversation.displayName,
          conversationId: conversation.id,
          otherUserId: conversation.otherParticipantId,
          contactAvatarUrl: conversation.otherParticipantAvatar,
          isReadonly: conversation.isReadonly,
        );
      } else {
        _logger.i('[ConversationsNotifier] Skipping banner for active conversation: ${conversation.id}');
      }
      
      // Save to local database
      _repository.saveConversationLocally(conversation).then((_) {
        // Update state
        updateConversation(conversation);
        _logger.i('[ConversationsNotifier] Updated conversation: ${conversation.id}');
      }).catchError((e) {
        _logger.e('[ConversationsNotifier] Error saving conversation to local DB: $e');
        // Still update UI even if DB save fails
        updateConversation(conversation);
      });
    } catch (e) {
      _logger.e('[ConversationsNotifier] Error handling conversation update: $e');
    }
  }

  /// Sync conversations with server in background
  Future<void> _syncWithServer(int userId) async {
    try {
      _logger.i('[ConversationsNotifier] Syncing conversations with server');
      final conversations = await _repository.getConversations(
        userId: userId,
        forceRefresh: true,
      );

      state = state.copyWith(
        conversations: conversations,
        lastUpdated: DateTime.now(),
        isLoading: false,
        isRefreshing: false,
        clearError: true,
      );
      _logger.i('[ConversationsNotifier] Synced ${conversations.length} conversations from server');
    } catch (e) {
      _logger.e('[ConversationsNotifier] Error syncing with server: $e');
      // Don't update error state if we have local data
      if (state.conversations.isEmpty) {
        state = state.copyWith(
          error: e.toString(),
          isLoading: false,
          isRefreshing: false,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          isRefreshing: false,
        );
      }
    }
  }

  /// Refresh conversations (pull to refresh)
  Future<void> refresh() async {
    try {
      final user = await _authLocalDataSource.getCurrentUser();
      if (user?.id == null) {
        return;
      }

      state = state.copyWith(isRefreshing: true);
      await _syncWithServer(user!.id);
    } catch (e) {
      _logger.e('[ConversationsNotifier] Error refreshing: $e');
      state = state.copyWith(
        error: e.toString(),
        isRefreshing: false,
      );
    }
  }

  /// Update a single conversation (e.g., when new message arrives)
  void updateConversation(Conversation conversation) {
    final updatedConversations = List<Conversation>.from(state.conversations);
    final index = updatedConversations.indexWhere((c) => c.id == conversation.id);

    if (index >= 0) {
      updatedConversations[index] = conversation;
      // Move to top (most recent first)
      updatedConversations.removeAt(index);
      updatedConversations.insert(0, conversation);
      _logger.i('📋 [CONVERSATIONS] Moved existing conversation ${conversation.id} to top (unread: ${conversation.unreadCount})');
    } else {
      // Add new conversation at top
      updatedConversations.insert(0, conversation);
      _logger.i('📋 [CONVERSATIONS] Added new conversation ${conversation.id} at top (unread: ${conversation.unreadCount})');
    }

    state = state.copyWith(
      conversations: updatedConversations,
      lastUpdated: DateTime.now(),
    );

    _logger.i('📋 [CONVERSATIONS] Updated conversation list: ${updatedConversations.length} conversations, first: ${updatedConversations.first.id}');
  }

  /// Remove a conversation
  void removeConversation(String conversationId) {
    final updatedConversations = state.conversations
        .where((c) => c.id != conversationId)
        .toList();
    state = state.copyWith(
      conversations: updatedConversations,
      lastUpdated: DateTime.now(),
    );
  }

  @override
  void dispose() {
    // Clean up socket listener
    if (_socketListenerSetup) {
      _socketService.unsubscribeConversations();
    }
    super.dispose();
  }
}

/// Provider for conversations state
final conversationsProvider = StateNotifierProvider<ConversationsNotifier, ConversationsState>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  final socketService = ref.watch(chatSocketServiceProvider);
  final authLocalDataSource = AuthLocalDataSource();

  return ConversationsNotifier(repository, authLocalDataSource, socketService, ref);
});

/// Provider for conversations list only
final conversationsListProvider = Provider<List<Conversation>>((ref) {
  return ref.watch(conversationsProvider).conversations;
});

/// Provider for conversations loading state
final conversationsLoadingProvider = Provider<bool>((ref) {
  return ref.watch(conversationsProvider).isLoading;
});

/// Provider for conversations error state
final conversationsErrorProvider = Provider<String?>((ref) {
  return ref.watch(conversationsProvider).error;
});

