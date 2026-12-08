import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/chat/models/chat_message.dart';
import 'package:grandMastii/features/chat/models/message_type.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:intl/intl.dart';

/// List-style item for notice messages (not chat bubbles)
class NoticeMessageListItem extends StatelessWidget {
  const NoticeMessageListItem({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: AppColor.primary,
                size: 20,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    message.content.trim().isNotEmpty
                        ? message.content
                        : _getMediaLabel(),
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: Colors.black87, height: 1.4),
                  ),
                  if (message.mediaUrl != null &&
                      message.mediaUrl!.isNotEmpty) ...[
                    SizedBox(height: AppSpacing.sm),
                    _buildMediaPreview(context),
                  ],
                  SizedBox(height: AppSpacing.xs),
                  AppText(
                    DateFormat('MMM d, h:mm a').format(message.timestamp),
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.black54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMediaLabel() {
    switch (message.type) {
      case MessageType.image:
        return '📷 Image';
      case MessageType.audio:
        return '🎤 Voice message';
      case MessageType.video:
        return '🎬 Video';
      default:
        return 'Notice';
    }
  }

  Widget _buildMediaPreview(BuildContext context) {
    if (message.type == MessageType.image &&
        message.mediaUrl != null &&
        message.mediaUrl!.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: message.mediaUrl!,
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            height: 180,
            color: Colors.grey.shade200,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColor.primary,
                ),
              ),
            ),
          ),
          errorWidget: (_, __, ___) => Container(
            height: 120,
            color: Colors.grey.shade200,
            child: Icon(Icons.broken_image_outlined, color: Colors.grey),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
