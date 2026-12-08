import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/models/room_state.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/view/view_room_participants_profile.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Unified bottom sheet for admin/host seat management
/// Handles both empty and occupied seats with appropriate options
class AdminSeatOptionsSheet extends ConsumerStatefulWidget {
  const AdminSeatOptionsSheet({
    super.key,
    required this.position,
    required this.roomState,
  });

  final int position;
  final RoomState roomState;

  @override
  ConsumerState<AdminSeatOptionsSheet> createState() =>
      _AdminSeatOptionsSheetState();
}

class _AdminSeatOptionsSheetState extends ConsumerState<AdminSeatOptionsSheet> {
  bool _showInviteList = false;

  @override
  Widget build(BuildContext context) {
    // Verify user is admin/host - if not, don't render anything
    final isHostOrAdmin = widget.roomState.isCurrentUserHostOrAdmin();
    final isHost = widget.roomState.isCurrentUserHost();
    final hostId = widget.roomState.room?.hostId;
    // if (!isHost) {
    //   // Immediately close if non-admin somehow accessed this
    //   Future.microtask(() {
    //     if (mounted) {
    //       context.pop();
    //     }
    //   });
    //   return const SizedBox.shrink();
    // }

    // Check if seat is occupied
    RoomMember? memberOnSeat;
    try {
      memberOnSeat = widget.roomState.members.firstWhere(
        (m) => m.micPosition == widget.position && m.leftAt == null,
      );
    } catch (e) {
      memberOnSeat = null;
    }

    final isOccupied = memberOnSeat != null;
    final isViewingOwnSeat =
        isOccupied && memberOnSeat!.userId == widget.roomState.currentUserId;
    // Admin cannot kick/mute/remove the host
    final targetIsHost =
        hostId != null &&
        memberOnSeat != null &&
        memberOnSeat?.userId == hostId;
    final adminCannotActOnHost = !isHost && targetIsHost;

    if (_showInviteList && !isOccupied) {
      return _buildInviteList(context);
    }

    return InsetBottomSheetOverlay(
      widget: [
        AppText(
          isOccupied
              ? 'Seat ${widget.position} - ${memberOnSeat!.name}'
              : 'Seat ${widget.position} Options',
          style: TextStyles.heading4(context),
        ),
        AppSpacing.sizedBoxMd,
        if (isOccupied) ...[
          // OCCUPIED SEAT OPTIONS
          // Store member in local variable for null safety
          Builder(
            builder: (context) {
              final member = memberOnSeat!;

              // If user is viewing their own seat, show simplified options
              if (isViewingOwnSeat) {
                return Column(
                  children: [
                    // Option 1: Leave mic
                    _buildOption(
                      context,
                      icon: CupertinoIcons.mic_slash,
                      title: 'Leave Mic',
                      onTap: () {
                        context.pop();
                        final roomSocketController = ref.read(
                          roomSocketProvider.notifier,
                        );
                        roomSocketController.standUp();
                      },
                    ),
                    AppSpacing.sizedBoxSm,
                    Divider(thickness: 0.5, color: Colors.grey.shade300),
                    AppSpacing.sizedBoxSm,
                    // Option 2: Mute/Unmute self
                    _buildOption(
                      context,
                      icon: member.isOnMic
                          ? CupertinoIcons.mic_slash
                          : CupertinoIcons.mic_fill,
                      title: member.isOnMic ? 'Mute Mic' : 'Unmute Mic',
                      subtitle: 'Control your microphone',
                      onTap: () async {
                        context.pop();
                        final roomSocketController = ref.read(
                          roomSocketProvider.notifier,
                        );
                        final success = await roomSocketController.muteUser(
                          targetUserId: member.userId,
                          shouldMute: member.isOnMic,
                        );
                        if (mounted) {
                          if (success) {
                            showSuccessMessage(
                              context,
                              member.isOnMic ? 'Mic muted' : 'Mic unmuted',
                            );
                          } else {
                            final errorMsg = ref
                                .read(roomSocketProvider)
                                .errorMessage;
                            showErrorMessage(
                              context,
                              errorMsg ?? 'Failed to update mic status',
                            );
                          }
                        }
                      },
                    ),
                  ],
                );
              }

              // Admin viewing someone else's seat - show full admin options
              // Admin cannot remove/mute/kick the host
              return Column(
                children: [
                  // Option 1: Remove from Mic (admin only, for other users; not on host)
                  if (isHostOrAdmin &&
                      member.userId != widget.roomState.currentUserId &&
                      !adminCannotActOnHost)
                    _buildOption(
                      context,
                      icon: CupertinoIcons.mic_slash_fill,
                      title: 'Remove from Mic',
                      subtitle: 'Remove ${member.name} from this seat',
                      onTap: () async {
                        context.pop();
                        // Show confirmation dialog
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Remove from Mic'),
                            content: Text(
                              'Are you sure you want to remove ${member.name} from seat ${widget.position}?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.orange,
                                ),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && mounted) {
                          final roomSocketController = ref.read(
                            roomSocketProvider.notifier,
                          );
                          // Stand up the user (remove them from seat) using toggleMic
                          final success = await roomSocketController.toggleMic(
                            turnOn: false,
                            position: null, // null position means stand up
                            targetUserId: member.userId,
                          );
                          if (mounted) {
                            if (success) {
                              showSuccessMessage(
                                context,
                                '${member.name} removed from seat',
                              );
                            } else {
                              final errorMsg = ref
                                  .read(roomSocketProvider)
                                  .errorMessage;
                              showErrorMessage(
                                context,
                                errorMsg ?? 'Failed to remove user from seat',
                              );
                            }
                          }
                        }
                      },
                    ),
                  if (isHostOrAdmin &&
                      member.userId != widget.roomState.currentUserId &&
                      !adminCannotActOnHost) ...[
                    AppSpacing.sizedBoxSm,
                    Divider(thickness: 0.5, color: Colors.grey.shade300),
                    AppSpacing.sizedBoxSm,
                  ],
                  // Option 2: Mute/Unmute user on this seat (not for admin acting on host)
                  if (!adminCannotActOnHost)
                    _buildOption(
                      context,
                      icon: member.isOnMic
                          ? CupertinoIcons.mic_slash
                          : CupertinoIcons.mic_fill,
                      title: member.isOnMic ? 'Mute User' : 'Unmute User',
                      subtitle: 'Control mic for ${member.name}',
                      onTap: () async {
                        context.pop();
                        final roomSocketController = ref.read(
                          roomSocketProvider.notifier,
                        );
                        final success = await roomSocketController.muteUser(
                          targetUserId: member.userId,
                          shouldMute: member.isOnMic,
                        );
                        if (mounted) {
                          if (success) {
                            showSuccessMessage(
                              context,
                              member.isOnMic
                                  ? '${member.name} muted'
                                  : '${member.name} unmuted',
                            );
                          } else {
                            final errorMsg = ref
                                .read(roomSocketProvider)
                                .errorMessage;
                            showErrorMessage(
                              context,
                              errorMsg ?? 'Failed to update mic status',
                            );
                          }
                        }
                      },
                    ),
                  if (!adminCannotActOnHost) ...[
                    AppSpacing.sizedBoxSm,
                    Divider(thickness: 0.5, color: Colors.grey.shade300),
                    AppSpacing.sizedBoxSm,
                  ],
                  // Option 3: View User Profile (if admin or not same user)
                  if (isHostOrAdmin ||
                      member.userId != widget.roomState.currentUserId)
                    _buildOption(
                      context,
                      icon: CupertinoIcons.person_circle,
                      title: 'View Profile',
                      subtitle: 'View ${member.name}\'s profile',

                      // onTap: () {
                      //   context.pop();
                      //
                      //   WidgetsBinding.instance.addPostFrameCallback((_) {
                      //     showModalBottomSheet(
                      //       backgroundColor: Colors.transparent,
                      //       isScrollControlled: true,
                      //       context: context,
                      //       builder: (_) {
                      //         return ViewVisitorProfileAndRespectiveActions(
                      //           userId: member.userId,
                      //           isFromVoiceParty: true,
                      //         );
                      //       },
                      //     );
                      //   });
                      // },
                      onTap: () {
                        final rootContext = Navigator.of(
                          context,
                          rootNavigator: true,
                        ).context;

                        context.pop();

                        Future.delayed(const Duration(milliseconds: 200), () {
                          showModalBottomSheet(
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            context: rootContext,
                            builder: (_) {
                              return ViewVisitorProfileAndRespectiveActions(
                                userId: member.userId,
                                isFromVoiceParty: true,
                              );
                            },
                          );
                        });
                      },

                      // onTap: () {
                      //   context.pop(); // Close current sheet
                      //   // Show user profile
                      //   showModalBottomSheet(
                      //     backgroundColor: Colors.transparent,
                      //     isScrollControlled: true,
                      //     context: context,
                      //     builder: (_) {
                      //       return ViewVisitorProfileAndRespectiveActions(
                      //         // userId: member.userId,
                      //         // isFromVoiceParty: true,
                      //         userId: member.userId,
                      //         isFromVoiceParty: true,
                      //         // user: someUserDataInstance,
                      //       );
                      //     },
                      //   );
                      // },
                    ),
                  if (isHostOrAdmin ||
                      member.userId != widget.roomState.currentUserId) ...[
                    AppSpacing.sizedBoxSm,
                    Divider(thickness: 0.5, color: Colors.grey.shade300),
                    AppSpacing.sizedBoxSm,
                  ],
                  // Option 4: Kick user from seat (only for admin; not on host)
                  if (isHostOrAdmin && !adminCannotActOnHost)
                    _buildOption(
                      context,
                      icon: Icons.person_remove_alt_1,
                      title: 'Kick User',
                      subtitle: 'Remove ${member.name} from this seat',
                      onTap: () async {
                        context.pop();
                        // Show confirmation dialog
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Kick User'),
                            content: Text(
                              'Are you sure you want to kick ${member.name} from seat ${widget.position}?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                                child: const Text('Kick'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && mounted) {
                          final roomSocketController = ref.read(
                            roomSocketProvider.notifier,
                          );
                          final success = await roomSocketController.kickUser(
                            targetUserId: member.userId,
                          );
                          if (mounted) {
                            if (success) {
                              showSuccessMessage(
                                context,
                                '${member.name} has been kicked',
                              );
                            } else {
                              final errorMsg = ref
                                  .read(roomSocketProvider)
                                  .errorMessage;
                              showErrorMessage(
                                context,
                                errorMsg ?? 'Failed to kick user',
                              );
                            }
                          }
                        }
                      },
                    ),
                  if (isHostOrAdmin &&
                      !adminCannotActOnHost &&
                      widget.roomState.canCurrentUserBlock(member.userId)) ...[
                    AppSpacing.sizedBoxSm,
                    Divider(thickness: 0.5, color: Colors.grey.shade300),
                    AppSpacing.sizedBoxSm,
                    _buildOption(
                      context,
                      icon: Icons.block,
                      title: 'Block User',
                      subtitle: 'Block ${member.name} from this room',
                      onTap: () async {
                        context.pop();
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Block User'),
                            content: Text(
                              'Are you sure you want to block ${member.name} from this room? They will not be able to rejoin until unblocked.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                                child: const Text('Block'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && mounted) {
                          final success = await ref
                              .read(roomSocketProvider.notifier)
                              .blockUnblockUser(
                                userId: member.userId,
                                status: 1,
                              );
                          if (mounted) {
                            if (success) {
                              showSuccessMessage(
                                context,
                                '${member.name} has been blocked',
                              );
                            } else {
                              final errorMsg = ref
                                  .read(roomSocketProvider)
                                  .errorMessage;
                              showErrorMessage(
                                context,
                                errorMsg ?? 'Failed to block user',
                              );
                            }
                          }
                        }
                      },
                    ),
                  ],
                ],
              );
            },
          ),
        ] else ...[
          // EMPTY SEAT OPTIONS
          // Check if user is already on a seat
          Builder(
            builder: (context) {
              final currentUserPosition = widget.roomState.currentUserPosition;
              final isUserOnSeat = currentUserPosition != null;

              // Option 1: Take mic or Change seat
              return _buildOption(
                context,
                icon: isUserOnSeat
                    ? CupertinoIcons.arrow_right_circle
                    : CupertinoIcons.mic_fill,
                title: isUserOnSeat ? 'Change Seat' : 'Take Mic',
                subtitle: isUserOnSeat
                    ? 'Move from seat $currentUserPosition to seat ${widget.position}'
                    : 'Sit on this seat',
                onTap: () {
                  context.pop();
                  final roomSocketController = ref.read(
                    roomSocketProvider.notifier,
                  );
                  roomSocketController.sitOnPosition(widget.position);
                },
              );
            },
          ),
          AppSpacing.sizedBoxSm,
          Divider(thickness: 0.5, color: Colors.grey.shade300),
          AppSpacing.sizedBoxSm,
          // Option 2: Mute the mic (disabled for empty seat)
          _buildOption(
            context,
            icon: CupertinoIcons.mic_slash,
            title: 'Mute the Mic',
            isDisabled: true,
            subtitle: 'Not available for empty seat',
            onTap: () {
              // Disabled - do nothing
            },
          ),
        ],
        AppSpacing.sizedBoxSm,
        Divider(thickness: 0.5, color: Colors.grey.shade300),
        AppSpacing.sizedBoxSm,
        // Option: Lock/Unlock mic (available for both empty and occupied seats)
        _buildOption(
          context,
          icon: widget.roomState.isPositionLocked(widget.position)
              ? CupertinoIcons.lock_open
              : CupertinoIcons.lock,
          title: widget.roomState.isPositionLocked(widget.position)
              ? 'Unlock the Mic'
              : 'Lock the Mic',
          subtitle: widget.roomState.isPositionLocked(widget.position)
              ? 'Unlock this seat to allow users to sit'
              : 'Lock this seat to prevent users from sitting',
          onTap: () async {
            if (!widget.roomState.isCurrentUserHost()) {
              showErrorMessage(context, 'Only admin can lock/unlock seats');
              return;
            }
            context.pop();
            final roomSocketController = ref.read(roomSocketProvider.notifier);
            final isLocked = widget.roomState.isPositionLocked(widget.position);
            final success = await roomSocketController.lockPosition(
              position: widget.position,
              locked: !isLocked,
            );
            if (mounted) {
              if (success) {
                showSuccessMessage(
                  context,
                  isLocked
                      ? 'Seat ${widget.position} unlocked'
                      : 'Seat ${widget.position} locked',
                );
              } else {
                final errorMsg = ref.read(roomSocketProvider).errorMessage;
                showErrorMessage(
                  context,
                  errorMsg ?? 'Failed to update seat lock status',
                );
              }
            }
          },
        ),
        if (!isOccupied) ...[
          AppSpacing.sizedBoxSm,
          Divider(thickness: 0.5, color: Colors.grey.shade300),
          AppSpacing.sizedBoxSm,
          // Option: Invite the mic (only for empty seats)
          _buildOption(
            context,
            icon: CupertinoIcons.person_add,
            title: 'Invite the Mic',
            subtitle: widget.roomState.getListeners().isEmpty
                ? 'No listeners available'
                : 'Invite a user to take this seat',
            isDisabled: widget.roomState.getListeners().isEmpty,
            onTap: widget.roomState.getListeners().isEmpty
                ? () {
                    // Disabled - do nothing
                  }
                : () {
                    if (!widget.roomState.isCurrentUserHostOrAdmin()) {
                      showErrorMessage(
                        context,
                        'Only room host or admin can invite users',
                      );
                      return;
                    }
                    setState(() => _showInviteList = true);
                  },
          ),
        ],
        AppSpacing.sizedBoxMd,
        // Cancel button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppButton(
            text: 'Cancel',
            isEnabled: true,
            onPressed: () => context.pop(),
            color: Colors.grey.shade200,
            textColor: Colors.black,
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildInviteList(BuildContext context) {
    // Verify user is still admin/host
    final isHostOrAdmin = widget.roomState.isCurrentUserHostOrAdmin();
    if (!isHostOrAdmin) {
      // If somehow non-admin accessed this, go back to main options
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _showInviteList = false);
          showErrorMessage(context, 'Only admin can invite users');
        }
      });
      return const SizedBox.shrink();
    }

    final listeners = widget.roomState.getListeners();
    final roomSocketController = ref.read(roomSocketProvider.notifier);

    return InsetBottomSheetOverlay(
      widget: [
        Row(
          children: [
            GestureDetector(
              onTap: () => setState(() => _showInviteList = false),
              child: Icon(Icons.arrow_back, color: AppColor.primary),
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: AppText(
                'Invite to Seat ${widget.position}',
                style: TextStyles.heading4(context),
              ),
            ),
          ],
        ),
        AppSpacing.sizedBoxMd,
        if (listeners.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: AppText(
              'No listeners available to invite',
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          )
        else
          SizedBox(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: listeners.length,
              itemBuilder: (context, index) {
                final listener = listeners[index];
                return _buildListenerItem(
                  context,
                  listener,
                  roomSocketController,
                );
              },
            ),
          ),
        AppSpacing.sizedBoxMd,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppButton(
            text: 'Cancel',
            isEnabled: true,
            onPressed: () => context.pop(),
            color: Colors.grey.shade200,
            textColor: Colors.black,
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildListenerItem(
    BuildContext context,
    RoomMember listener,
    RoomSocketController roomSocketController,
  ) {
    return GestureDetector(
      onTap: () async {
        // Verify host/admin status before sending invitation
        if (!widget.roomState.isCurrentUserHostOrAdmin()) {
          showErrorMessage(
            context,
            'Only room host or admin can invite users',
          );
          return;
        }
        context.pop();
        final success = await roomSocketController.requestMic(
          targetUserId: listener.userId,
        );
        if (mounted) {
          if (success) {
            showSuccessMessage(context, 'Invitation sent to ${listener.name}');
          } else {
            final errorMsg = ref.read(roomSocketProvider).errorMessage;
            showErrorMessage(context, errorMsg ?? 'Failed to send invitation');
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColor.primary.withValues(alpha: 0.1),
              backgroundImage:
                  listener.avatarUrl != null && listener.avatarUrl!.isNotEmpty
                  ? NetworkImage(listener.avatarUrl!)
                  : null,
              child: listener.avatarUrl == null || listener.avatarUrl!.isEmpty
                  ? Text(
                      listener.name.isNotEmpty
                          ? listener.name[0].toUpperCase()
                          : '?',
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    listener.name,
                    style: TextStyles.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: Container(
          color: Colors.transparent,
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            // vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDisabled ? Colors.grey.shade400 : AppColor.primary,
                size: 24,
              ),
              AppSpacing.sizedBoxMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      style: TextStyles.viewAllBtn(context).copyWith(
                        color: isDisabled ? Colors.grey.shade600 : Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null)
                      AppText(
                        subtitle,
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: Colors.grey.shade600),
                      ),
                  ],
                ),
              ),
              if (!isDisabled)
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
