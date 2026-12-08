import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/extensions/translation_extension.dart';
import '../../../core/localization/models/translation_keys.dart';
import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_messaging.dart';

import '../../auth/models/my_room.dart';
import '../../chat/view/chat_screen.dart';
import '../../e-commerce/view/ecom_root_screen.dart';
import '../../home/view/hicat_home_screen.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../profile/view/profile_screen.dart';
import '../../party/providers/live_room_socket_provider.dart';
import '../../voice_party/providers/room_socket_provider.dart';

import '../controller/bottom_nav_controller.dart';
import '../controller/bottom_nav_state.dart';
import '../widgets/bottom_nav_bar.dart';

class BottomNavigationScreen extends ConsumerStatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  ConsumerState<BottomNavigationScreen> createState() =>
      _BottomNavigationScreenState();
}

class _BottomNavigationScreenState
    extends ConsumerState<BottomNavigationScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(liveRoomSocketControllerProvider.notifier).refreshRooms();
    });
  }

  // 🎤 HANDLE MY ROOM
  void _handleMyRoom() {
    if (!mounted) return;

    final userAsync = ref.read(localUserProvider);
    final user = userAsync.maybeWhen(data: (data) => data, orElse: () => null);

    if (user?.myRoom != null && user!.myRoom!.roomCode.isNotEmpty) {
      _joinMyRoom(user.myRoom!);
    } else {
      context.push(RoutePath.createRoom);
    }
  }

  // Future<void> _handleMyRoom() async {
  //   if (!mounted) return;
  //
  //   final userAsync = ref.read(localUserProvider);
  //   final user = userAsync.maybeWhen(data: (data) => data, orElse: () => null);
  //
  //   if (user?.myRoom != null && user!.myRoom!.roomCode.isNotEmpty) {
  //     final result = await Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (_) => const SizedBox(), // replace with your room screen
  //       ),
  //     );
  //
  //     // 🔥 USER EXITED ROOM
  //     if (result == true && mounted) {
  //       ref.read(bottomNavControllerProvider.notifier).setIndex(0);
  //       return;
  //     }
  //
  //     _joinMyRoom(user.myRoom!);
  //   } else {
  //     context.push(RoutePath.createRoom);
  //   }
  // }

  // 🎧 JOIN ROOM
  void _joinMyRoom(MyRoom room) {
    if (!mounted) return;

    final roomCode = room.roomCode;
    final roomId = room.id;

    showInfoMessage(context, TranslationKeys.homeJoiningRoom.tr(ref));

    final roomSocketNotifier = ref.read(roomSocketProvider.notifier);

    roomSocketNotifier
        .joinRoom(
          roomCode: roomCode,
          context: context,
          shouldCheckPassword: true,
          isLocked: room.isLocked,
          roomTitle: room.title,
          roomPassword: room.roomPassword,
          hostId: room.hostId,
        )
        .then((success) {
          if (!mounted) return;

          if (success) {
            context.go(
              RoutePath.voicePartyScreen,
              extra: {'roomId': roomId, 'roomCode': roomCode},
            );
          } else {
            final errorMessage = ref.read(roomSocketProvider).errorMessage;
            if (isRoomJoinCancelled(errorMessage)) {
              return;
            }

            showErrorMessage(context, joinRoomErrorText(errorMessage));
            if (errorMessage != null &&
                !errorMessage.toLowerCase().contains('not found')) {
              return;
            }

            ref.invalidate(localUserProvider);
            context.push(RoutePath.createRoom);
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bottomNavControllerProvider);
    final controller = ref.read(bottomNavControllerProvider.notifier);

    return Scaffold(
      extendBody: true,

      // 🧠 BODY
      body: IndexedStack(
        index: state.currentIndex,
        children: const [
          HicatHomeScreen(),
          SizedBox(), // 🛒 e-commerce (push only)
          SizedBox(), // 🎤 my room (function only)
          ChatScreen(),
          ProfileScreen(),
        ],
      ),

      // 🔥 BOTTOM NAV
      bottomNavigationBar: BottomNavBar(
        currentIndex: state.currentIndex,
        items: ref.watch(bottomNavItemsProvider),
        onItemSelected: (index) {
          if (index == 1) {
            // 🛒 E-commerce screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ECommerceRootScreen()),
            );
          } else if (index == 2) {
            // 🎤 MY ROOM FUNCTION CALL
            controller.setIndex(index);
            _handleMyRoom();
          } else {
            controller.setIndex(index);
          }
        },
      ),
    );
  }
}
