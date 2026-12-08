import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/party/providers/user_rooms_provider.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/route_name.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/social_sharing_sheet.dart';
import '../../home/view/game_ranking_screen.dart';
import '../../party/repository/party_repository.dart';
import '../models/room.dart';
import '../view/exit_confirm_overlay.dart';
import '../view/gift_history_screen.dart';
import 'new_room_settings_sheet.dart';

class TopbarRoomInfo extends ConsumerWidget {
  const TopbarRoomInfo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(voicePartyCallProvider);
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final room = roomState.room;
    final canControlMedia = roomState.canCurrentUserControlMedia();
    final roomType = roomState.room?.roomType ?? 1;

    // Get host member (admin) for room profile
    RoomMember? hostMember;
    if (room != null) {
      try {
        hostMember = roomState.members.firstWhere(
          (member) => member.userId == room.hostId && member.leftAt == null,
        );
      } catch (e) {
        // Host not found in members list
        hostMember = null;
      }
    }

    // Get room name - use dynamic title from room, fallback to room code, then LiveKit room name
    final roomName =
        room?.title ?? room?.roomCode ?? callState.session.roomName;

    // Get participant count from room members (excluding those who left)
    final memberCount = roomState.members
        .where((member) => member.leftAt == null)
        .length;

    // Use member count if available, otherwise fallback to LiveKit participants
    final participantCount = room != null
        ? memberCount
        : callState.participants
              .where((participant) => !participant.isPlaceholder)
              .length;

    // Determine status based on room status and LiveKit connection
    final isRoomEnded = room?.status == 'ended';
    final subtitle = isRoomEnded
        ? 'Party over'
        : callState.isConnected
        ? '$participantCount Live •'
        : callState.isConnecting
        ? 'Conn…'
        : 'Offline';
    final localUserIsHost = roomState.isCurrentUserHost();
    final roomAvtar = room?.roomAvatarImg;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (_) => NewRoomSettingsSheet(
                        roomState: roomState,
                        initialViewFromTopBar: true,
                      ),
                    );
                  },
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: ScreenSize.width / 2.1,
                    ),
                    padding: EdgeInsetsGeometry.only(
                      left: AppSpacing.sm,
                      top: AppSpacing.xs,
                      bottom: AppSpacing.xs,
                      right: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        roomIcon(
                          context,
                          hostMember,
                          roomAvtar,
                          room?.isLocked ?? false,
                        ),
                        AppSpacing.sizedBoxXs,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              roomName,
                              style: TextStyles.viewAllBtn(
                                context,
                              ).copyWith(color: AppColor.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isRoomEnded
                                        ? Colors.redAccent
                                        : callState.isConnected
                                        ? Colors.greenAccent
                                        : Colors.orangeAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                AppSpacing.sizedBoxXs,
                                if (room != null)
                                  AppText(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    '$subtitle ${room.roomCode}',
                                    style: TextStyles.caption(context)
                                        .copyWith(color: AppColor.white)
                                        .copyWith(
                                          fontWeight: FontWeight.normal,
                                        ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        // Icon(Icons.keyboard_arrow_down),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                                builder: (_) => const GiftHistoryScreen(),
                              );
                            },
                            child: Consumer(
                              builder: (context, ref, _) {
                                final roomSocketState = ref.watch(
                                  roomSocketProvider,
                                );
                                final room = roomSocketState.roomState.room;
                                final giftHistory = roomSocketState.giftHistory;
                                // Use total_counting from room data if API sends it, else from daily giftHistory
                                final totalCounting =
                                    room?.totalCounting ??
                                    giftHistory.dailyTotal;
                                return _roomGiftCountingBox(
                                  context,
                                  totalDiamonds: totalCounting,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canControlMedia)
                      _buildSettingItem(
                        context: context,
                        imageAsset: roomType == 3
                            ? Assets.assets.icons.basicTools.roomVideo.path
                            : Assets.assets.icons.basicTools.roomMusic.path,
                        onTap: () {
                          if (roomType == 3) {
                            _openVideoList(context, ref);
                          } else {
                            _openMusicList(context, ref);
                          }
                        },
                      ),
                    if (!localUserIsHost)
                      _buildFollowButton(context, ref, room),
                    // const Spacer(),
                    roomActions(context, ref),
                  ],
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                // Direct page call karein
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GameLeaderboardPage(),
                  ),
                );
              },
              child: Container(
                height: 30,
                width: 100,
                margin: const EdgeInsets.only(left: 10, top: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColor.white),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("🏆", style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 5),
                    const AppText(
                      "Ranking",
                      color: Colors.black87,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _roomGiftCountingBox(
    BuildContext context, {
    required int totalDiamonds,
  }) {
    return Container(
      constraints: BoxConstraints(maxWidth: ScreenSize.width / 4, minWidth: ScreenSize.width/6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.emoji_events,
            color: Colors.amber.shade300,
            size: AspectSize.scale(context, 20),
          ),
          AppSpacing.sizedBoxXs,
          Flexible(
            child: FittedBox(
              child: AppText(
                fontSize: AspectSize.scale(context, 15),
                formatDiamonds(totalDiamonds),
                color: AppColor.white,
                fontWeight: FontWeight.w600,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String formatDiamonds(num totalDiamonds) {
  if (totalDiamonds < 1000) {
    return totalDiamonds.toString();
  }

  if (totalDiamonds < 1000000) {
    final value = totalDiamonds / 1000;
    return '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}K';
  }

  if (totalDiamonds < 1000000000) {
    final value = totalDiamonds / 1000000;
    return '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}M';
  }

  final value = totalDiamonds / 1000000000;
  return '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}B';
}

  Widget roomIcon(
    BuildContext context,
    RoomMember? hostMember,
    String? imgUrl,
    bool isLocked,
  ) {
    final size = ScreenSize.width / 10;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: imgUrl != null
                  ? NetworkImage(imgUrl)
                  : AssetImage(Graphics.appIcon),
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (isLocked)
          Positioned(
            bottom: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.lock,
                color: AppColor.white,
                size: AspectSize.scale(context, 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    IconData? icon,
    String? imageAsset,
    bool isCustom = false,
    Widget? customWidget,
    bool isLoading = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Opacity(
        opacity: isLoading ? 0.6 : 1.0,
        child: SizedBox(
          width: AspectSize.scale(context, 50),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCustom && customWidget != null)
                customWidget
              else
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.withValues(alpha: 0.9),
                        Colors.white.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Color(0xFFFFE7A3)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFE7A3).withValues(alpha: 0.4),
                        blurRadius: 3,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: imageAsset != null
                      ? Image.asset(
                          imageAsset,
                          width: AspectSize.scale(context, 30),
                          height: AspectSize.scale(context, 30),
                          fit: BoxFit.contain,
                        )
                      : icon != null
                      ? Icon(
                          icon,
                          color: AppColor.white,
                          size: AspectSize.scale(context, 20),
                        )
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMusicList(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.read(roomSocketProvider);
    final roomId = roomSocketState.currentRoomId;

    if (roomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Room information not available'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Navigate to music list screen
    context.push('/voice-party/music', extra: {'roomId': roomId});
  }

  void _openVideoList(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.read(roomSocketProvider);
    final roomId = roomSocketState.currentRoomId;

    if (roomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Room information not available'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Navigate to video list screen
    context.push('/voice-party/video', extra: {'roomId': roomId});
  }

  void showSocialShareSheet(BuildContext context, WidgetRef ref) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final room = roomState.room;

    // Get host member (admin) for room profile
    RoomMember? hostMember;
    if (room != null) {
      try {
        hostMember = roomState.members.firstWhere(
          (member) => member.userId == room.hostId && member.leftAt == null,
        );
      } catch (e) {
        // Host not found in members list
        hostMember = null;
      }
    }

    showModalBottomSheet(
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: ScreenSize.height / 1.5),
      backgroundColor: Colors.transparent,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SocialShareSheet(room: room, hostMember: hostMember);
      },
    );
  }

  /// Check if the current room is in the user's followed rooms list
  bool _isRoomFollowed(WidgetRef ref, Room? room) {
    if (room == null) return false;

    final userRoomsState = ref.watch(userRoomsProvider);
    final followedRooms = userRoomsState.followingRooms;

    // Check if current room ID is in the followed rooms list
    return followedRooms.any((followedRoom) => followedRoom.id == room.id);
  }

  Widget _buildFollowButton(BuildContext context, WidgetRef ref, Room? room) {
    // Check if room is already followed
    final isFollowed = _isRoomFollowed(ref, room);

    // Don't show follow button if room is already followed
    if (isFollowed) {
      return const SizedBox.shrink();
    }

    return IconButton(
      onPressed: () => followRoom(context, ref),
      padding: const EdgeInsets.all(3),
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        shape: const CircleBorder(),
      ),
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              AppColor.primary.withValues(alpha: .8),
              Colors.purpleAccent,
            ],
          ),
        ),
        child: Icon(
          Icons.add,
          color: AppColor.white,
          size: AspectSize.scale(context, 20),
        ),
      ),
    );
  }

  Future<void> followRoom(BuildContext context, WidgetRef ref) async {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final room = roomState.room;

    if (room == null) {
      showInfoMessage(context, 'Room information not available');
      return;
    }

    final currentUserId = roomState.currentUserId;
    if (currentUserId == null) {
      showInfoMessage(context, 'User information not available');
      return;
    }

    try {
      final partyRepository = PartyRepository();
      final response = await partyRepository.followRoom(
        roomId: room.id,
        userId: currentUserId,
      );

      if (response.isSuccess) {
        // Refresh user rooms to update follow status
        ref.invalidate(userRoomsProvider);
        showSuccessMessage(context, 'Successfully followed the room!');
      } else {
        showErrorMessage(
          context,
          'Failed to follow room: ${response.error?.message ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      showErrorMessage(context, 'Error following room: $e');
    }
  }

  Widget roomActions(BuildContext context, WidgetRef ref) {
    final iconSize = AspectSize.scale(context, 25);
    final iconColor = AppColor.white;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IconButton(
          onPressed: () {
            showSocialShareSheet(context, ref);
          },
          icon: Icon(Icons.share, color: iconColor, size: iconSize - 2),
        ),
        // IconButton(
        //   onPressed: () async {
        //     await showDialog(
        //       context: context,
        //       builder: (_) {
        //         return const ExitRoomConfirmOverlayScreen();
        //       },
        //     );
        //     // if (status == true) {
        //     //   context.pop();
        //     // }
        //   },
        //   icon: Icon(CupertinoIcons.power, color: iconColor, size: iconSize),
        // ),
      ],
    );
  }
}
