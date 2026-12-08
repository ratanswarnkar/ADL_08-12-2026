import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_position_registry.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/providers/lucky_gift_animation_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/utils/seat_position_calculator.dart';
import 'package:grandMastii/features/voice_party/widgets/lucky_gift_throw_animation.dart';

/// Overlay that shows lucky gift throw animation when provider is set.
/// Uses Overlay.insert to ensure animation appears above everything.
class LuckyGiftThrowOverlay extends ConsumerStatefulWidget {
  const LuckyGiftThrowOverlay({super.key});

  @override
  ConsumerState<LuckyGiftThrowOverlay> createState() =>
      _LuckyGiftThrowOverlayState();
}

class _LuckyGiftThrowOverlayState extends ConsumerState<LuckyGiftThrowOverlay> {
  OverlayEntry? _overlayEntry;
  bool _waitingForAnchors = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkAndShowOverlay();
  }

  void _checkAndShowOverlay() {
    final data = ref.read(luckyGiftAnimationProvider);
    if (data == null) {
      _removeOverlay();
      return;
    }
    _removeOverlay(); // Remove any existing before showing new

    final registry = GameEmojiPositionRegistry.instance;
    final hasLiveAnchor = data.receiverIds.any(
      (id) => registry.globalCenterFor(id.toString()) != null,
    );
    if (!hasLiveAnchor && !_waitingForAnchors) {
      _waitingForAnchors = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkAndShowOverlay();
      });
      return;
    }
    _waitingForAnchors = false;

    final positions = _resolveDestinationPositions(data);

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned.fill(
          child: IgnorePointer(
            child: LuckyGiftThrowAnimation(
              giftImageUrl: data.giftImageUrl,
              destinationPositions: positions,
              count: data.count,
              onComplete: () {
                ref.read(luckyGiftAnimationProvider.notifier).clear();
                _removeOverlay();
              },
            ),
          ),
        );
      },
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
  }

  /// Prefer live seat widget centers so video / PK / game layouts stay accurate.
  List<Offset> _resolveDestinationPositions(LuckyGiftAnimationData data) {
    final roomState = ref.read(roomSocketProvider).roomState;
    final members = roomState.members;
    final maxSeats = roomState.room?.maxUsers ?? 23;
    final hostId = roomState.room?.hostId;
    final screenSize = MediaQuery.of(context).size;
    final calc = SeatPositionCalculator(
      screenSize: screenSize,
      maxSeats: maxSeats,
    );
    final registry = GameEmojiPositionRegistry.instance;

    final List<Offset> positions = [];
    if (data.toRoomCenter) {
      positions.add(Offset(screenSize.width / 2, screenSize.height * 0.48));
      return positions;
    }

    for (final userId in data.receiverIds) {
      final live = registry.globalCenterFor(userId.toString());
      if (live != null) {
        positions.add(live);
        continue;
      }

      RoomMember? member;
      for (final m in members) {
        if (m.userId == userId && m.leftAt == null) {
          member = m;
          break;
        }
      }
      int? seatPosition = member?.micPosition;
      if (seatPosition == null && userId == hostId) seatPosition = 1;
      if (seatPosition != null) {
        positions.add(
          calc.getPositionForSeat(seatPosition) - const Offset(0, 10),
        );
      }
    }
    if (positions.isEmpty) {
      positions.add(Offset(screenSize.width / 2, screenSize.height / 2));
    }
    return positions;
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LuckyGiftAnimationData?>(luckyGiftAnimationProvider, (
      prev,
      next,
    ) {
      if (next == null) {
        _removeOverlay();
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _checkAndShowOverlay();
        });
      }
    });
    return const SizedBox.shrink();
  }
}
