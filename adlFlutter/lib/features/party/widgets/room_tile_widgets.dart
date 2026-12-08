import 'package:grandMastii/features/party/view/create_sheet.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/assets_const.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../models/live_room.dart';
import '../models/user_rooms_response.dart';
import '../providers/live_room_provider.dart';
import '../view/explore_tab_screen.dart';

Widget buildCategoryCard(
  BuildContext context,
  String title,
  IconData icon,
  List<Color> colors,
  String imgIcon,
) {
  return Expanded(
    child: Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentGeometry.topCenter,
      children: [
        Container(
          width: ScreenSize.width / 4,
          margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.lg,
            bottom: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: AlignmentGeometry.bottomCenter,
          child: AppText(
            title,
            style: TextStyles.body1(
              context,
            ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
          ),
        ),
        Positioned(
          top: -30,
          child: Container(
            width: ScreenSize.width / 9,
            height: ScreenSize.width / 9,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(imgIcon),
                alignment: AlignmentGeometry.center,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

void _joinRoom(
  UserRoom room,
  BuildContext context,
  WidgetRef ref,
  bool mounted, {
  bool? isLocked,
  String? roomPassword,
}) {
  showInfoMessage(context, 'Joining room...');

  // Get the room socket provider and attempt to join
  final roomSocketNotifier = ref.read(roomSocketProvider.notifier);

  roomSocketNotifier
      .joinRoom(
        roomCode: room.roomCode,
        context: context,
        shouldCheckPassword: true,
        isLocked: isLocked ?? room.isLocked,
        roomTitle: room.title,
        roomPassword: roomPassword,
        hostId: room.hostId,
      )
      .then((success) {
        if (!mounted) return;

        if (success) {
          // Navigate to voice party screen
          context.go(
            RoutePath.voicePartyScreen,
            extra: {'roomId': room.id, 'roomCode': room.roomCode},
          );
        } else {
          final errorMessage = ref.read(roomSocketProvider).errorMessage;
          if (isRoomJoinCancelled(errorMessage)) {
            return;
          }
          showErrorMessage(context, joinRoomErrorText(errorMessage));
        }
      })
      .catchError((error) {
        if (!mounted) return;

        showErrorMessage(
          context,
          joinRoomErrorText(joinFailureErrorText(error)),
        );
      });
}

Widget buildRoomListing(
  BuildContext context,
  String imageUrl,
  String name,
  String tabKey, {
  bool hasShield = false,
  bool isSquare = false,
  UserRoom? room,
}) {
  final roomIconSize = ScreenSize.width / 6;
  return Consumer(
    builder: (context, ref, child) {
      final allRooms = ref.watch(liveRoomsListProvider);
      isRoomLive(String roomId) {
        for (var liveRoom in allRooms) {
          if (liveRoom.id.toString() == roomId.toString() && liveRoom.isLive) {
            return true;
          }
        }
        return false;
      }

      return GestureDetector(
        onTap: () {
          if (tabKey == 'managed') {
            showModalBottomSheet(
              context: context,
              builder: (_) {
                return CreateOptionSheet();
              },
            );
          } else if (isRoomLive(room.id.toString())) {
            final allRooms = ref.read(liveRoomsListProvider);
            final matchingRooms = allRooms.where((r) => r.id == room.id);
            final liveRoom =
                matchingRooms.isNotEmpty ? matchingRooms.first : null;

            _joinRoom(
              room,
              context,
              ref,
              context.mounted,
              isLocked: liveRoom?.isLocked ?? room.isLocked,
              roomPassword: liveRoom?.roomPassword,
            );
          } else {
            context.showIOSInfoDialog(
              title: 'Hey! their',
              message:
                  'The room is not live yet! we will notify you when the party has begun',
              onConfirm: context.pop,
              confirmText: 'Ok',
            );
          }
        },
        child: Row(
          children: [
            Container(
              width: roomIconSize,
              height: roomIconSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  name,
                  color: AppColor.bottomNavDarkBg,
                  fontWeight: FontWeight.w700,
                  // style: TextStyles.body1(
                  //   context,
                  // ).copyWith(color: AppColor.primary),
                ),
                AppSpacing.sizedBoxXs,
                if (room!.roomType == 3)
                  roomTypeIcon(Icons.videocam_outlined, 'Video party', context)
                else if (room.roomTopicId == 'chat')
                  roomTypeIcon(Icons.message, 'Chat party', context)
                else if (room.roomTopicId == 'music')
                  roomTypeIcon(
                    Icons.music_note_outlined,
                    'Music party',
                    context,
                  ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'Host: ${room.hostName}',
                  style: TextStyles.viewAllBtn(
                    context,
                  ).copyWith(color: Colors.grey),
                ),
              ],
            ),
            Spacer(),
            Column(
              children: [
                Image.asset(Graphics.goldCoinIcon, scale: 6),
                AppSpacing.sizedBoxSm,
                if (isRoomLive(room.id.toString()))
                  Container(
                    padding: EdgeInsetsGeometry.only(
                      left: AppSpacing.xs,
                      top: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(9),
                        bottomRight: Radius.circular(9),
                      ),
                      color: CupertinoColors.activeGreen,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'Live',
                          style: TextStyles.viewAllBtn(
                            context,
                          ).copyWith(color: AppColor.white),
                        ),
                        AppSpacing.sizedBoxSm,
                        Equalizer(
                          barCount: 3,
                          barWidth: 2.5,
                          maxBarHeight: roomIconSize / 5,
                          minBarHeight: roomIconSize / 12,
                          barColor: AppColor.white,
                        ),
                        AppSpacing.sizedBoxXs,
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Widget roomTypeIcon(IconData icon, String text, BuildContext context) {
  return Row(
    children: [
      Icon(
        icon,
        color: Colors.black,
        size: AspectSize.scale(context, 15),
      ),
      AppSpacing.sizedBoxXs,
      AppText(
        text,
        style: TextStyles.viewAllBtn(context).copyWith(
          color: Colors.black.withValues(alpha: .7),
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

Widget buildLiveRoomListing(
  BuildContext context,
  LiveRoom room, {
  VoidCallback? onTap,
}) {
  final roomIconSize = ScreenSize.width / 6;
  return InkWell(
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: roomIconSize,
          height: roomIconSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              image: NetworkImage(room.host.avatarUrl ?? ''),
              fit: BoxFit.cover,
              onError: (exception, stackTrace) {
                // Handle image loading error
              },
            ),
          ),
          child: room.host.avatarUrl == null || room.host.avatarUrl!.isEmpty
              ? Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColor.primary.withValues(alpha:0.1),
                  ),
                  child: Icon(
                    Icons.person,
                    color: AppColor.primary,
                    size: roomIconSize * 0.6,
                  ),
                )
              : null,
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (room.isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'LIVE',
                        style: TextStyles.caption(context).copyWith(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (room.isLive) SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppText(
                      room.title,
                      style: TextStyles.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2),
              if (room.host.name.isNotEmpty)
                AppText(
                  'Host: ${room.host.name}',
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              SizedBox(height: 2),
              AppText(
                'Room: ${room.roomCode} • Max: ${room.maxUsers}',
                style: TextStyles.caption(
                  context,
                ).copyWith(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        ),
        Column(
          children: [
            Image.asset(Graphics.goldCoinIcon, scale: 6),
            AppSpacing.sizedBoxSm,
            Row(
              children: [
                if (room.isLive)
                  Equalizer(
                    barCount: 3,
                    barWidth: 2.5,
                    maxBarHeight: roomIconSize / 5,
                    minBarHeight: roomIconSize / 12,
                  ),
                if (room.isLive) AppSpacing.sizedBoxXs,
                AppText(
                  room.maxUsers.toString(),
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
