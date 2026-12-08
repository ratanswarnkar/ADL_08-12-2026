import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/view/view_room_participants_profile.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Widget showing participant count in top right, clickable to show room members
class ParticipantCountWidget extends ConsumerWidget {
  const ParticipantCountWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;

    // Get all active members (excluding those who left)
    final activeMembers = roomState.members
        .where((member) => member.leftAt == null)
        .toList();

    final participantCount = activeMembers.length;

    // Show up to 3 avatars, then show "+X" for remaining
    const maxVisibleAvatars = 8;
    final visibleMembers = activeMembers.take(maxVisibleAvatars).toList();
    final remainingCount = participantCount > maxVisibleAvatars
        ? participantCount - maxVisibleAvatars
        : 0;

    return GestureDetector(
      onTap: () {
        _showParticipantsList(context, ref, activeMembers, roomState);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stacked avatars
            if (visibleMembers.isNotEmpty) ...[
              SizedBox(
                width:
                    (visibleMembers.length * 16.0) +
                    (remainingCount > 0 ? 20.0 : 0.0),
                height: AspectSize.scale(context, 20),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: AlignmentGeometry.center,
                  children: [
                    // Render avatars with overlap
                    ...visibleMembers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final member = entry.value;
                      return Positioned(
                        left: index * 14.0,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: CachedCircleAvatar(
                            imageUrl: member.avatarUrl ?? '',
                            radius: 10,
                            errorWidget: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColor.primary.withValues(alpha: 0.3),
                              ),
                              child: Icon(
                                Icons.person,
                                size: 12,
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
                                  width: 8,
                                  height: 8,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    // Show "+X" indicator if there are more members
                    if (remainingCount > 0)
                      Positioned(
                        left: visibleMembers.length * 14.0,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColor.primary.withValues(alpha: 0.8),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: AppText(
                              '+$remainingCount',
                              style: TextStyles.caption2(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxXs,
            ],
            // Count text
            AppText(
              '  $participantCount',
              style: TextStyles.viewAllBtn(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showParticipantsList(
    BuildContext context,
    WidgetRef ref,
    List<RoomMember> members,
    dynamic roomState,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      builder: (context) => _ParticipantsListContent(),
    );
  }
}

class _ParticipantsListContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;

    // Get all active members (excluding those who left)
    final members = roomState.members
        .where((member) => member.leftAt == null)
        .toList();

    final hostId = roomState.room?.hostId;
    final roomOwners = members
        .where((m) => hostId != null && m.userId == hostId)
        .toList();
    final hosts = members
        .where(
          (m) =>
              roomState.isMemberHost(m) &&
              (hostId == null || m.userId != hostId),
        )
        .toList();
    final owners = members
        .where(
          (m) =>
              roomState.isMemberOwner(m) &&
              (hostId == null || m.userId != hostId) &&
              !roomState.isMemberHost(m),
        )
        .toList();
    final admins = members
        .where(
          (m) =>
              (hostId == null || m.userId != hostId) &&
              !roomState.isMemberHost(m) &&
              !roomState.isMemberOwner(m) &&
              m.role.toLowerCase() == 'admin',
        )
        .toList();
    final visitors = members
        .where(
          (m) =>
              (hostId == null || m.userId != hostId) &&
              !roomState.isMemberHost(m) &&
              !roomState.isMemberOwner(m) &&
              m.role.toLowerCase() != 'admin',
        )
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: AppColor.white,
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
                    'Room Participants (${members.length})',
                    style: TextStyles.heading4(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColor.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: members.isEmpty
                  ? Center(
                      child: AppText(
                        'No participants',
                        style: TextStyles.body(context).copyWith(
                          color: AppColor.white.withValues(alpha: 0.7),
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                        bottom: AppSpacing.lg,
                      ),
                      children: [
                        _buildSection(
                          context,
                          ref,
                          'Room owner',
                          roomOwners,
                          hostId,
                          roomState,
                        ),
                        _buildSection(
                          context,
                          ref,
                          'Host',
                          hosts,
                          hostId,
                          roomState,
                        ),
                        if (owners.isNotEmpty)
                          _buildSection(
                            context,
                            ref,
                            'Owner',
                            owners,
                            hostId,
                            roomState,
                          ),
                        _buildSection(
                          context,
                          ref,
                          'Admin',
                          admins,
                          hostId,
                          roomState,
                        ),
                        _buildSection(
                          context,
                          ref,
                          'Visitor',
                          visitors,
                          hostId,
                          roomState,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  bool _getRoleStatus(
    RoomMember member,
    String sectionTitle,
    dynamic roomState,
  ) {
    switch (sectionTitle) {
      case 'Room owner':
        return roomState.room?.hostId == member.userId;
      case 'Host':
        return roomState.isMemberHost(member);
      case 'Owner':
        return roomState.isMemberOwner(member);
      case 'Admin':
        return member.role.toLowerCase() == 'admin';
      default:
        return false;
    }
  }

  Widget _buildSection(
    BuildContext context,
    WidgetRef ref,
    String title,
    List<RoomMember> sectionMembers,
    int? hostId,
    dynamic roomState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: EdgeInsetsGeometry.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.sm,
            top: AppSpacing.md,
          ),
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            top: 1,
            bottom: 1,
          ),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(width: 2, color: AppColor.primary)),
          ),
          child: AppText(
            title,
            style: TextStyles.body1(context).copyWith(
              color: AppColor.white.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        if (sectionMembers.isNotEmpty)
          ...sectionMembers.map(
            (member) => _buildParticipantItem(
              context,
              ref,
              member,
              _getRoleStatus(member, title, roomState),
              title,
              roomState,
            ),
          )
        else if (title != 'Owner')
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            child: AppText(
              'No ${title.toLowerCase()}s',
              style: TextStyles.caption2(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.5),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildParticipantItem(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
    bool isHost,
    String roleLabel,
    dynamic roomState,
  ) {
    final hasMicPosition = member.micPosition != null;
    final currentUserId = roomState.currentUserId;

    return GestureDetector(
      onTap: () {
        // Open profile sheet when tapping the main area
        _showParticipantProfileSheet(context, ref, member, isHost, roomState);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            CachedCircleAvatar(
              imageUrl: member.avatarUrl ?? '',
              radius: AspectSize.scale(context, 20),
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    member.name,
                    style: TextStyles.viewAllBtn(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  Row(
                    children: [
                      AppText(
                        'ID: ${member.id}',
                        style: TextStyles.caption2(context).copyWith(
                          color: AppColor.white.withValues(alpha: 0.6),
                        ),
                      ),
                      if (hasMicPosition)
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: AppText(
                            'On seat ${member.micPosition}',
                            style: TextStyles.caption2(context).copyWith(
                              color: AppColor.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (hasMicPosition)
              Icon(
                member.isOnMic ? Icons.mic : Icons.mic_off,
                size: 20,
                color: member.isOnMic
                    ? Colors.orange
                    : AppColor.white.withValues(alpha: 0.7),
              ),
            // Show role management buttons for host and admin users (not for room owner section)
            if (roomState.isCurrentUserHostOrAdmin() &&
                member.userId != currentUserId &&
                roleLabel != 'Room owner')
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRoleButton(
                    context,
                    ref,
                    member,
                    'admin',
                    member.role.toLowerCase() == 'admin',
                    roomState,
                  ),
                  _buildRoleButton(
                    context,
                    ref,
                    member,
                    'host',
                    isHost,
                    roomState,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleButton(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
    String role,
    bool hasRole,
    dynamic roomState,
  ) {
    final isAdminRole = role == 'admin';
    final isHostRole = role == 'host';

    IconData icon;
    if (isAdminRole) {
      icon = hasRole
          ? Icons.admin_panel_settings_outlined
          : Icons.admin_panel_settings;
    } else if (isHostRole) {
      icon = hasRole ? Icons.person_pin_outlined : Icons.person_pin;
    } else {
      icon = Icons.help_outline;
    }

    final color = hasRole ? Colors.orange : AppColor.primary;

    return IconButton(
      onPressed: () =>
          _handleRoleToggle(context, ref, member, role, hasRole, roomState),
      icon: Icon(icon, size: 20, color: color),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    );
  }

  Future<void> _handleRoleToggle(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
    String role,
    bool currentlyHasRole,
    dynamic roomState,
  ) async {
    if (role == 'admin') {
      await _handleAdminRoleToggle(
        context,
        ref,
        member,
        currentlyHasRole,
        roomState,
      );
    } else if (role == 'host') {
      await _handleHostRoleToggle(
        context,
        ref,
        member,
        currentlyHasRole,
        roomState,
      );
    }
  }

  Future<void> _handleAdminRoleToggle(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
    bool currentlyHasRole,
    dynamic roomState,
  ) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .updateAdminRole(
          targetUserId: member.userId,
          makeAdmin: !currentlyHasRole,
        );

    if (success && context.mounted) {
      // Small delay to allow socket update to come through
      await Future.delayed(const Duration(milliseconds: 500));

      showSuccessMessage(
        context,
        currentlyHasRole
            ? 'Admin removed successfully'
            : 'Admin assigned successfully',
      );

      // Close the participants list to force a refresh when reopened
      if (context.mounted) {
        Navigator.pop(context);
      }
    } else if (context.mounted) {
      final error =
          ref.read(roomSocketProvider).errorMessage ??
          'Failed to update admin role';
      showErrorMessage(context, error);
    }
  }

  Future<void> _handleHostRoleToggle(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
    bool currentlyHasRole,
    dynamic roomState,
  ) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .updateHostRole(
          targetUserId: member.userId,
          makeHost: !currentlyHasRole,
        );

    if (success && context.mounted) {
      // Small delay to allow socket update to come through
      await Future.delayed(const Duration(milliseconds: 500));

      showSuccessMessage(
        context,
        currentlyHasRole
            ? 'Host removed successfully'
            : 'Host assigned successfully',
      );

      // Close the participants list to force a refresh when reopened
      if (context.mounted) {
        Navigator.pop(context);
      }
    } else if (context.mounted) {
      final error =
          ref.read(roomSocketProvider).errorMessage ??
          'Failed to update host role';
      showErrorMessage(context, error);
    }
  }

  void _showParticipantProfileSheet(
    BuildContext context,
    WidgetRef ref,
    RoomMember member,
    bool isHost,
    dynamic roomState,
  ) {
    // Close participants list first, then show profile sheet to avoid nested bottom sheets
    Navigator.pop(context);
    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => ViewVisitorProfileAndRespectiveActions(
          userId: member.userId,
          isFromVoiceParty: true,
        ),
      );
    }
  }
}
