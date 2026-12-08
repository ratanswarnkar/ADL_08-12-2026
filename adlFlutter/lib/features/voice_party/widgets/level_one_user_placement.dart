import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_anchor.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_ids.dart';
import 'package:grandMastii/features/voice_party/models/emoji_reaction.dart';
import 'package:grandMastii/features/voice_party/models/voice_party_participant.dart';
import 'package:grandMastii/features/voice_party/widgets/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/room_socket_provider.dart';

class _SeatArrangement {
  const _SeatArrangement({
    required this.hostSeats,
    required this.gridSeats,
    this.gridColumns = 5,
  });

  final int hostSeats;
  final int gridSeats;
  final int gridColumns;
}

class LevelOneUserPlacement extends ConsumerStatefulWidget {
  const LevelOneUserPlacement({
    super.key,
    required this.participants,
    this.maxSeats = 23,
    this.onSeatTap,
    this.onParticipantTap,
    this.scrollHorizontal = false,
    this.compactHorizontal = false,
    this.registerGameEmojiAnchors = true,
  });

  final List<VoicePartyParticipant> participants;
  final int maxSeats;
  final ValueChanged<int>? onSeatTap;
  final ValueChanged<int>? onParticipantTap;

  final bool scrollHorizontal;
  final bool compactHorizontal;
  /// When true, seated profiles register fly-animation anchor positions.
  final bool registerGameEmojiAnchors;
  @override
  ConsumerState<LevelOneUserPlacement> createState() =>
      _LevelOneUserPlacementState();
}

class _LevelOneUserPlacementState extends ConsumerState<LevelOneUserPlacement> {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final seats = widget.participants.take(widget.maxSeats).toList();
        final roomSocketState = ref.watch(roomSocketProvider);
        final roomState = roomSocketState.roomState;
        final isHostOrAdmin = roomState.isCurrentUserHostOrAdmin();

        // Calculate seat arrangement based on maxSeats
        final seatArrangement = _getSeatArrangement(widget.maxSeats);

        return Stack(
          children: [
            if (widget.scrollHorizontal)
              Container(
                color: Colors.transparent,
                height: _horizontalSeatHeight(context),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.maxSeats,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, seatIndex) {
                    final participant = seatIndex < seats.length
                        ? seats[seatIndex]
                        : VoicePartyParticipant.placeholder(
                            id: 'placeholder_$seatIndex',
                            isLocked: false,
                          );
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _buildSeatItem(
                        context,
                        ref,
                        participant,
                        seatIndex,
                        isHostSeat: seatIndex == 0,
                        isHostOrAdmin: isHostOrAdmin,
                        roomSocketState: roomSocketState,
                        roomState: roomState,
                      ),
                    );
                  },
                ),
              )
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Host seats at the top
                  if (seatArrangement.hostSeats > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(seatArrangement.hostSeats, (
                            index,
                          ) {
                            final seatIndex = index;
                            final participant = seatIndex < seats.length
                                ? seats[seatIndex]
                                : VoicePartyParticipant.placeholder(
                                    id: 'placeholder_$seatIndex',
                                    isLocked: false,
                                  );
                            // Only the first seat in the top row is the actual host seat
                            final isActualHostSeat = index == 0;
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index < seatArrangement.hostSeats - 1
                                    ? 5
                                    : 0,
                              ),
                              child: SizedBox(
                                width: _getSeatWidth(context),
                                child: AspectRatio(
                                  aspectRatio: 0.85,
                                  child: _buildSeatItem(
                                    context,
                                    ref,
                                    participant,
                                    seatIndex,
                                    isHostSeat: isActualHostSeat,
                                    isHostOrAdmin: isHostOrAdmin,
                                    roomSocketState: roomSocketState,
                                    roomState: roomState,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                  // Regular seats in grid
                  if (seatArrangement.gridSeats > 0)
                    GridView.builder(
                      itemCount: seatArrangement.gridSeats,
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: seatArrangement.gridColumns,
                        crossAxisSpacing: 4,
                        mainAxisSpacing: 4,
                        childAspectRatio: 0.8,
                      ),
                      itemBuilder: (context, index) {
                        final seatIndex = seatArrangement.hostSeats + index;
                        final participant = seatIndex < seats.length
                            ? seats[seatIndex]
                            : VoicePartyParticipant.placeholder(
                                id: 'placeholder_$seatIndex',
                                isLocked: false,
                              );
                        return _buildSeatItem(
                          context,
                          ref,
                          participant,
                          seatIndex,
                          isHostSeat: false,
                          isHostOrAdmin: isHostOrAdmin,
                          roomSocketState: roomSocketState,
                          roomState: roomState,
                        );
                      },
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  double _horizontalSeatHeight(BuildContext context) {
    final seatWidth = _getSeatWidth(context);
    return seatWidth * (widget.compactHorizontal ? 0.96 : 1.2);
  }

  double _getSeatWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = AppSpacing.sm * 2;
    final totalSpacing = 5 * 4; // 4 gaps between 5 items (max possible)
    final baseWidth = (screenWidth - horizontalPadding - totalSpacing) / 5;
    if (widget.scrollHorizontal && widget.compactHorizontal) {
      return baseWidth * 0.58;
    }
    return baseWidth;
  }

  _SeatArrangement _getSeatArrangement(int maxSeats) {
    switch (maxSeats) {
      case 9:
        // 1 host seat at top, then 4x2 grid (8 seats) below
        return _SeatArrangement(hostSeats: 1, gridSeats: 8, gridColumns: 4);
      case 13:
        // 1 host seat at top, then 4x3 grid (12 seats) below
        return _SeatArrangement(hostSeats: 1, gridSeats: 12, gridColumns: 4);
      case 18:
        // 3 seats at top (1 host + 2 regular), then 5x3 grid (15 seats) below
        return _SeatArrangement(hostSeats: 3, gridSeats: 15, gridColumns: 5);
      case 23:
        // 3 seats at top (1 host + 2 regular), then 5x4 grid (20 seats) below
        return _SeatArrangement(hostSeats: 3, gridSeats: 20, gridColumns: 5);
      default:
        // Fallback: 1 host seat + remaining in 5 columns
        final gridSeats = maxSeats - 1;
        return _SeatArrangement(
          hostSeats: 1,
          gridSeats: gridSeats,
          gridColumns: 5,
        );
    }
  }

  Widget _buildSeatItem(
    BuildContext context,
    WidgetRef ref,
    VoicePartyParticipant participant,
    int seatIndex, {
    required bool isHostSeat,
    required bool isHostOrAdmin,
    required RoomSocketState roomSocketState,
    required dynamic roomState,
  }) {
    final isPlaceholder = participant.isPlaceholder;
    final isLocked = participant.isLocked;

    // Extract user ID from participant ID
    int? userId;
    if (!isPlaceholder && participant.id.isNotEmpty) {
      try {
        // Try parsing directly first (for format "123")
        userId = int.tryParse(participant.id);

        // If that fails, try splitting by "_" (for format "user_123")
        if (userId == null) {
          final parts = participant.id.split('_');
          if (parts.length > 1) {
            userId = int.tryParse(parts.last);
          }
        }
      } catch (e) {
        // Invalid ID format
        userId = null;
      }
    }

    // Get emoji reaction for this user
    final emojiReaction = userId != null
        ? roomSocketState.activeEmojiReactions[userId]
        : null;

    // When seat has participant: let UserProfile's onTap handle it (profile navigation).
    // When seat is empty or locked: handle seat tap here.
    return GestureDetector(
      onTap: isLocked && !isHostOrAdmin
          ? () {
              showInfoMessage(
                context,
                'Sorry, the seat you are looking for that is locked by admin. please select another available seat',
              );
            }
          : isPlaceholder && widget.onSeatTap != null
          ? () =>
                widget.onSeatTap!(seatIndex + 1) // Position is 1-indexed
          : null,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: AlignmentGeometry.center,
        children: [
          _seatProfileWithOptionalAnchor(
            participant: participant,
            emojiReaction: emojiReaction,
            isHostSeat: isHostSeat,
            userId: userId,
            isPlaceholder: isPlaceholder,
            seatNumber: seatIndex + 1,
          ),
          // Show a subtle indicator when actions are available for host/admin
          if (isHostOrAdmin && !isPlaceholder && userId != null)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _seatProfileWithOptionalAnchor({
    required VoicePartyParticipant participant,
    required EmojiReaction? emojiReaction,
    required bool isHostSeat,
    required int? userId,
    required bool isPlaceholder,
    required int seatNumber,
  }) {
    Widget profile = UserProfile(
      participant: participant,
      emojiReaction: emojiReaction,
      isHostSeat: isHostSeat,
      compact: widget.compactHorizontal && widget.scrollHorizontal,
      seatNumber: seatNumber,
      onTap: !isPlaceholder &&
              userId != null &&
              widget.onParticipantTap != null
          ? () => widget.onParticipantTap!(userId)
          : null,
    );

    if (widget.registerGameEmojiAnchors && !isPlaceholder && userId != null) {
      final anchorId = GameEmojiIds.normalize(userId.toString());
      if (anchorId != null) {
        profile = GameEmojiAnchor(playerId: anchorId, child: profile);
      }
    }

    return profile;
  }
}
