import 'dart:developer' as developer;

import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/blocked_user.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen showing blocked users with option to unblock them
class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final blockedUsers = roomState.blockedUsers;

    // Debug: Log blocked users count
    developer.log('🚫 BlockedUsersScreen - Blocked users count: ${blockedUsers.length}');
    developer.log('🚫 Room state blockedUsers reference: ${blockedUsers.hashCode}');
    if (blockedUsers.isNotEmpty) {
      developer.log('🚫 Blocked users: ${blockedUsers.map((b) => '${b.name}(ID:${b.userId})').join(', ')}');
    } else {
      developer.log('🚫 Empty blocked users list - should show "No blocked users"');
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        // constraints: BoxConstraints(
        //   maxHeight: MediaQuery.of(context).size.height * 0.7,
        // ),
        decoration: BoxDecoration(
          color: AppColor.bottomNavDarkBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'Blocked Users (${blockedUsers.length})',
                    style: TextStyles.heading4(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColor.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: blockedUsers.isEmpty
                  ? Center(
                      child: AppText(
                        'No blocked users',
                        style: TextStyles.body(context).copyWith(
                          color: AppColor.white.withValues(alpha: 0.7),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: blockedUsers.length,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemBuilder: (context, index) {
                        final blockedUser = blockedUsers[index];
                        return _buildBlockedUserItem(context, blockedUser, ref);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockedUserItem(BuildContext context, BlockedUser blockedUser, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CachedCircleAvatar(
            imageUrl: blockedUser.avatarUrl ?? '',
            radius: 25,
            errorWidget: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.primary.withValues(alpha: 0.3),
              ),
              child: Icon(
                Icons.person,
                size: 20,
                color: AppColor.white,
              ),
            ),
            placeholder: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[600],
              ),
              child: const Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.sizedBoxMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  blockedUser.name,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppText(
                  'Blocked ${blockedUser.createdAt.toLocal().toString().split('.')[0]}',
                  style: TextStyles.caption2(context).copyWith(
                    color: AppColor.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          // Unblock button
          if (ref.read(roomSocketProvider).roomState.canCurrentUserUnblock())
            Container(
              margin: const EdgeInsets.only(left: 4),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showUnblockDialog(context, ref, blockedUser),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.green.shade700,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showUnblockDialog(BuildContext context, WidgetRef ref, BlockedUser blockedUser) {
    context.showIOSConfirmationDialog(
      title: 'Unblock User',
      message: 'Are you sure you want to unblock ${blockedUser.name}?',
      confirmText: 'Unblock',
      cancelText: 'Cancel',
      onConfirm: () => _handleUnblockUser(context, ref, blockedUser),
    );
  }

  Future<void> _handleUnblockUser(BuildContext context, WidgetRef ref, BlockedUser blockedUser) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .blockUnblockUser(userId: blockedUser.userId, status: 0); // 0 = unblock

    if (!context.mounted) return;

    if (success) {
      showSuccessMessage(context, '${blockedUser.name} has been unblocked');
    } else {
      final error = ref.read(roomSocketProvider).errorMessage ?? 'Failed to unblock user';
      showErrorMessage(context, error);
    }
  }
}