import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/agency/my_agency/providers/join_agency_provider.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/message_delivery_state.dart';
import 'package:grandMastii/features/chat/models/message_type.dart';
import 'package:grandMastii/features/chat/utils/agency_share_utils.dart';
import 'package:grandMastii/features/chat/utils/room_share_utils.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/audio_player_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MessageBubble extends ConsumerWidget {
  final ChatMessage message;
  final bool showAvatar;
  final int? currentUserId;

  /// Called when user taps a room share message (passes room code)
  final void Function(String roomCode)? onRoomShareTap;

  /// Called when user taps an agency invite message (passes agency id)
  final void Function(int agencyId)? onAgencyInviteTap;

  const MessageBubble({
    super.key,
    required this.message,
    this.showAvatar = true,
    this.currentUserId,
    this.onRoomShareTap,
    this.onAgencyInviteTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFromMe = currentUserId != null
        ? message.isFromMe(currentUserId!)
        : false;

    if (isFromMe) {
      return _buildSentMessage(context, ref);
    } else {
      return _buildReceivedMessage(context, ref);
    }
  }

  Widget _buildBubbleContainer({
    required BuildContext context,
    required Widget child,
    required bool isSent,
  }) {
    final roomCode = onRoomShareTap != null
        ? extractRoomCodeFromShareMessage(message.content)
        : null;
    final container = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.7,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isSent ? AppColor.primary : AppColor.gold,
        borderRadius: isSent
            ? BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(4),
              )
            : BorderRadius.only(
                bottomLeft: Radius.circular(4),
                topRight: Radius.circular(20),
                topLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
        border: isSent
            ? null
            : Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      child: child,
    );
    if (roomCode != null && onRoomShareTap != null) {
      return GestureDetector(
        onTap: () => onRoomShareTap!(roomCode),
        child: container,
      );
    }
    return container;
  }

  Widget _buildSentMessage(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBubbleContainer(
                  context: context,
                  isSent: true,
                  child: _buildMessageContent(
                    context,
                    ref,
                    message,
                    isSent: true,
                  ),
                ),
                // Message timestamp
                SizedBox(height: AppSpacing.xs),
                // Reactions (if any)
                if (message.reactionCount > 0) ...[
                  SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.favorite_outline,
                              size: 20,
                              color: Colors.pink.shade400,
                            ),
                            SizedBox(width: 4),
                            AppText(
                              '${message.reactionCount}',
                              style: TextStyles.caption(context).copyWith(
                                fontSize: 12,
                                color: Colors.pink.shade400,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                // Delivery status indicator
                SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildMessageTimestamp(context, message.timestamp),
                    AppSpacing.sizedBoxXs,
                    _buildDeliveryStatus(context, ref),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceivedMessage(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBubbleContainer(
                  context: context,
                  isSent: false,
                  child: _buildMessageContent(
                    context,
                    ref,
                    message,
                    isSent: false,
                  ),
                ),
                // Message timestamp
                SizedBox(height: AppSpacing.xs),
                _buildMessageTimestamp(context, message.timestamp),
                if (message.reactionCount > 0) ...[
                  SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.favorite_outline,
                              size: 20,
                              color: Colors.pink.shade400,
                            ),
                            SizedBox(width: 4),
                            AppText(
                              '${message.reactionCount}',
                              style: TextStyles.caption(context).copyWith(
                                fontSize: 12,
                                color: Colors.pink.shade400,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build message content (text or media)
  Widget _buildMessageContent(
    BuildContext context,
    WidgetRef ref,
    ChatMessage message, {
    required bool isSent,
  }) {
    final textColor = isSent ? Colors.white : Colors.black87;

    // If message has media URL, show media
    if (message.mediaUrl != null && message.mediaUrl!.isNotEmpty) {
      switch (message.type) {
        case MessageType.image:
          final imgUrl = message.mediaUrl!;
          final isValidUrl = imgUrl.startsWith('http');
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image - skip loading if URL invalid to avoid infinite spinner
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: isValidUrl
                    ? CachedNetworkImage(
                        imageUrl: imgUrl,
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 200,
                          height: 200,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 200,
                          height: 200,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      )
                    : Container(
                        width: 200,
                        height: 200,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
              ),
              // Caption if exists
              if (message.content.isNotEmpty) ...[
                const SizedBox(height: 4),
                AppText(
                  message.content,
                  style: TextStyles.body(context).copyWith(color: textColor),
                ),
              ],
            ],
          );

        case MessageType.audio:
          if (message.mediaUrl != null && message.mediaUrl!.isNotEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Audio player widget
                Container(
                  constraints: BoxConstraints(maxWidth: 250),
                  child: AudioPlayerWidget(
                    audioUrl: message.mediaUrl,
                    duration: Duration(
                      seconds: 10,
                    ), // Fallback duration for voice messages
                    backgroundColor: isSent
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.grey.shade100,
                    textColor: textColor,
                    accentColor: isSent
                        ? Colors.grey.shade100
                        : AppColor.primary,
                  ),
                ),
                // Caption if exists
                if (message.content.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  AppText(
                    message.content,
                    style: TextStyles.body(context).copyWith(color: textColor),
                  ),
                ],
              ],
            );
          } else {
            // Fallback for audio messages without URL
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.audiotrack, color: Colors.grey.shade700),
                      const SizedBox(width: 8),
                      AppText(
                        'Voice message',
                        style: TextStyles.body(context).copyWith(
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                // Caption if exists
                if (message.content.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  AppText(
                    message.content,
                    style: TextStyles.body(context).copyWith(color: textColor),
                  ),
                ],
              ],
            );
          }

        default:
          // For other media types or unknown, show text
          return AppText(
            message.content.isNotEmpty ? message.content : 'Media message',
            style: TextStyles.body(context).copyWith(color: textColor),
          );
      }
    }
    // Agency invite card with Join button
    final agencyId = extractAgencyIdFromInviteMessage(message.content);
    if (agencyId != null && isAgencyInviteMessage(message.content)) {
      return _buildAgencyInviteContent(
        context,
        ref,
        agencyId: agencyId,
        isSent: isSent,
        textColor: textColor,
      );
    }

    // Default text message
    return AppText(
      message.content,
      style: TextStyles.body(context).copyWith(color: textColor),
    );
  }

  Widget _buildAgencyInviteContent(
    BuildContext context,
    WidgetRef ref, {
    required int agencyId,
    required bool isSent,
    required Color textColor,
  }) {
    final agencyName =
        extractAgencyNameFromInviteMessage(message.content) ?? 'Agency';
    final agencyCode = extractAgencyCodeFromInviteMessage(message.content);
    final joinState = ref.watch(joinAgencyProvider);
    final isJoining = joinState.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.apartment_rounded,
              size: 18,
              color: textColor,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: AppText(
                'Agency Invite',
                style: TextStyles.caption(context).copyWith(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppText(
          agencyName,
          style: TextStyles.body(context).copyWith(
            color: textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (agencyCode != null && agencyCode.isNotEmpty) ...[
          const SizedBox(height: 2),
          AppText(
            'Code: $agencyCode',
            style: TextStyles.caption(context).copyWith(
              color: textColor.withValues(alpha: 0.85),
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (!isSent && onAgencyInviteTap != null)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isJoining
                  ? null
                  : () => onAgencyInviteTap!(agencyId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppColor.primary.withValues(alpha: 0.6),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isJoining
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Join Agency',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          )
        else
          AppText(
            isSent ? 'Invite sent' : 'Open to join this agency',
            style: TextStyles.caption(context).copyWith(
              color: textColor.withValues(alpha: 0.8),
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  /// Build message timestamp with smart formatting
  Widget _buildMessageTimestamp(BuildContext context, DateTime timestamp) {
    // Convert UTC timestamp to local time
    final localTimestamp = timestamp.toLocal();
    final now = DateTime.now();

    // Check if message is less than 1 minute old
    final difference = now.difference(localTimestamp);
    if (difference.inMinutes < 1) {
      return AppText(
        'now',
        style: TextStyles.caption(
          context,
        ).copyWith(fontSize: 10, color: Colors.grey.shade600),
      );
    }

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(
      localTimestamp.year,
      localTimestamp.month,
      localTimestamp.day,
    );

    // Helper function to format time in 12-hour format
    String formatTime(DateTime time) {
      final hour = time.hour == 0
          ? 12
          : (time.hour > 12 ? time.hour - 12 : time.hour);
      final minute = time.minute.toString().padLeft(2, '0');
      final period = time.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }

    String timeText;
    if (messageDate == today) {
      timeText = 'Today ${formatTime(localTimestamp)}';
    } else if (messageDate == yesterday) {
      timeText = 'Yesterday ${formatTime(localTimestamp)}';
    } else {
      // For older messages, show date and time
      final monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      timeText =
          '${localTimestamp.day} ${monthNames[localTimestamp.month - 1]} ${formatTime(localTimestamp)}';
    }

    return AppText(
      timeText,
      style: TextStyles.caption(
        context,
      ).copyWith(fontSize: 10, color: Colors.grey.shade200),
    );
  }

  /// Build delivery status indicator
  Widget _buildDeliveryStatus(BuildContext context, WidgetRef ref) {
    switch (message.deliveryState) {
      case MessageDeliveryState.sending:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
            SizedBox(width: 4),
            AppText(
              'Sending',
              style: TextStyles.caption(
                context,
              ).copyWith(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        );

      case MessageDeliveryState.sent:
        return Icon(Icons.done, size: 14, color: Colors.grey.shade600);

      case MessageDeliveryState.delivered:
        return Icon(Icons.done_all, size: 14, color: Colors.grey.shade600);

      case MessageDeliveryState.read:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.done_all, size: 14, color: Colors.blue.shade300),
            SizedBox(width: 4),
            AppText(
              'Read',
              style: TextStyles.caption(
                context,
              ).copyWith(fontSize: 10, color: Colors.blue.shade600),
            ),
          ],
        );

      case MessageDeliveryState.failed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 14, color: Colors.red.shade600),
            SizedBox(width: 4),
            AppText(
              'Failed',
              style: TextStyles.caption(
                context,
              ).copyWith(fontSize: 10, color: Colors.red.shade600),
            ),
          ],
        );
    }
  }
}
