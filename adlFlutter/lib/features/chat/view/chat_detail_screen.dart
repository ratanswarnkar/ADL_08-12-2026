import 'dart:async';
import 'package:grandMastii/core/api/services/media_service.dart';
import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/agency/my_agency/providers/join_agency_provider.dart';
import 'package:grandMastii/features/agency/my_agency/utils/agency_navigation.dart';
import 'package:grandMastii/features/chat/models/message_type.dart';
import 'package:grandMastii/features/chat/providers/chat_provider.dart';
import 'package:grandMastii/features/chat/providers/chat_state.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/features/chat/widgets/message_bubble.dart';
import 'package:grandMastii/features/chat/widgets/notice_message_list_item.dart';
import 'package:grandMastii/features/chat/widgets/voice_recording_sheet.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/core/connectivity/conversation_update_banner_provider.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:grandMastii/shared/widgets/loading_interaction_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String contactName;
  final String? contactAvatarUrl;
  final String conversationId;
  final int otherUserId;

  /// Notice chats: user can only view messages, not send (read-only)
  final bool isReadonly;

  const ChatDetailScreen({
    super.key,
    required this.contactName,
    this.contactAvatarUrl,
    required this.conversationId,
    required this.otherUserId,
    this.isReadonly = false,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() =>
      _ChatDetailScreenEnhancedState();
}

class _ChatDetailScreenEnhancedState extends ConsumerState<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _typingDebounceTimer;
  bool _isTyping = false;
  int _lastMessageCount = 0;
  bool _isInitialLoad = true;

  // Store chat controller reference for safe use in dispose
  late final ChatController _chatController;
  late final ActiveConversationNotifier _activeConversationNotifier;
  bool _openingAgencyInvite = false;

  Future<void> _applyAgencyInvite(int agencyId) async {
    if (agencyId <= 0 || _openingAgencyInvite) return;
    _openingAgencyInvite = true;

    final currentUser = ref.read(localUserProvider).value;
    if (currentUser == null) {
      _openingAgencyInvite = false;
      if (mounted) showErrorMessage(context, 'Please login again');
      return;
    }

    if (userHasAgency(currentUser)) {
      _openingAgencyInvite = false;
      if (mounted) {
        showErrorMessage(context, 'You already belong to an agency');
      }
      return;
    }

    try {
      final joinNotifier = ref.read(joinAgencyProvider.notifier);
      joinNotifier.reset();
      await joinNotifier.joinAgency(
        userId: currentUser.id,
        agencyId: agencyId,
        type: 'invited',
      );
      if (!mounted) return;

      final joinState = ref.read(joinAgencyProvider);
      if (joinState.isSubmitted) {
        showSuccessMessage(
          context,
          joinState.message ?? 'Join request sent successfully',
        );
        await refreshAgencyAndReturnToProfile(
          context,
          ref,
          agencyId: agencyId,
        );
      } else {
        showErrorMessage(
          context,
          joinState.error ?? 'Failed to send join request',
        );
      }
    } catch (_) {
      if (mounted) {
        showErrorMessage(context, 'Failed to send join request');
      }
    } finally {
      _openingAgencyInvite = false;
    }
  }

  @override
  void initState() {
    super.initState();
    // Store provider references for safe use in dispose
    _chatController = ref.read(chatProvider(widget.conversationId).notifier);
    _activeConversationNotifier = ref.read(activeConversationProvider.notifier);

    // Set this conversation as active (user is viewing it)
    // Delay to avoid modifying provider during widget initialization
    Future(() {
      _activeConversationNotifier.setActiveConversation(widget.conversationId);
    });

    _setupScrollListener();
    _updateProviderVisibility(true);
  }

  /// Setup scroll listener to track if user is at bottom
  void _setupScrollListener() {
    _scrollController.addListener(() {
      final position = _scrollController.position;
      final isAtBottom = position.pixels >= position.maxScrollExtent - 50.0;

      final chatController = ref.read(
        chatProvider(widget.conversationId).notifier,
      );
      chatController.updateScrollPosition(isAtBottom);
    });
  }

  @override
  void dispose() {
    debugPrint(
      '🧹 [CHAT DETAIL SCREEN] Disposing chat screen for conversation: ${widget.conversationId}',
    );

    // Clear active conversation (user left the chat)
    // Delay to avoid modifying provider during widget disposal
    Future(() {
      _activeConversationNotifier.clearActiveConversation();
    });

    // Update provider visibility before cleanup (safely)
    _updateProviderVisibilitySafe(false);

    // Note: Socket cleanup is now handled by ChatController.dispose()
    // to avoid conflicts between screen and provider lifecycles

    _messageController.dispose();
    _scrollController.dispose();
    _typingDebounceTimer?.cancel();
    super.dispose();
  }

  /// Handle new message - auto-scroll if user is at bottom
  void _handleNewMessage(ChatState state) {
    if (state.messages.length > _lastMessageCount) {
      _lastMessageCount = state.messages.length;

      // Only auto-scroll if user is at bottom
      if (state.isUserAtBottom && !_isInitialLoad) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom(animate: true);
        });
      }

      _isInitialLoad = false;
    }
  }

  /// Scroll to bottom (WhatsApp-like behavior)
  void _scrollToBottom({bool animate = false}) {
    if (!_scrollController.hasClients) return;

    if (animate) {
      _scrollController.animateTo(
        0.0, // In reverse ListView, 0.0 is bottom
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    } else {
      // No animation on initial load
      _scrollController.jumpTo(0.0);
    }
  }

  /// Send message
  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final chatController = ref.read(
      chatProvider(widget.conversationId).notifier,
    );
    chatController.sendMessage(text);

    _messageController.clear();
    _stopTyping();

    // Always scroll when user sends message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom(animate: true);
    });
  }

  /// Pick and send image
  Future<void> _pickAndSendImage(ImageSource source) async {
    try {
      final imageFile = await ChatMediaService.instance.pickChatImage(
        context: context,
        ref: ref,
        source: source,
      );

      if (imageFile != null) {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );

        // Upload to Cloudinary
        final mediaUrl = await ChatMediaService.instance.uploadChatImage(
          imageFile.path,
          widget
              .otherUserId, // Using otherUserId as sender ID for folder structure
        );

        // Hide loading
        if (Navigator.canPop(context)) {
          context.pop();
        }

        if (mediaUrl != null) {
          // Send media message
          final chatController = ref.read(
            chatProvider(widget.conversationId).notifier,
          );
          await chatController.sendMediaMessage(
            mediaUrl: mediaUrl,
            mediaType: MessageType.image,
            fileName: imageFile.name,
          );
        } else {
          showErrorMessage(context, 'Failed to upload image');
        }
      }
    } catch (e) {
      // Hide loading if still showing
      if (Navigator.canPop(context)) {
        context.pop();
      }
      showErrorMessage(context, 'Failed to pick image');
    }
  }

  /// Show voice recording modal sheet
  void _showVoiceRecordingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceRecordingSheet(
        onSend: (audioUrl) async {
          // Send voice message
          final chatController = ref.read(
            chatProvider(widget.conversationId).notifier,
          );
          await chatController.sendMediaMessage(
            mediaUrl: audioUrl,
            mediaType: MessageType.audio,
            fileName: 'Voice message',
          );
          Navigator.pop(context);
        },
        onCancel: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  /// Show image picker options
  void _showImagePickerOptions() {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (context) {
        return InsetBottomSheetOverlay(
          widget: [
            AppGradientText(
              'Select file from',
              gradientType: AppGradientType.gold,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              // style: TextStyles.heading4(context).copyWith(color: Colors.black),
            ),
            AppSpacing.sizedBoxMd,
            GestureDetector(
              onTap: () {
                context.pop();
                _pickAndSendImage(ImageSource.gallery);
              },
              child: Container(
                height: 60,
                width: double.infinity,
                alignment: Alignment.center,

                child: AppText(
                  'Gallery',
                  style: TextStyles.body(context).copyWith(color: Colors.black),
                ),
              ),
            ),
            Divider(thickness: .5, color: Colors.grey),
            GestureDetector(
              onTap: () {
                context.pop();
                _pickAndSendImage(ImageSource.camera);
              },
              child: Container(
                height: 60,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: AppText(
                  'Camera',
                  style: TextStyles.body(context).copyWith(color: Colors.black),
                ),
              ),
            ),
            AppSpacing.sizedBoxMd,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: AppButton(
                text: 'Cancel',
                isEnabled: true,
                onPressed: context.pop,
                color: Colors.grey,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Handle typing indicator with debounce
  void _onTextChanged(String text) {
    if (text.isEmpty) {
      _stopTyping();
      return;
    }

    if (!_isTyping) {
      _isTyping = true;
      final chatController = ref.read(
        chatProvider(widget.conversationId).notifier,
      );
      chatController.sendTypingIndicator(true);
    }

    // Reset debounce timer
    _typingDebounceTimer?.cancel();
    _typingDebounceTimer = Timer(const Duration(seconds: 3), () {
      _stopTyping();
    });
  }

  /// Stop typing indicator
  void _stopTyping() {
    if (_isTyping) {
      _isTyping = false;
      final chatController = ref.read(
        chatProvider(widget.conversationId).notifier,
      );
      chatController.sendTypingIndicator(false);
    }
    _typingDebounceTimer?.cancel();
  }

  bool isUploadingMedia = false;
  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final chatState = ref.watch(chatProvider(widget.conversationId));
    final chatController = ref.read(
      chatProvider(widget.conversationId).notifier,
    );

    // Handle new messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleNewMessage(chatState);
    });

    return LoadingInteractionOverlay(
      isBlocking: isUploadingMedia,
      showIndicator: isUploadingMedia,
      showGlassBarrier: isUploadingMedia,
      child: Scaffold(
        backgroundColor: AppColor.white,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(chatState),
        body: Column(
          children: [
            Expanded(child: _buildMessageList(chatState, chatController)),
            if (!widget.isReadonly) _buildTypingIndicator(chatState),
            if (!widget.isReadonly) _buildMessageInput(chatController),
            // if (!widget.isReadonly) _buildBottomActionBar(),
            SizedBox(height: AppSpacing.bottomPad(context)),
          ],
        ),
      ),
    );
  }

  /// Build app bar with presence status
  PreferredSizeWidget _buildAppBar(ChatState state) {
    final otherUserId = widget.otherUserId;
    // final presence = state.userPresences[otherUserId];
    // final isOnline = presence?.isOnline ?? false;
    final isTyping = state.typingUsers[otherUserId] ?? false;

    return AppBar(
      elevation: 0,
      backgroundColor: AppColor.primary.withValues(alpha: 0.6),
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      leading: AppBarBackButton(),
      title: Row(
        children: [
          if (widget.contactAvatarUrl != null &&
              widget.contactAvatarUrl!.trim().isNotEmpty &&
              widget.contactAvatarUrl!.startsWith('http'))
            CachedCircleAvatar(
              imageUrl: widget.contactAvatarUrl!,
              radius: AspectSize.scale(context, 18),
              emptyIcon: widget.isReadonly ? Icons.notifications : Icons.person,
            )
          else
            CircleAvatar(
              radius: AspectSize.scale(context, 18),
              backgroundColor: AppColor.primary.withValues(alpha: 0.2),
              child: Icon(
                widget.isReadonly ? Icons.notifications : Icons.person,
                color: AppColor.primary,
                size: 20,
              ),
            ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  widget.contactName,
                  style: TextStyles.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700, color: Colors.white),
                ),
                if (isTyping)
                  AppText(
                    'typing...',
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                // else
                //   AppText(
                //     isOnline ? 'online' : 'offline',
                //     style: TextStyles.caption(context).copyWith(
                //       color: isOnline ? Colors.green : Colors.grey.shade600,
                //     ),
                //   ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // IconButton(
        //   icon: Icon(Icons.person_add_alt_1, color: Colors.black87),
        //   onPressed: () {},
        // ),
        // IconButton(
        //   icon: Icon(Icons.more_vert, color: Colors.black87),
        //   onPressed: () {},
        // ),
        SizedBox(width: AppSpacing.xs),
      ],
    );
  }

  /// Build message list - list style for notices, chat bubbles for regular chat
  Widget _buildMessageList(ChatState state, ChatController controller) {
    if (state.status == ChatStatus.loading && state.messages.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (state.status == ChatStatus.error && state.messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey),
            SizedBox(height: AppSpacing.md),
            AppText(
              state.errorMessage ?? 'Failed to load messages',
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.black.withValues(alpha: 0.7)),
            ),
            SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => controller.refresh(),
              child: AppText('Retry'),
            ),
          ],
        ),
      );
    }

    // Notice: list format (oldest first)
    if (widget.isReadonly) {
      return _buildNoticeList(state, controller);
    }

    // Chat: bubble format (newest at bottom)
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      itemCount: state.messages.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.messages.length) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final reversedIndex = state.messages.length - 1 - index;
        final message = state.messages[reversedIndex];
        final currentUserId = state.currentUserId ?? 0;
        final isFromMe = message.isFromMe(currentUserId);
        final showAvatar =
            reversedIndex == state.messages.length - 1 ||
            state.messages[reversedIndex + 1].senderId != message.senderId;

        return MessageBubble(
          message: message,
          showAvatar: showAvatar && !isFromMe,
          currentUserId: currentUserId,
          onRoomShareTap: (roomCode) {
            context.push(
              RoutePath.voicePartyScreen,
              extra: {'roomCode': roomCode},
            );
          },
          onAgencyInviteTap: (agencyId) => _applyAgencyInvite(agencyId),
        );
      },
    );
  }

  /// Notice list - list format with dividers
  Widget _buildNoticeList(ChatState state, ChatController controller) {
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;
    return ListView.builder(
      controller: _scrollController,
      reverse: false, // Oldest first, newest at bottom
      padding: EdgeInsets.only(
        top: topPadding + AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      itemCount: state.messages.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.messages.length) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final message = state.messages[index];
        return NoticeMessageListItem(message: message);
      },
    );
  }

  /// Build typing indicator
  Widget _buildTypingIndicator(ChatState state) {
    final otherUserId = widget.otherUserId;
    final isTyping = state.typingUsers[otherUserId] ?? false;

    if (!isTyping) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          SizedBox(width: AppSpacing.md),
          AppText(
            '${widget.contactName} is typing...',
            style: TextStyles.caption(context).copyWith(
              color: Colors.black.withValues(alpha: 0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  /// Build message input field
  Widget _buildMessageInput(ChatController controller) {
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              onChanged: _onTextChanged,
              decoration: InputDecoration(
                constraints: BoxConstraints(maxHeight: ScreenSize.height / 8),
                fillColor: AppColor.bottomNavDarkBg.withValues(alpha: 0.5),
                filled: true,
                hintText: TranslationKeys.chatTypeMessage.tr(ref),
                hintStyle: TextStyles.body(
                  context,
                ).copyWith(color: Colors.white.withValues(alpha: 0.6)),
                border: fieldBorder,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                focusedBorder: fieldBorder,
                enabledBorder: fieldBorder,
                disabledBorder: fieldBorder,
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.photo_library,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      onPressed: () {
                        _showImagePickerOptions();
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.mic, color: Colors.blue.shade700),
                      onPressed: () {
                        _buildVoiceRecordingButton();
                      },
                    ),
                  ],
                ),

                // IconButton(
                //   icon: Icon(
                //     Icons.emoji_emotions_outlined,
                //     color: Colors.white.withValues(alpha: 0.7),
                //   ),
                //   onPressed: () {},
                // ),
                counterText: '',
              ),
              style: TextStyles.body(context).copyWith(color: Colors.white),
              maxLines: null,
              maxLength: 300,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColor.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward, color: AppColor.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  /// Update provider about screen visibility for efficiency optimization
  void _updateProviderVisibility(bool isVisible) {
    try {
      _chatController.updateScreenVisibility(isVisible);
    } catch (e) {
      // Provider might not be available during dispose
      debugPrint('⚠️ Could not update provider visibility: $e');
    }
  }

  /// Safe version for dispose - avoids potential ref issues
  void _updateProviderVisibilitySafe(bool isVisible) {
    try {
      _chatController.updateScreenVisibility(isVisible);
    } catch (e) {
      // Silently ignore - visibility tracking is not critical during dispose
      // The provider will be disposed anyway, making this moot
    }
  }

  /// Build bottom action bar
  Widget _buildBottomActionBar() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        // vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildVoiceRecordingButton(),
          _buildAction(
            Icons.photo_library,
            Colors.blue.shade700,
            onTap: _showImagePickerOptions,
          ),
          _buildAction(Icons.help_outline, Colors.blue.shade700),
          _buildAction(Icons.card_giftcard, Colors.red.shade400),
          _buildLockedAction(Icons.phone, Colors.grey.shade400),
        ],
      ),
    );
  }

  Widget _buildAction(IconData icon, Color color, {VoidCallback? onTap}) {
    return IconButton(
      icon: Icon(icon, color: color, size: 24),
      onPressed: onTap ?? () {},
    );
  }

  Widget _buildVoiceRecordingButton() {
    return IconButton(
      icon: Icon(Icons.mic, color: Colors.blue.shade700, size: 24),
      onPressed: _showVoiceRecordingSheet,
    );
  }

  Widget _buildLockedAction(IconData icon, Color color) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Icon(icon, color: color, size: 24),
        Positioned(
          top: -4,
          right: -4,
          child: Container(
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.lock, size: 10, color: Colors.grey.shade700),
          ),
        ),
      ],
    );
  }
}
