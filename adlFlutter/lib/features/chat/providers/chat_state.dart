import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/conversation.dart';
import 'package:grandMastii/features/chat/models/presence_status.dart';

/// Status enum for chat operations
enum ChatStatus {
  initial,
  loading,
  loaded,
  error,
  sending,
}

/// State class for chat conversation screen
class ChatState {
  final ChatStatus status;
  final List<ChatMessage> messages;
  final Conversation? conversation;
  final String? errorMessage;
  final bool isLoadingMore;
  final bool hasMoreMessages;
  final Map<int, UserPresence> userPresences;
  final Map<int, bool> typingUsers; // userId -> isTyping
  final bool isUserAtBottom;
  final int? currentUserId;

  const ChatState({
    required this.status,
    required this.messages,
    this.conversation,
    this.errorMessage,
    this.isLoadingMore = false,
    this.hasMoreMessages = true,
    this.userPresences = const {},
    this.typingUsers = const {},
    this.isUserAtBottom = true,
    this.currentUserId,
  });

  ChatState copyWith({
    ChatStatus? status,
    List<ChatMessage>? messages,
    Conversation? conversation,
    String? errorMessage,
    bool? isLoadingMore,
    bool? hasMoreMessages,
    Map<int, UserPresence>? userPresences,
    Map<int, bool>? typingUsers,
    bool? isUserAtBottom,
    int? currentUserId,
    bool clearError = false,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      conversation: conversation ?? this.conversation,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
      userPresences: userPresences ?? this.userPresences,
      typingUsers: typingUsers ?? this.typingUsers,
      isUserAtBottom: isUserAtBottom ?? this.isUserAtBottom,
      currentUserId: currentUserId ?? this.currentUserId,
    );
  }

  factory ChatState.initial() {
    return const ChatState(
      status: ChatStatus.initial,
      messages: [],
    );
  }

  /// Check if message is from current user
  bool isMessageFromMe(ChatMessage message) {
    if (currentUserId == null) return false;
    return message.isFromMe(currentUserId!);
  }

  /// Get unread messages count
  int get unreadCount {
    if (conversation == null || currentUserId == null) return 0;
    return messages.where((msg) => 
      !isMessageFromMe(msg) && !msg.isRead
    ).length;
  }
}
