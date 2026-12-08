import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/features/bottom_navigation/controller/bottom_nav_controller.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/back_ground_theme.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/app_text.dart';
import '../models/chat_thread.dart';
import '../models/conversation.dart';
import '../providers/conversations_provider.dart';
import '../widgets/chat_tile.dart';
import '../widgets/notice_tile.dart';

class ChatsTab extends ConsumerWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsState = ref.watch(conversationsProvider);
    final conversations = conversationsState.conversations;
    final isLoading = conversationsState.isLoading;
    final error = conversationsState.error;

    // Separate notices and regular chats
    final noticeThreads = conversations
        .where((c) => c.isReadonly)
        .map((conv) => _conversationToChatThread(conv))
        .toList();
    final chatThreads = conversations
        .where((c) => !c.isReadonly)
        .map((conv) => _conversationToChatThread(conv))
        .toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(conversationsProvider.notifier).refresh(),
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsGeometry.only(bottom: AppSpacing.bottomPad(context)),
        child: Column(
          children: [
            // _PrimaryActionCard(
            //   onTap: () {
            //     ref.read(bottomNavControllerProvider.notifier).setIndex(1);
            //   },
            //   title: TranslationKeys.chatVoiceParty.tr(ref),
            //   subtitle: TranslationKeys.chatJumpBackIn.tr(ref),
            //   colors: [Color(0xffffb347), Color(0xffffcc33)],
            //   icon: Icons.mic_none,
            // ),
            // AppSpacing.sizedBoxMd,
            // _PassBanner(ref: ref),
            // AppSpacing.sizedBoxMd,
            if (isLoading && chatThreads.isEmpty && noticeThreads.isEmpty)
              Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!isLoading && chatThreads.isEmpty && noticeThreads.isEmpty)
              NoDataWidget(
                message: 'No conversation available',
                content:
                    'Get connected with peoples! and have a great chat experience.',
              )
            else if (error != null &&
                chatThreads.isEmpty &&
                noticeThreads.isEmpty)
              Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: AppText(
                    error,
                    style: TextStyles.body(context).copyWith(color: Colors.red),
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ChatListHeader(ref: ref),
                  // Notice section - list inside container
                  if (noticeThreads.isNotEmpty) ...[
                    // AppSpacing.sizedBoxMd,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: AppText(
                        'Notices',
                        style: TextStyles.caption(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    AppSpacing.sizedBoxSm,
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: AppColor.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ...noticeThreads.asMap().entries.map((entry) {
                            final index = entry.key;
                            final thread = entry.value;
                            final isLast = index == noticeThreads.length - 1;
                            return Column(
                              children: [
                                NoticeTile(thread: thread, compact: true),
                                if (!isLast)
                                  Divider(
                                    height: 1,
                                    indent: 16,
                                    endIndent: 16,
                                    color: Colors.grey.shade200,
                                  ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                  ],
                  // Chats section
                  if (chatThreads.isNotEmpty) ...[
                    if (noticeThreads.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: AppText(
                          'Chats',
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.bottomNavDarkBg,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    if (noticeThreads.isNotEmpty) AppSpacing.sizedBoxSm,
                    ...chatThreads.map((thread) => ChatTile(thread: thread)),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Convert Conversation to ChatThread for UI display
  ChatThread _conversationToChatThread(Conversation conversation) {
    // Format time
    String timeStr = '';
    if (conversation.lastMessageAt != null) {
      final now = DateTime.now();
      final messageTime = conversation.lastMessageAt!;
      final difference = now.difference(messageTime);

      if (difference.inDays == 0) {
        // Today - show time
        timeStr = DateFormat('h:mm a').format(messageTime);
      } else if (difference.inDays == 1) {
        // Yesterday
        timeStr = 'Yesterday';
      } else if (difference.inDays < 7) {
        // This week - show day name
        timeStr = DateFormat('EEEE').format(messageTime);
      } else {
        // Older - show date
        timeStr = DateFormat('MM/dd/yyyy').format(messageTime);
      }
    }

    // Get participant name and avatar (notice chats use conversation_name, other_participant is null)
    final participantName = conversation.displayName;
    final participantAvatar = conversation.otherParticipantAvatar;
    final avtar = conversation.otherParticipantAvatar;
    return ChatThread(
      id: conversation.id,
      title: participantName,
      message: conversation.lastMessageText ?? '',
      time: timeStr,
      unreadCount: conversation.unreadCount,
      icon: avtar ?? '',
      backgroundColor: _getColorForConversation(conversation.id),
      trailingImage: participantAvatar,
      isOfficial: conversation.isReadonly, // Notice chats show as official
      otherUserId: conversation.otherParticipantId,
      isReadonly: conversation.isReadonly,
    );
  }

  /// Generate a consistent color for a conversation based on its ID
  Color _getColorForConversation(String id) {
    final colors = [
      Color(0xffffc1c1),
      Color(0xfffdd280),
      Color(0xffa5b4ff),
      Color(0xffb58dff),
      Color(0xffffb347),
    ];
    final hash = id.hashCode;
    return colors[hash.abs() % colors.length];
  }
}

// Removed hardcoded chat threads - now using real data from provider

class ChatListHeader extends ConsumerWidget {
  const ChatListHeader({super.key, required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleStyle = TextStyles.heading4(context);

    return Container(
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  TranslationKeys.chatChatlist.tr(ref),
                  style: titleStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  TranslationKeys.chatOfficial.tr(ref),
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.black),
                ),
              ],
            ),
          ),
          _FilterTag(
            label: TranslationKeys.chatAll.tr(ref),
            isActive: true,
            ref: ref,
          ),
          // SizedBox(width: AppSpacing.sm),
          // _FilterTag(label: TranslationKeys.chatUnread.tr(ref), ref: ref),
        ],
      ),
    );
  }
}

class _FilterTag extends ConsumerWidget {
  const _FilterTag({
    required this.label,
    required this.ref,
    this.isActive = false,
  });

  final String label;
  final WidgetRef ref;
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isActive
            ? AppColor.primary.withValues(alpha: .12)
            : AppColor.bottomNavDarkBg.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? AppColor.primary
              : Colors.white.withValues(alpha: 0.3),
        ),
      ),
      child: AppText(
        label,
        style: TextStyles.body(context).copyWith(
          fontSize: 12,
          color: isActive
              ? AppColor.primary
              : Colors.white.withValues(alpha: 0.8),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PrimaryActionCard extends StatelessWidget {
  const _PrimaryActionCard({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
        ),

        height: 90,
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColor.white, size: 26),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    title,
                    style: TextStyles.heading4(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                  AppText(
                    subtitle,
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: AppColor.white.withValues(alpha: .85)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _PassBanner extends ConsumerWidget {
  const _PassBanner({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
      ),

      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xffffb347), Color(0xffff6b6b)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                  TranslationKeys.chatPass.tr(ref),
                  style: TextStyles.heading2(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppText(
                  TranslationKeys.chatUnlockVipBenefits.tr(ref),
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.white.withValues(alpha: .9)),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.workspace_premium_rounded,
            color: Colors.white,
            size: 48,
          ),
        ],
      ),
    );
  }
}
