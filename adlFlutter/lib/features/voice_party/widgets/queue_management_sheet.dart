import 'dart:ui';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/models/room_state.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Queue Management Sheet - Shows queued users and allows host to assign them to seats.
/// Non-host users can tap "Participant request" to send a seat request.
class QueueManagementSheet extends ConsumerWidget {
  const QueueManagementSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final queuedMembers = roomState.getQueuedMembers();
    final isHostOrAdmin = roomState.isCurrentUserHostOrAdmin();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColor.bottomNavDarkBg.withValues(alpha: 0.95),
                AppColor.bottomNavDarkBg.withValues(alpha: 0.98),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      'Queue (${queuedMembers.length})',
                      style: TextStyles.heading4(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: AppColor.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isHostOrAdmin && queuedMembers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: AppText(
                    'Only the admin can assign seats.',
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              if (!isHostOrAdmin && queuedMembers.isNotEmpty) AppSpacing.sizedBoxSm,
              Flexible(
                child: queuedMembers.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.queue_music,
                                size: 64,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                              AppSpacing.sizedBoxMd,
                              AppText(
                                'No users in queue',
                                style: TextStyles.body(context).copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        itemCount: queuedMembers.length,
                        itemBuilder: (context, index) {
                          final member = queuedMembers[index];
                          return _QueuedUserItem(
                            member: member,
                            roomState: roomState,
                            isHost: isHostOrAdmin,
                          );
                        },
                      ),
              ),
              // Participant request button at bottom (non-host only)
              if (!isHostOrAdmin) _buildParticipantRequestButton(context, ref, roomState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticipantRequestButton(
    BuildContext context,
    WidgetRef ref,
    RoomState roomState,
  ) {
    final currentUserId = roomState.currentUserId;
    final isAlreadyQueued = currentUserId != null &&
        roomState.getQueuedMembers().any((m) => m.userId == currentUserId);
    final isOnSeat = roomState.currentUserPosition != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: (isAlreadyQueued || isOnSeat)
              ? null
              : () async {
                  final controller = ref.read(roomSocketProvider.notifier);
                  final success = await controller.addToQueue();
                  if (!context.mounted) return;
                  if (success) {
                    context.showIOSInfoDialog(
                      title: 'Queue Mode',
                      message:
                          'Your request has been sent to the admin. You will be assigned a seat when approved.',
                      confirmText: 'OK',
                      onConfirm: () => Navigator.of(context).pop(),
                    );
                  } else {
                    showErrorMessage(
                      context,
                      ref.read(roomSocketProvider).errorMessage ??
                          'Failed to send seat request. Please try again.',
                    );
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: AppText(
            isAlreadyQueued
                ? 'Already in queue'
                : isOnSeat
                    ? 'You are on a seat'
                    : 'Participant request',
            style: TextStyles.button(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _QueuedUserItem extends ConsumerWidget {
  const _QueuedUserItem({
    required this.member,
    required this.roomState,
    required this.isHost,
  });

  final RoomMember member;
  final RoomState roomState;
  final bool isHost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          ClipOval(
            child: CachedImage(
              imageUrl: member.avatarUrl ?? '',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
          ),
          AppSpacing.sizedBoxMd,
          // Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  member.name,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'Waiting in queue...',
                  style: TextStyles.caption(context).copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          // Assign Mic button — admin only
          if (isHost)
            ElevatedButton(
              onPressed: () {
                _showSeatSelector(context, ref, member);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: AppText(
                'Assign Mic',
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showSeatSelector(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _SeatSelectorSheet(
        member: member,
        roomState: roomState,
      ),
    );
  }
}

class _SeatSelectorSheet extends ConsumerWidget {
  const _SeatSelectorSheet({
    required this.member,
    required this.roomState,
  });

  final RoomMember member;
  final RoomState roomState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = roomState.room;
    final maxSeats = room?.maxUsers ?? 10;
    final membersOnSeats = roomState.getMembersOnSeats();

    // Get occupied positions
    final occupiedPositions = membersOnSeats
        .map((m) => m.micPosition)
        .whereType<int>()
        .toSet();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColor.bottomNavDarkBg.withValues(alpha: 0.95),
                AppColor.bottomNavDarkBg.withValues(alpha: 0.98),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      'Assign ${member.name} to Seat',
                      style: TextStyles.heading4(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: AppColor.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: maxSeats,
                  itemBuilder: (context, index) {
                    final position = index + 1;
                    final isLocked = roomState.isPositionLocked(position);
                    final isOccupied = occupiedPositions.contains(position);
                    final isAvailable = !isLocked && !isOccupied;

                    // Get member on this seat if occupied
                    RoomMember? seatMember;
                    if (isOccupied) {
                      try {
                        seatMember = roomState.members.firstWhere(
                          (m) => m.micPosition == position && m.leftAt == null,
                        );
                      } catch (e) {
                        seatMember = null;
                      }
                    }

                    return GestureDetector(
                      onTap: isAvailable
                          ? () {
                              // Assign user to this position
                              Navigator.pop(context); // Close seat selector
                              Navigator.pop(context); // Close queue sheet
                              ref
                                  .read(roomSocketProvider.notifier)
                                  .toggleMic(
                                    turnOn: true,
                                    position: position,
                                    targetUserId: member.userId,
                                  );
                            }
                          : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? AppColor.primary.withValues(alpha: 0.3)
                              : isLocked
                                  ? Colors.red.withValues(alpha: 0.3)
                                  : Colors.grey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isAvailable
                                ? AppColor.primary
                                : isLocked
                                    ? Colors.red
                                    : Colors.grey,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isAvailable
                                  ? Icons.event_seat
                                  : isLocked
                                      ? Icons.lock
                                      : Icons.person,
                              color: AppColor.white,
                              size: 24,
                            ),
                            AppSpacing.sizedBoxXs,
                            AppText(
                              '$position',
                              style: TextStyles.caption(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (seatMember != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: AppText(
                                  seatMember.name,
                                  style: TextStyles.caption2(context).copyWith(
                                    color: AppColor.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
