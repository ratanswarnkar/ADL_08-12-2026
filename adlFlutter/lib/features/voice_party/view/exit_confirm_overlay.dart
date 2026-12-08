import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/route_config.dart';
import '../../game/helper/chess_voice_room_join_helper.dart';
import '../../game/helper/ludo_voice_room_helper.dart';
import '../../game/ludo_game/online/provider/online_game_provider.dart';
import '../../game/services/game_services.dart';
import 'package:provider/provider.dart' as provider_pkg;
import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_sizing.dart' show ScreenSize, AspectSize;
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/loading_interaction_overlay.dart';
import '../../bottom_navigation/controller/bottom_nav_controller.dart';
import '../providers/audio_sharing_provider.dart';
import '../providers/room_minimize_provider.dart';
import '../providers/room_socket_provider.dart';
import '../providers/voice_party_call_provider.dart';

class ExitRoomConfirmOverlayScreen extends ConsumerWidget {
  const ExitRoomConfirmOverlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LoadingInteractionOverlay(
      isBlocking: false,
      child: GestureDetector(
        onTap: () => context.pop(false),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Material(
            color: Colors.black.withValues(alpha: .7),
            child: Container(
              width: ScreenSize.width,
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // MINIMIZE BUTTON
                  actionButton(context, Icons.close_fullscreen, 'Minimize', () {
                    ref.read(roomMinimizeProvider.notifier).minimizeRoom();
                    context.pop(false);
                    final router = ref.read(appRouterProvider);
                    Future.microtask(() {
                      router.go(RoutePath.home);
                      ref
                          .read(bottomNavControllerProvider.notifier)
                          .setIndex(0);
                    });
                  }),

                  actionButton(context, CupertinoIcons.power, 'Exit', () async {
                    // 1. Capture providers before any await
                    final roomSocketNotifier = ref.read(
                      roomSocketProvider.notifier,
                    );
                    final voiceCallNotifier = ref.read(
                      voicePartyCallProvider.notifier,
                    );
                    final audioNotifier = ref.read(
                      audioSharingProvider.notifier,
                    );
                    final roomMinimize = ref.read(
                      roomMinimizeProvider.notifier,
                    );
                    final bottomNav = ref.read(
                      bottomNavControllerProvider.notifier,
                    );
                    final router = ref.read(appRouterProvider);
                    final gameCon = provider_pkg.Provider.of<GameController>(
                      context,
                      listen: false,
                    );
                    final ludoGame =
                        provider_pkg.Provider.of<OnlineGameProvider>(
                          context,
                          listen: false,
                        );

                    await handleVoiceRoomChessOnExit(
                      ref: ref,
                      gameController: gameCon,
                    );
                    await handleVoiceRoomLudoOnExit(
                      ref: ref,
                      ludoGame: ludoGame,
                    );

                    // 2. UI exit
                    if (context.mounted) context.pop(false);

                    // Home par turant bhej do
                    Future.microtask(() {
                      router.go(RoutePath.home);
                      bottomNav.setIndex(0);
                    });

                    // 4. 🔥 CLEANUP & DATA WIPE
                    roomMinimize.exitRoom();
                    audioNotifier.stopAndDisposeAudio();

                    // FIX: Invalidate call outside/before the async gap to avoid "ref" error
                    ref.invalidate(roomSocketProvider);
                    ref.invalidate(audioSharingProvider);

                    try {
                      // Ab long running task ko await karein captured notifiers ke saath
                      await Future.wait([
                        roomSocketNotifier.leaveRoom(),
                        voiceCallNotifier.leaveRoom(),
                      ]);
                      debugPrint("✅ Room left and data wiped successfully");
                    } catch (e) {
                      debugPrint("❌ Cleanup error (Background): $e");
                    }
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget actionButton(
    BuildContext context,
    IconData icon,
    String label,
    void Function()? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColor.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: AspectSize.scale(context, 30),
              color: AppColor.white,
            ),
          ),
          AppSpacing.sizedBoxMd,
          AppText(
            label,
            fontWeight: FontWeight.w500,
            color: AppColor.white,
            fontSize: 18,
          ),
        ],
      ),
    );
  }
}
