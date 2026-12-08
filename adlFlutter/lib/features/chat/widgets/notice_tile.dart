import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import '../models/chat_thread.dart';

/// Notice tile - list-style for notices (inside list or standalone)
class NoticeTile extends StatelessWidget {
  const NoticeTile({super.key, required this.thread, this.compact = false});

  final ChatThread thread;
  /// When true, used inside list - no outer margin/shadow
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          RoutePath.chatDetail,
          extra: {
            'conversationId': thread.id,
            'otherUserId': thread.otherUserId ?? 0,
            'contactName': thread.title,
            'contactAvatarUrl': thread.trailingImage,
            'isReadonly': true,
          },
        );
      },
      child: Container(
        margin: compact ? EdgeInsets.zero : EdgeInsets.symmetric(horizontal: 20),
        padding: compact
            ? EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm)
            : EdgeInsets.all(AppSpacing.md),
        decoration: compact
            ? null
            : BoxDecoration(
                color: AppColor.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notice icon
            Container(
              width: compact ? 36 : 44,
              height: compact ? 36 : 44,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(compact ? 8 : 10),
              ),
              child: Icon(
                Icons.notifications_active_rounded,
                color: AppColor.primary,
                size: compact ? 20 : 24,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          thread.title,
                          style: TextStyles.body(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppText(
                        thread.time,
                        style: TextStyles.caption(context).copyWith(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  if (thread.message.isNotEmpty) ...[
                    SizedBox(height: AppSpacing.xs),
                    AppText(
                      thread.message,
                      style: TextStyles.caption(context).copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (thread.unreadCount > 0) ...[
                    SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: AppText(
                        '${thread.unreadCount} unread',
                        style: TextStyles.caption(context).copyWith(
                          fontSize: 10,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade500,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
