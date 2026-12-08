import 'package:grandMastii/features/voice_party/providers/room_session_coordinator.dart';
import 'package:grandMastii/features/voice_party/widgets/minimized_room_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GlobalRoomOverlayWrapper extends StatelessWidget {
  final Widget child;

  const GlobalRoomOverlayWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          child,
          const MinimizedRoomOverlay(),
          const RoomReconnectBanner(),
        ],
      ),
    );
  }
}

/// Thin banner shown on every screen while the active room session is
/// reconnecting (slow / lost network). The seat is held on the server for the
/// grace period, so the user is not removed from the room meanwhile.
class RoomReconnectBanner extends ConsumerWidget {
  const RoomReconnectBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(roomSessionCoordinatorProvider);
    final visible = phase == RoomSessionPhase.reconnecting;
    final topInset = MediaQueryData.fromView(View.of(context)).padding.top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          offset: visible ? Offset.zero : const Offset(0, -1.2),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: visible ? 1 : 0,
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: EdgeInsets.only(
                  top: topInset + 6,
                  bottom: 6,
                  left: 16,
                  right: 16,
                ),
                color: const Color(0xE6B26A00),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Reconnecting to the room… your seat is being held',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
