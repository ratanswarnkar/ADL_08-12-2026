import 'dart:async';

import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

/// State for conversation update banner
class ConversationUpdateBannerState {
  final bool isVisible;
  final DateTime? lastShownAt;
  final String? messageContent;
  final String? senderName;
  final String? conversationId;
  final int? otherUserId;
  final String? contactAvatarUrl;
  final bool isReadonly;

  const ConversationUpdateBannerState({
    this.isVisible = false,
    this.lastShownAt,
    this.messageContent,
    this.senderName,
    this.conversationId,
    this.otherUserId,
    this.contactAvatarUrl,
    this.isReadonly = false,
  });

  ConversationUpdateBannerState copyWith({
    bool? isVisible,
    DateTime? lastShownAt,
    String? messageContent,
    String? senderName,
    String? conversationId,
    int? otherUserId,
    String? contactAvatarUrl,
    bool? isReadonly,
  }) {
    return ConversationUpdateBannerState(
      isVisible: isVisible ?? this.isVisible,
      lastShownAt: lastShownAt ?? this.lastShownAt,
      messageContent: messageContent ?? this.messageContent,
      senderName: senderName ?? this.senderName,
      conversationId: conversationId ?? this.conversationId,
      otherUserId: otherUserId ?? this.otherUserId,
      contactAvatarUrl: contactAvatarUrl ?? this.contactAvatarUrl,
      isReadonly: isReadonly ?? this.isReadonly,
    );
  }
}

/// Provider for conversation update banner state
final conversationUpdateBannerProvider =
    StateNotifierProvider<
      ConversationUpdateBannerNotifier,
      ConversationUpdateBannerState
    >((ref) {
      return ConversationUpdateBannerNotifier();
    });

/// Provider for tracking active conversation (currently viewed by user)
final activeConversationProvider =
    StateNotifierProvider<ActiveConversationNotifier, String?>((ref) {
      return ActiveConversationNotifier();
    });

class ConversationUpdateBannerNotifier
    extends StateNotifier<ConversationUpdateBannerState> {
  Timer? _hideTimer;

  ConversationUpdateBannerNotifier()
    : super(const ConversationUpdateBannerState());

  /// Show the banner for 5 seconds with message content
  void showBanner({
    String? messageContent,
    String? senderName,
    String? conversationId,
    int? otherUserId,
    String? contactAvatarUrl,
    bool isReadonly = false,
  }) {
    // Cancel any existing timer
    _hideTimer?.cancel();

    // Show the banner
    state = state.copyWith(
      isVisible: true,
      lastShownAt: DateTime.now(),
      messageContent: messageContent,
      senderName: senderName,
      conversationId: conversationId,
      otherUserId: otherUserId,
      contactAvatarUrl: contactAvatarUrl,
      isReadonly: isReadonly,
    );

    // Hide after 5 seconds
    _hideTimer = Timer(const Duration(seconds: 3), () {
      state = state.copyWith(isVisible: false);
    });
  }

  /// Hide the banner immediately
  void hideBanner() {
    _hideTimer?.cancel();
    state = state.copyWith(isVisible: false);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }
}

class ActiveConversationNotifier extends StateNotifier<String?> {
  ActiveConversationNotifier() : super(null);

  /// Set the active conversation ID (user is viewing this chat)
  void setActiveConversation(String conversationId) {
    state = conversationId;
  }

  /// Clear the active conversation (user left the chat)
  void clearActiveConversation() {
    state = null;
  }
}
