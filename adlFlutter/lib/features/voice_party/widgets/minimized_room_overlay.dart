// import 'dart:async';
//
// import 'package:grandMastii/core/routes/route_config.dart';
// import 'package:grandMastii/core/routes/route_name.dart';
// import 'package:grandMastii/core/utils/app_sizing.dart';
// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
// import 'package:grandMastii/features/voice_party/providers/room_minimize_provider.dart';
// import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
// import 'package:grandMastii/features/game/helper/chess_voice_room_join_helper.dart';
// import 'package:grandMastii/features/game/helper/ludo_voice_room_helper.dart';
// import 'package:grandMastii/features/game/ludo_game/online/provider/online_game_provider.dart';
// import 'package:grandMastii/features/game/services/game_services.dart';
// import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
// import 'package:provider/provider.dart' as provider_pkg;
// import 'package:grandMastii/features/voice_party/services/room_theme_service.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// class MinimizedRoomOverlay extends ConsumerStatefulWidget {
//   const MinimizedRoomOverlay({super.key});
//
//   @override
//   ConsumerState<MinimizedRoomOverlay> createState() =>
//       _MinimizedRoomOverlayState();
// }
//
// class _MinimizedRoomOverlayState extends ConsumerState<MinimizedRoomOverlay>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _discRotationController;
//
//   @override
//   void initState() {
//     super.initState();
//     _discRotationController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 4),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _discRotationController.dispose();
//     super.dispose();
//   }
//
//   void _restoreRoom() {
//     final controller = ref.read(roomMinimizeProvider.notifier);
//     controller.restoreRoom();
//     final callController = ref.read(voicePartyCallProvider.notifier);
//     callController.enableAutoConnect();
//     callController.ensureConnected();
//     // Get current room from socket state - MUST pass roomId/roomCode so we rejoin
//     // the SAME room, not a random one (was causing wrong room join on restore)
//     final roomSocketState = ref.read(roomSocketProvider);
//     final room = roomSocketState.roomState.room;
//     final roomId = room?.id;
//     final roomCode = room?.roomCode;
//     final router = ref.read(appRouterProvider);
//     router.go(
//       RoutePath.voicePartyScreen,
//       extra: {
//         if (roomId != null) 'roomId': roomId,
//         if (roomCode != null && roomCode.isNotEmpty) 'roomCode': roomCode,
//       },
//     );
//   }
//
//   void _leaveRoom() {
//     final gameCon = provider_pkg.Provider.of<GameController>(
//       context,
//       listen: false,
//     );
//     final ludoGame = provider_pkg.Provider.of<OnlineGameProvider>(
//       context,
//       listen: false,
//     );
//     ref.read(roomMinimizeProvider.notifier).exitRoom();
//     ref.read(audioSharingProvider.notifier).stopAndDisposeAudio();
//     ref.read(appRouterProvider).go(RoutePath.home);
//     unawaited(
//       Future.wait([
//         handleVoiceRoomChessOnExit(ref: ref, gameController: gameCon),
//         handleVoiceRoomLudoOnExit(ref: ref, ludoGame: ludoGame),
//         ref.read(roomSocketProvider.notifier).leaveRoom(),
//         ref.read(voicePartyCallProvider.notifier).leaveRoom(),
//       ]),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final roomState = ref.watch(roomMinimizeProvider);
//
//     if (!roomState.isVisible || roomState.state != RoomState.minimized) {
//       return const SizedBox.shrink();
//     }
//
//     final room = ref.watch(roomSocketProvider).roomState.room;
//     final themeId = room?.themeId ?? 1;
//     final themeImageUrl = RoomThemeService.getThemeImageUrl(ref, themeId);
//     final isNetworkImage = RoomThemeService.isNetworkUrl(themeImageUrl);
//     final ImageProvider themeImage = isNetworkImage
//         ? CachedNetworkImageProvider(themeImageUrl)
//         : AssetImage(themeImageUrl);
//
//     return Positioned(
//       right: 0,
//       bottom: ScreenSize.height / 4,
//       // left: _position!.dx - 40,
//       // top: _position!.dy - 40,
//       child: Container(
//         padding: EdgeInsets.all(2),
//         decoration: BoxDecoration(
//           border: Border.all(color: AppColor.white, width: 1),
//           color: AppColor.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(30),
//             bottomLeft: Radius.circular(30),
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withValues(alpha: 0.2),
//               blurRadius: 4,
//               spreadRadius: 2,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             GestureDetector(
//               onTap: _restoreRoom,
//               child: RotationTransition(
//                 turns: _discRotationController,
//                 child: CircleAvatar(
//                   radius: AspectSize.scale(context, 15),
//                   backgroundImage: themeImage,
//                 ),
//               ),
//             ),
//             AppSpacing.sizedBoxSm,
//             GestureDetector(
//               onTap: _leaveRoom,
//               child: Padding(
//                 padding: const EdgeInsets.only(right: 8),
//                 child: Icon(CupertinoIcons.power, color: Colors.grey),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_minimize_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/game/helper/chess_voice_room_join_helper.dart';
import 'package:grandMastii/features/game/helper/ludo_voice_room_helper.dart';
import 'package:grandMastii/features/game/ludo_game/online/provider/online_game_provider.dart';
import 'package:grandMastii/features/game/services/game_services.dart';
import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
import 'package:provider/provider.dart' as provider_pkg;
import 'package:grandMastii/features/voice_party/services/room_theme_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/features/voice_party/providers/room_session_coordinator.dart';

class MinimizedRoomOverlay extends ConsumerStatefulWidget {
  const MinimizedRoomOverlay({super.key});

  @override
  ConsumerState<MinimizedRoomOverlay> createState() =>
      _MinimizedRoomOverlayState();
}

class _MinimizedRoomOverlayState extends ConsumerState<MinimizedRoomOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _discRotationController;

  @override
  void initState() {
    super.initState();
    _discRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _discRotationController.dispose();
    super.dispose();
  }

  void _restoreRoom() {
    final controller = ref.read(roomMinimizeProvider.notifier);
    controller.restoreRoom();

    final callController = ref.read(voicePartyCallProvider.notifier);
    callController.enableAutoConnect();
    callController.ensureConnected();

    final roomSocketState = ref.read(roomSocketProvider);
    final room = roomSocketState.roomState.room;
    final roomId = room?.id;
    final roomCode = room?.roomCode;
    final router = ref.read(appRouterProvider);

    router.go(
      RoutePath.voicePartyScreen,
      extra: {
        if (roomId != null) 'roomId': roomId,
        if (roomCode != null && roomCode.isNotEmpty) 'roomCode': roomCode,
      },
    );
  }

  void _showExitConfirmation() {
    final router = ref.read(appRouterProvider);
    final rootContext = router.routerDelegate.navigatorKey.currentContext;

    if (rootContext == null) return;

    showDialog(
      context: rootContext,
      builder: (innerContext) => AlertDialog(
        backgroundColor: const Color(0xFF1D001C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const AppText(
          "Leave Room?",
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        content: const AppText(
          "Are you sure you want to leave the voice room?",
          color: Colors.white70,
          fontSize: 14,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(innerContext),
            child: const AppText("Cancel", color: Colors.grey),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(innerContext);
              _performFullLeave(rootContext);
            },
            child: const AppText(
              "Exit",
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _performFullLeave(BuildContext dialogContext) {
    // 1. Capture everything first (Important!)
    final gameCon = provider_pkg.Provider.of<GameController>(
      dialogContext,
      listen: false,
    );
    final ludoGame = provider_pkg.Provider.of<OnlineGameProvider>(
      dialogContext,
      listen: false,
    );

    final roomSocketNotifier = ref.read(roomSocketProvider.notifier);
    final voiceCallNotifier = ref.read(voicePartyCallProvider.notifier);
    final audioNotifier = ref.read(audioSharingProvider.notifier);
    final roomMinimize = ref.read(roomMinimizeProvider.notifier);
    final router = ref.read(appRouterProvider);

    // 2. Hide UI immediately
    roomMinimize.exitRoom();

    // 3. Call cleanup functions BEFORE invalidating/disposing
    // HATH KA HATH INVALDIATE NA KAREIN, warna crash hoga
    unawaited(
      Future.wait([
        handleVoiceRoomChessOnExit(ref: ref, gameController: gameCon),
        handleVoiceRoomLudoOnExit(ref: ref, ludoGame: ludoGame),
        roomSocketNotifier
            .leaveRoom(), // Yeh call jab tak provider zinda hai tabhi chalega
        voiceCallNotifier.leaveRoom(),
      ]).then((_) {
        // Jab server leave ho jaye, tab memory clear karein (Optional)
        debugPrint("✅ Background Cleanup Done");
      }),
    );

    // 4. Final UI Navigation & Audio stop
    audioNotifier.stopAndDisposeAudio();
    router.go(RoutePath.home);

    // 🔥 NOTE: ref.invalidate() ko yahan se hata diya hai taaki crash na ho.
    // leaveRoom() khud state ko reset kar deta hai.
  }

  @override
  Widget build(BuildContext context) {
    // Keep the session coordinator alive for the whole app lifetime
    // (foreground service, reconnect handling, notification tap).
    final phase = ref.watch(roomSessionCoordinatorProvider);
    final roomMinimizeState = ref.watch(roomMinimizeProvider);
    final roomSocketState = ref.watch(roomSocketProvider);

    if (!roomMinimizeState.isVisible ||
        roomMinimizeState.state != RoomState.minimized ||
        !roomSocketState.isJoined) {
      return const SizedBox.shrink();
    }

    final room = roomSocketState.roomState.room;
    final themeId = room?.themeId ?? 1;
    final themeImageUrl = RoomThemeService.getThemeImageUrl(ref, themeId);
    final isNetworkImage = RoomThemeService.isNetworkUrl(themeImageUrl);

    final ImageProvider themeImage = isNetworkImage
        ? CachedNetworkImageProvider(themeImageUrl)
        : AssetImage(themeImageUrl) as ImageProvider;

    final reconnecting = phase == RoomSessionPhase.reconnecting;
    final call = ref.watch(voicePartyCallProvider);
    final onSeat = roomSocketState.roomState.currentUserPosition != null;
    final IconData micIcon;
    final Color micColor;
    final String micLabel;
    if (!onSeat) {
      micIcon = CupertinoIcons.headphones;
      micColor = Colors.white70;
      micLabel = 'Listening';
    } else if (call.isMuted) {
      micIcon = CupertinoIcons.mic_slash_fill;
      micColor = Colors.white70;
      micLabel = 'Microphone muted';
    } else {
      micIcon = CupertinoIcons.mic_fill;
      micColor = const Color(0xFF3DDC84);
      micLabel = 'Microphone on';
    }
    final title = (room?.title.trim().isNotEmpty ?? false)
        ? room!.title.trim()
        : 'Voice room';

    return Positioned(
      right: 0,
      bottom: ScreenSize.height / 4,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
            color: const Color(0xFF1D001C).withOpacity(0.92),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              bottomLeft: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(-2, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: 'Return to $title',
                child: GestureDetector(
                  onTap: _restoreRoom,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          RotationTransition(
                            turns: _discRotationController,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: CircleAvatar(
                                radius: AspectSize.scale(context, 16),
                                backgroundImage: themeImage,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: reconnecting
                                    ? const Color(0xFFFFB300)
                                    : const Color(0xFF3DDC84),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF1D001C),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              title,
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AppText(
                              reconnecting ? 'Reconnecting…' : 'Live',
                              color: reconnecting
                                  ? const Color(0xFFFFB300)
                                  : Colors.white60,
                              fontSize: 10,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Semantics(
                        label: micLabel,
                        child: Icon(micIcon, color: micColor, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'Leave room',
                child: GestureDetector(
                  onTap: _showExitConfirmation,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.only(right: 12, left: 10),
                    child: Icon(
                      CupertinoIcons.power,
                      color: Colors.redAccent,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
