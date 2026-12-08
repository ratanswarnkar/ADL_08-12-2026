import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import '../providers/live_chat_provider.dart';

class LiveSendMessageSheet extends ConsumerStatefulWidget {
  final String roomName; // Socket Room ID (Live ID)
  const LiveSendMessageSheet({super.key, required this.roomName});

  @override
  ConsumerState<LiveSendMessageSheet> createState() =>
      _LiveSendMessageSheetState();
}

class _LiveSendMessageSheetState extends ConsumerState<LiveSendMessageSheet> {
  late final TextEditingController _messageController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _focusNode = FocusNode();

    // Auto-focus keyboard on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.only(
          top: AppSpacing.sm,
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context) + AppSpacing.md,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A), // Dark theme for Live
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                style: TextStyles.caption(
                  context,
                ).copyWith(color: Colors.black),
                decoration: InputDecoration(
                  hintText: 'Say something...',
                  // 🔥 FIX: Hint color bhi light kiya
                  hintStyle: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.black26),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSend(),
              ),
            ),
            IconButton(
              onPressed: _handleSend,
              icon: const Icon(Icons.send, color: AppColor.gold),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSend() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final user = ref.read(localUserProvider).value;
    if (user == null) return;

    // 🔥 Live Chat Provider call
    ref
        .read(liveChatProvider.notifier)
        .sendMessage(
          userId: user.id.toString(),
          liveId: widget.roomName,
          message: message,
          userName: user.name ?? 'User',
          // 🔥 FIX: avatarUrl ki jagah image use kiya jo project me hai
          userImage: user.avatarUrl,
          type: 'text', // Default text message
        );

    _messageController.clear();
    Navigator.pop(context); // Message bhejte hi sheet band
  }
}
