import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import '../providers/room_socket_provider.dart';

class SendMessageSheet extends ConsumerStatefulWidget {
  const SendMessageSheet({super.key});

  @override
  ConsumerState<SendMessageSheet> createState() => _SendMessageSheetState();
}

class _SendMessageSheetState extends ConsumerState<SendMessageSheet> {
  late final TextEditingController _messageController;
  late final FocusNode _focusNode;
  int? _taggedUserId;
  bool _showMentionList = false;
  String _mentionQuery = '';

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _focusNode = FocusNode();
    _messageController.addListener(_onTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _messageController.text;
    final cursor = _messageController.selection.baseOffset;
    final safeCursor = cursor < 0 ? text.length : cursor;
    final beforeCursor = text.substring(0, safeCursor.clamp(0, text.length));
    final atIndex = beforeCursor.lastIndexOf('@');

    if (atIndex >= 0) {
      final query = beforeCursor.substring(atIndex + 1);
      if (!query.contains(' ') && !query.contains('\n')) {
        if (_showMentionList != true || _mentionQuery != query.toLowerCase()) {
          setState(() {
            _showMentionList = true;
            _mentionQuery = query.toLowerCase();
          });
        }
        return;
      }
    }

    if (_showMentionList || _mentionQuery.isNotEmpty) {
      setState(() {
        _showMentionList = false;
        _mentionQuery = '';
      });
    }

    if (_taggedUserId != null && !text.contains('@')) {
      setState(() => _taggedUserId = null);
    }
  }

  List<RoomMember> _mentionCandidates() {
    final roomState = ref.read(roomSocketProvider).roomState;
    final currentUserId = roomState.currentUserId;
    final members = roomState.members
        .where(
          (m) =>
              m.leftAt == null &&
              !m.isKicked &&
              !m.isBanned &&
              m.userId != currentUserId,
        )
        .toList();

    if (_mentionQuery.isEmpty) return members;

    return members.where((m) {
      final name = m.name.toLowerCase();
      return name.contains(_mentionQuery);
    }).toList();
  }

  void _selectMention(RoomMember member) {
    final text = _messageController.text;
    final cursor = _messageController.selection.baseOffset;
    final safeCursor = cursor < 0 ? text.length : cursor;
    final beforeCursor = text.substring(0, safeCursor.clamp(0, text.length));
    final atIndex = beforeCursor.lastIndexOf('@');
    if (atIndex < 0) return;

    final before = text.substring(0, atIndex);
    final after = text.substring(safeCursor);
    final displayName = member.name.trim().isEmpty
        ? 'User${member.userId}'
        : member.name.trim();
    final mention = '@$displayName ';

    _messageController.value = TextEditingValue(
      text: before + mention + after,
      selection: TextSelection.collapsed(offset: before.length + mention.length),
    );

    setState(() {
      _taggedUserId = member.userId;
      _showMentionList = false;
      _mentionQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final isSending = roomSocketState.isSendingMessage;
    final isGroupChatEnabled =
        roomSocketState.roomState.room?.isGroupChatEnabled ?? true;
    final mentionCandidates = _showMentionList ? _mentionCandidates() : <RoomMember>[];

    if (!isGroupChatEnabled && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.pop();
          showErrorMessage(
            context,
            'Group chat has been disabled for this room by the host.',
          );
        }
      });
    }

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
        decoration: const BoxDecoration(color: AppColor.white),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_showMentionList) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 180),
                child: mentionCandidates.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(AppSpacing.sm),
                        child: AppText(
                          'No users found',
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.textOnWhite.withValues(alpha: 0.6),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: mentionCandidates.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final member = mentionCandidates[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CachedCircleAvatar(
                              imageUrl:
                                  member.avatarUrl ?? kPresetAvatars[0],
                              radius: 16,
                            ),
                            title: AppText(
                              member.name.trim().isEmpty
                                  ? 'User ${member.userId}'
                                  : member.name,
                              style: TextStyles.caption(context),
                            ),
                            onTap: () => _selectMention(member),
                          );
                        },
                      ),
              ),
              AppSpacing.sizedBoxSm,
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    focusNode: _focusNode,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: AppColor.bottomNavDarkBg),
                    decoration: InputDecoration(
                      hintText: 'Type a message... (@ to mention)',
                      hintStyle: TextStyles.caption(context).copyWith(
                        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.5),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(ref, context),
                  ),
                ),
                AppSpacing.sizedBoxSm,
                IconButton(
                  onPressed: isSending
                      ? null
                      : () => _sendMessage(ref, context),
                  icon: const Icon(Icons.send, color: AppColor.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage(WidgetRef ref, BuildContext context) async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final roomSocketState = ref.read(roomSocketProvider);
    final isGroupChatEnabled =
        roomSocketState.roomState.room?.isGroupChatEnabled ?? true;

    if (!isGroupChatEnabled) {
      if (mounted) {
        context.pop();
        showErrorMessage(
          context,
          'Group chat has been disabled for this room by the host.',
        );
      }
      return;
    }

    final roomSocketController = ref.read(roomSocketProvider.notifier);
    await roomSocketController.sendChatMessage(
      message,
      taggedUserId: _taggedUserId,
    );

    if (!mounted) return;
    context.pop();
    _messageController.clear();
    setState(() {
      _taggedUserId = null;
      _showMentionList = false;
      _mentionQuery = '';
    });
  }
}
