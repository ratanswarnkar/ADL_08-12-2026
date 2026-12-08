import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../home/providers/home_socket_provider.dart';
import '../../party/view/explore_tab_screen.dart';
import '../models/chat_thread.dart';
import '../view/chat_tab.dart' show ChatThread;

class ChatTile extends ConsumerStatefulWidget {
  const ChatTile({super.key, required this.thread});

  final ChatThread thread;

  @override
  ConsumerState<ChatTile> createState() => _ChatTileState();
}

class _ChatTileState extends ConsumerState<ChatTile>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0.0;
  bool _isOpen = false;
  late AnimationController _controller;
  late Animation<double> _animation;
  static const double _actionWidth = 160.0; // 80px per button

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: -_actionWidth,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _animation.addListener(() {
      setState(() {
        _dragOffset = _animation.value;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;
      // Limit the drag offset
      if (_dragOffset > 0) {
        _dragOffset = 0;
      } else if (_dragOffset < -_actionWidth) {
        _dragOffset = -_actionWidth;
      }
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final threshold = -_actionWidth / 2;
    if (_dragOffset < threshold) {
      // Snap to open position
      _isOpen = true;
      _controller.value = 1.0;
      setState(() {
        _dragOffset = -_actionWidth;
      });
    } else {
      // Snap back to closed position
      _isOpen = false;
      _controller.value = 0.0;
      setState(() {
        _dragOffset = 0;
      });
    }
  }

  void _resetPosition() {
    _isOpen = false;
    _controller.reverse();
  }

  void _onMoreTap() {
    _resetPosition();
    // Handle more action
    // You can show a bottom sheet or menu here
  }

  void _onDeleteTap() {
    _resetPosition();
    // Handle delete action
    // You can show a confirmation dialog here
  }

  @override
  Widget build(BuildContext context) {
    final socketState = ref.watch(homeSocketControllerProvider);
    final activeUsers = socketState.activeUsers;
    final activeUserIds = activeUsers.map((user) => user.id).toSet();
    final isActive =
        widget.thread.otherUserId != null &&
        activeUserIds.contains(widget.thread.otherUserId);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GestureDetector(
        onHorizontalDragUpdate: _onHorizontalDragUpdate,
        onHorizontalDragEnd: _onHorizontalDragEnd,
        child: Stack(
          children: [
            // // Action buttons background
            // Positioned.fill(
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.end,
            //     children: [
            //       _buildActionButton(
            //         label: TranslationKeys.chatMore.tr(ref),
            //         color: AppColor.activeBlue,
            //         onTap: _onMoreTap,
            //       ),
            //       _buildActionButton(
            //         label: TranslationKeys.chatDelete.tr(ref),
            //         color: Colors.redAccent,
            //         onTap: _onDeleteTap,
            //       ),
            //     ],
            //   ),
            // ),
            // Main tile content
            Transform.translate(
              offset: Offset(_dragOffset, 0),
              child: GestureDetector(
                onTap: _isOpen
                    ? _resetPosition
                    : () {
                        // Notice chats (isReadonly): otherUserId is null, can still open to view
                        context.push(
                          RoutePath.chatDetail,
                          extra: {
                            'conversationId': widget.thread.id,
                            'otherUserId': widget.thread.otherUserId ?? 0,
                            'contactName': widget.thread.title,
                            'contactAvatarUrl': widget.thread.trailingImage,
                            'isReadonly': widget.thread.isReadonly,
                          },
                        );
                      },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  padding: EdgeInsetsGeometry.only(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    top: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AvatarBadge(
                        thread: widget.thread,
                        isUserOnline: (widget.thread.onlineStatus ?? 0) == 1,
                        isUserInRoom: (widget.thread.isRoomJoin ?? 0) == 1,
                        // thread: widget.thread,
                        // isUserOnline: isActive,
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
                                    widget.thread.title,
                                    style: TextStyles.body(
                                      context,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                AppText(
                                  widget.thread.time,
                                  style: TextStyles.caption(
                                    context,
                                  ).copyWith(color: Colors.black54),
                                ),
                              ],
                            ),
                            if (widget.thread.tag != null) ...[
                              AppSpacing.sizedBoxXs,
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xfff7f0ff),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: AppText(
                                  widget.thread.tag!,
                                  style: TextStyles.caption(context).copyWith(
                                    fontSize: 10,
                                    color: AppColor.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            AppSpacing.sizedBoxXs,
                            AppText(
                              widget.thread.message,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.viewAllBtn(context).copyWith(
                                color: Colors.black54,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.md),
                      // Column(
                      //   children: [
                      if (widget.thread.unreadCount > 0)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                            // borderRadius: BorderRadius.circular(12),
                          ),
                          // child: AppText(
                          //   '${widget.thread.unreadCount}',
                          //   style: TextStyles.caption(context).copyWith(
                          //     color: AppColor.white,
                          //     fontWeight: FontWeight.w700,
                          //   ),
                          // ),
                        ),
                      //     else
                      //       const SizedBox(height: 18),
                      //   ],
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AppButton(
        height: double.infinity,
        shadowAllowed: false,
        width: ScreenSize.width / 6,
        text: label,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        borderRadius: 0,
        color: color,
        isEnabled: true,
        fSize: AspectSize.scale(context, 12),
      ),
    );
  }
}

class AvatarBadge extends ConsumerWidget {
  final bool isUserOnline;
  final bool isUserInRoom; // 👈 new
  final ChatThread thread;

  const AvatarBadge({
    super.key,
    required this.thread,
    required this.isUserOnline,
    required this.isUserInRoom, // 👈 new
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CachedCircleAvatar(
          imageUrl: thread.icon,
          radius: AspectSize.scale(context, 20),
          emptyIcon: thread.isReadonly ? Icons.notifications : Icons.person,
        ),

        /// 👇 Equalizer only when user is in room (isRoomJoin == 1)
        if (isUserInRoom)
          Positioned(
            right: 4,
            bottom: 0.1,
            child: Container(
              height: 15,
              width: 30,
              decoration: BoxDecoration(
                color: AppColor.activeBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Equalizer(
                  barCount: 3,
                  barWidth: 2.5,
                  maxBarHeight: 12,
                  minBarHeight: 5,
                  barColor: AppColor.white,
                ),
              ),
            ),
          ),

        /// 🟢 Online dot (onlineStatus == 1)
        if (isUserOnline)
          Positioned(
            right: 3.5,
            bottom: 3.5,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: CupertinoColors.activeGreen,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
            ),
          ),

        /// ✔️ Verified badge (agar aapko chahiye to as‑is)
        if (thread.isOfficial)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColor.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Icon(Icons.verified, color: AppColor.primary, size: 14),
            ),
          ),
      ],
    );
  }
}

// class AvatarBadge extends ConsumerWidget {
//   final bool isUserOnline;
//   final ChatThread thread;
//
//   const AvatarBadge({
//     super.key,
//     required this.thread,
//     required this.isUserOnline,
//   });
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // final user = ref.watch(userProvider);
//
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         CachedCircleAvatar(
//           imageUrl: thread.icon,
//           radius: AspectSize.scale(context, 20),
//           emptyIcon: thread.isReadonly ? Icons.notifications : Icons.person,
//         ),
//
//         /// 👇 Equalizer only when user is in room
//         if (isUserOnline)
//           Positioned(
//             right: 4,
//             bottom: 0.1,
//             child: Container(
//               height: 15,
//               width: 30,
//               decoration: BoxDecoration(
//                 color: AppColor.activeBlue,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Center(
//                 child: Equalizer(
//                   barCount: 3,
//                   barWidth: 2.5,
//                   maxBarHeight: 12,
//                   minBarHeight: 5,
//                   barColor: AppColor.white,
//                 ),
//               ),
//             ),
//           ),
//
//         /// 🟢 Online dot
//         if (isUserOnline)
//           Positioned(
//             right: 3.5,
//             bottom: 3.5,
//             child: Container(
//               width: 8,
//               height: 8,
//               decoration: BoxDecoration(
//                 color: CupertinoColors.activeGreen,
//                 shape: BoxShape.circle,
//                 boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
//               ),
//             ),
//           ),
//
//         /// ✔️ Verified badge
//         if (isUserOnline && thread.isOfficial)
//           Positioned(
//             right: -2,
//             bottom: -2,
//             child: Container(
//               padding: EdgeInsets.all(AppSpacing.xs),
//               decoration: BoxDecoration(
//                 color: AppColor.white,
//                 borderRadius: BorderRadius.circular(10),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withValues(alpha: .1),
//                     blurRadius: 4,
//                   ),
//                 ],
//               ),
//               child: Icon(Icons.verified, color: AppColor.primary, size: 14),
//             ),
//           ),
//       ],
//     );
//   }
// }

//
// class AvatarBadge extends StatelessWidget {
//   final bool isUserOnline;
//   const AvatarBadge({
//     super.key,
//     required this.thread,
//     required this.isUserOnline,
//   });
//
//   final ChatThread thread;
//
//   @override
//   Widget build(BuildContext context) {
//     final user = ref.watch(userProvider);
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         CachedCircleAvatar(
//           imageUrl: thread.icon,
//           radius: AspectSize.scale(context, 20),
//           emptyIcon: thread.isReadonly ? Icons.notifications : Icons.person,
//         ),
//
//         Positioned(
//           right: 4,
//           bottom: 0.1,
//           child: Container(
//             height: 15,
//             width: 30,
//             decoration: BoxDecoration(
//               color: AppColor.activeBlue,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Center(
//               child: Equalizer(
//                 barCount: 3,
//                 barWidth: 2.5,
//                 maxBarHeight: 12,
//                 minBarHeight: 5,
//                 barColor: AppColor.white,
//               ),
//             ),
//           ),
//         ),
//
//         if (isUserOnline)
//           // if (user?.onlineStatus)
//           Positioned(
//             right: 3.5,
//             bottom: 3.5,
//             child: Container(
//               width: 8,
//               height: 8,
//               decoration: BoxDecoration(
//                 color: CupertinoColors.activeGreen,
//
//                 shape: BoxShape.circle,
//                 boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
//               ),
//             ),
//           ),
//         if (isUserOnline)
//           if (thread.isOfficial)
//             Positioned(
//               right: -2,
//               bottom: -2,
//               child: Container(
//                 padding: EdgeInsets.all(AppSpacing.xs),
//                 decoration: BoxDecoration(
//                   color: AppColor.white,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withValues(alpha: .1),
//                       blurRadius: 4,
//                     ),
//                   ],
//                 ),
//                 child: Icon(Icons.verified, color: AppColor.primary, size: 14),
//               ),
//             ),
//       ],
//     );
//   }
// }
