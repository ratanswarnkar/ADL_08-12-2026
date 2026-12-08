import 'dart:math' as math;

import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/applied_effect/providers/applied_effect_provider.dart';
import 'package:grandMastii/features/auth/models/applied_effect.dart';
import 'package:grandMastii/features/voice_party/models/emoji_reaction.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/models/voice_party_participant.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/vip/providers/vip_provider.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_urls.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_visual.dart';

class UserProfile extends ConsumerStatefulWidget {
  final VoicePartyParticipant participant;
  final VoidCallback? onTap;
  final EmojiReaction? emojiReaction;
  final bool isHostSeat;
  final bool compact;
  final int? seatNumber;

  const UserProfile({
    super.key,
    required this.participant,
    this.onTap,
    this.emojiReaction,
    this.isHostSeat = false,
    this.compact = false,
    this.seatNumber,
  });

  @override
  ConsumerState<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends ConsumerState<UserProfile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _controller.repeat();
    // When seat mounts, refresh to show worn frame (own + others)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final participantUserId = _parseParticipantUserId(widget.participant.id);
      final currentUserId = ref.read(roomSocketProvider).currentUserId;
      if (participantUserId != null) {
        if (participantUserId == currentUserId) {
          ref.invalidate(localUserProvider);
          ref.invalidate(appliedFrameForUserProvider);
        } else {
          ref.invalidate(visitedUserProfileProvider(participantUserId));
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildEmojiReaction(String emoji) {
    final value = emoji.trim();
    if (GameEmojiUrls.isLottie(value) || GameEmojiUrls.isGif(value)) {
      return GameEmojiVisual(url: value, size: 56, animate: true);
    }
    return Text(emoji, style: const TextStyle(fontSize: 48));
  }

  @override
  void didUpdateWidget(UserProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final participant = widget.participant;
    final roomSocketState = ref.watch(roomSocketProvider);
    final participantUserId = _parseParticipantUserId(participant.id);
    // Always fetch profile for other users: VIP fallback + applied frame (purchased/worn)
    final isOtherUser =
        participantUserId != null &&
        participantUserId != roomSocketState.currentUserId;
    final profileAsync = isOtherUser
        ? ref.watch(visitedUserProfileProvider(participantUserId))
        : null;
    final profileFallback = profileAsync?.whenOrNull(data: (v) => v);
    final vipLevelId = _getVipLevelId(
      participant,
      profileFallback: profileFallback,
    );
    final isSpeaking =
        participant.isSpeaking &&
        !participant.isMuted &&
        !participant.isPlaceholder;
    final avatarUrl = participant.avatarUrl;
    final hasVip = vipLevelId > 0;

    // Keep animation running continuously for smoother transitions
    if (!_controller.isAnimating) {
      _controller.repeat();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : ScreenSize.width / 7.5;
        final maxH = constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : 72.0;
        final profileSize = widget.compact
            ? math.min(maxW * 0.56, maxH - 2)
            : math.min(ScreenSize.width / 7.5, maxW * 0.92);

        if (widget.compact) {
          final compactBody = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: SizedBox(
              width: profileSize,
              height: profileSize,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                children: [
                  _buildAvatarContent(participant, profileSize),
                  if (avatarUrl != null && avatarUrl.isNotEmpty)
                    Center(
                      child: ClipOval(
                        child: SizedBox(
                          width: profileSize,
                          height: profileSize,
                          child: CachedImage(
                            imageUrl: avatarUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  if (avatarUrl != null && avatarUrl.isNotEmpty)
                    Positioned.fill(
                      child: _buildAvatarFrame(
                        participant,
                        profileFallback: profileFallback,
                      ),
                    ),
                  if (!participant.isPlaceholder && participant.isMuted)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Image(
                          image: AssetImage(
                            Assets.assets.images.room.goldMic.path,
                          ),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  Positioned(
                    left: 2,
                    right: 2,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: participant.isPlaceholder
                          ? AppText(
                              _emptySeatLabel(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyles.caption2(context).copyWith(
                                color: AppColor.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : _buildNameWithRoleBadge(context, roomSocketState),
                    ),
                  ),
                ],
              ),
            ),
          );

          if (!participant.isPlaceholder && widget.onTap != null) {
            return GestureDetector(onTap: widget.onTap, child: compactBody);
          }
          return compactBody;
        }

        Widget content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                AnimatedOpacity(
                  opacity: isSpeaking ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.hardEdge,
                        children: List.generate(4, (i) {
                          // Better spacing between waves
                          final waveOffset = i * 0.25;
                          final progress =
                              (_controller.value + waveOffset) % 1.0;

                          // Smoother easing curve for scale
                          final easedProgress = Curves.easeOut.transform(
                            progress,
                          );
                          // Scale from 1.0 to 2.0x (constrained to prevent overflow)
                          final scale = 1.0 + (easedProgress * 1.0);

                          // Smoother opacity fade - starts visible, fades out gradually
                          final opacity = (1.0 - progress).clamp(0.0, 1.0);
                          // Apply additional fade for smoother transition
                          final finalOpacity =
                              opacity * (1.0 - (progress * 0.3));

                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: profileSize,
                              height: profileSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColor.primary.withValues(
                                    alpha: 0.5 * finalOpacity,
                                  ),
                                  width: 1.5, // Thinner border
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColor.primary.withValues(
                                      alpha: 0.3 * finalOpacity,
                                    ),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
                
                SizedBox(
                  width: profileSize,
                  height: profileSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildAvatarContent(participant, profileSize),
                      if (avatarUrl != null && avatarUrl.isNotEmpty)
                        Center(
                          child: Transform.scale(
                            scale: hasVip ? 0.88 : 1.0,
                            child: ClipOval(
                              child: SizedBox(
                                width: profileSize,
                                height: profileSize,
                                child: participant.isLocked
                                    ? ColorFiltered(
                                        colorFilter: ColorFilter.mode(
                                          Colors.red.withValues(alpha: 0.5),
                                          BlendMode.darken,
                                        ),
                                        child: CachedImage(
                                          imageUrl: avatarUrl,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : CachedImage(
                                        imageUrl: avatarUrl,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      
                      // Frame: VIP frame for current user with VIP, default circle for everyone else
                      if (avatarUrl != null && avatarUrl.isNotEmpty)
                        Positioned.fill(
                          child: _buildAvatarFrame(
                            participant,
                            profileFallback: profileFallback,
                          ),
                        ),
                    ],
                  ),
                ),
                
                if (!participant.isPlaceholder && participant.isMuted)
                  Positioned(
                    right: -7,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Container(
                        width: profileSize / 2.5,
                        height: profileSize / 2.5,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 255, 255, 255),
                          shape: BoxShape.circle,
                        ),

                        // margin: EdgeInsets.all(8),
                        // padding: const EdgeInsets.all(6),
                        // decoration: BoxDecoration(
                        //   color: Colors.white.withValues(alpha: 0.6),
                        //   shape: BoxShape.circle,
                        // ),
                        child:Icon(Icons.mic_off, color: Colors.red, size: 15,),
                        //  Image(
                        //   color: Colors.red,
                        //   image: AssetImage(
                        //     Assets.assets.images.room.goldMic.path,
                        //   ),
                        //   fit: BoxFit.contain,
                        // ),
                      ),
                    ),
                  ),
                if (participant.isLocked)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        margin: EdgeInsets.all(8),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        // child: Image(
                        //   image: AssetImage(
                        //     Assets.assets.images.room.lock.path,
                        //   ),
                        //   fit: BoxFit.contain,
                        // ),
                      ),
                    ),
                  ),
                if (widget.emojiReaction != null && !participant.isPlaceholder)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment.center,
                        child: _buildEmojiReaction(widget.emojiReaction!.emoji),
                      ),
                    ),
                  ),
              ],
            ),

            if (!widget.compact) ...[
              SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: profileSize,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildNameWithRoleBadge(context, roomSocketState),
                    if (participant.giftValue != null &&
                        !participant.isPlaceholder) ...[
                      _buildCharismaBadge(
                        context,
                        maxW: maxW,
                        participant: participant,
                        isHighestCharisma: _hasHighestCharisma(
                          roomSocketState,
                          participant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );

        // Wrap with GestureDetector if not placeholder and onTap is provided
        if (!participant.isPlaceholder && widget.onTap != null) {
          return GestureDetector(onTap: widget.onTap, child: content);
        }

        return content;
      },
    );
  }

  Widget _buildCharismaBadge(
    BuildContext context, {
    required double maxW,
    required VoicePartyParticipant participant,
    required bool isHighestCharisma,
  }) {
    final highestCharismaBadge = Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -20,
          child: Image.asset(
            width: 22,
            height: 18,
            'assets/icons/left_wing.png',
            fit: BoxFit.fill,
          ),
        ),
        Positioned(
          right: -20,
          child: Image.asset(
            width: 22,
            height: 18,
            'assets/icons/right_wing.png',
            fit: BoxFit.fill,
          ),
        ),
        Container(
          width: maxW,
          height: 20,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          // color: Colors.red,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                // Color.fromARGB(255, 0, 145, 255),
                // Color(0xFFDDF6FF),
                Color(0xFF9DDFFF),
                Color.fromARGB(255, 0, 145, 255),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x332196F3),
                blurRadius: 25,
                spreadRadius: 2,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: AppText(
            "❤️ ${formatNumber(double.parse(participant.giftValue.toString()))}",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyles.caption2(context).copyWith(
              color: AppColor.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    final badge = Container(
      width: maxW,
      height: 20,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      // color: Colors.red,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromARGB(144, 251, 222, 118),
            Color.fromARGB(147, 249, 255, 222),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Color(0x332196F3),
            blurRadius: 25,
            spreadRadius: 2,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: AppText(
        "❤️ ${formatNumber(double.parse(participant.giftValue.toString()))}",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyles.caption2(context).copyWith(
          color: AppColor.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return isHighestCharisma ? highestCharismaBadge : badge;
  }

  double _parseGiftValue(String? value) {
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  bool _hasHighestCharisma(
    RoomSocketState roomSocketState,
    VoicePartyParticipant participant,
  ) {
    final currentValue = _parseGiftValue(participant.giftValue);
    if (currentValue <= 0) return false;

    final leadUserId = roomSocketState.chrishmaLeadUserId;
    if (leadUserId == null) return false;

    final participantUserId = _parseParticipantUserId(participant.id);
    return participantUserId != null && participantUserId == leadUserId;
  }

  String formatNumber(num value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(value % 1000000000 == 0 ? 0 : 1)}B';
    } else if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(value % 1000000 == 0 ? 0 : 1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}K';
    } else {
      return value.toString();
    }
  }

  /// Build name with role badge: blue person icon for host, pink house icon for admin.
  Widget _buildNameWithRoleBadge(
    BuildContext context,
    RoomSocketState roomSocketState,
  ) {
    final p = widget.participant;
    final displayName = p.isPlaceholder && widget.isHostSeat
        ? 'Host'
        : p.displayName;
    final textStyle = TextStyles.caption2(context).copyWith(
      color: p.isPlaceholder
          ? AppColor.white.withValues(alpha: .5)
          : AppColor.white,
      fontWeight: FontWeight.bold,
      fontSize: widget.compact ? 8 : null,
    );

    if (p.isPlaceholder) {
      return AppText(
        _emptySeatLabel(hostFallback: displayName),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: textStyle,
      );
    }

    final participantUserId = _parseParticipantUserId(p.id);
    RoomMember? member;
    if (participantUserId != null) {
      try {
        member = roomSocketState.roomState.members.firstWhere(
          (m) => m.userId == participantUserId && m.leftAt == null,
        );
      } catch (_) {}
    }

    final isHost =
        member != null && roomSocketState.roomState.isMemberHost(member);
    final isAdmin =
        member != null && roomSocketState.roomState.isMemberAdmin(member);

    Widget? roleIcon;
    if (isHost) {
      roleIcon = Container(
        width: widget.compact ? 10 : 14,
        height: widget.compact ? 10 : 14,
        decoration: const BoxDecoration(
          color: Color(0xFF4A90E2),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.person,
          size: widget.compact ? 7 : 10,
          color: Colors.white,
        ),
      );
    } else if (isAdmin) {
      roleIcon = Container(
        width: widget.compact ? 10 : 14,
        height: widget.compact ? 10 : 14,
        decoration: const BoxDecoration(
          color: Color(0xFFE91E8C),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.home,
          size: widget.compact ? 7 : 10,
          color: Colors.white,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.seatNumber != null) ...[
          _seatNumberBadge(widget.seatNumber!),
          SizedBox(width: widget.compact ? 2 : 3),
        ],
        if (roleIcon != null) ...[
          roleIcon,
          SizedBox(width: widget.compact ? 2 : 4),
        ],
        Flexible(
          child: AppText(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textStyle,
          ),
        ),
      ],
    );
  }

  String _emptySeatLabel({String? hostFallback}) {
    final p = widget.participant;
    if (p.isLocked) return 'Locked';
    if (widget.seatNumber != null) return 'No. ${widget.seatNumber}';
    if (widget.isHostSeat) return hostFallback ?? 'Host';
    return p.displayName.isNotEmpty ? p.displayName : 'Empty Seat';
  }

  Widget _seatNumberBadge(int seatNumber) {
    final size = widget.compact ? 12.0 : 16.0;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: AppText(
        '$seatNumber',
        maxLines: 1,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF1D001C),
          fontSize: seatNumber > 9
              ? (widget.compact ? 6 : 8)
              : (widget.compact ? 7 : 9),
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }

  int? _parseParticipantUserId(String id) {
    var userId = int.tryParse(id);
    if (userId == null && id.contains('_')) {
      final parts = id.split('_');
      if (parts.length > 1) userId = int.tryParse(parts.last);
    }
    return userId;
  }

  int _getVipLevelId(
    VoicePartyParticipant participant, {
    UserData? profileFallback,
  }) {
    final roomSocketState = ref.read(roomSocketProvider);
    final participantUserId = _parseParticipantUserId(participant.id);
    if (participantUserId == null) return 0;
    return roomSocketState.memberVipLevels[participantUserId] ??
        (participantUserId == roomSocketState.currentUserId
            ? (ref.read(localUserProvider).value?.vipLevelId ?? 0)
            : (profileFallback?.vipLevelId ?? 0));
  }

  /// Frame: real-time memberAllAppliedEffects first, else profile, then VIP.
  /// Purchased frame (wear) has priority over VIP - never show VIP if user has purchased frame.
  Widget _buildAvatarFrame(
    VoicePartyParticipant participant, {
    UserData? profileFallback,
  }) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final participantUserId = _parseParticipantUserId(participant.id);

    // 1. Real-time: socket se memberAllAppliedEffects - sirf effect_type "frame" use karo
    final socketEffects = participantUserId != null
        ? roomSocketState.memberAllAppliedEffects[participantUserId]
        : null;
    final socketFrameEffects = socketEffects != null
        ? AppliedEffectHelper.filterFrameEffects(socketEffects)
        : <AppliedEffect>[];
    final hasSocketFrame = socketFrameEffects.isNotEmpty;
    final appliedFrameFromSocketAsync = socketFrameEffects.isNotEmpty
        ? ref.watch(appliedFrameFromEffectsProvider(socketFrameEffects))
        : const AsyncValue<String?>.data(null);

    String? frameUrl;
    if (appliedFrameFromSocketAsync.hasValue &&
        appliedFrameFromSocketAsync.value != null &&
        appliedFrameFromSocketAsync.value!.trim().isNotEmpty) {
      frameUrl = appliedFrameFromSocketAsync.value;
    } else if (!hasSocketFrame) {
      // 2. Profile fallback only when socket has no frame (localUser / visitedUserProfile)
      final userDataForFrame =
          (participantUserId != null &&
              participantUserId == roomSocketState.currentUserId)
          ? ref.watch(localUserProvider).whenOrNull(data: (v) => v)
          : profileFallback;

      final appliedFrameAsync = ref.watch(
        appliedFrameForUserProvider(userDataForFrame),
      );
      if (appliedFrameAsync.hasValue &&
          appliedFrameAsync.value != null &&
          appliedFrameAsync.value!.trim().isNotEmpty) {
        frameUrl = appliedFrameAsync.value;
      }
    }
    // If hasSocketFrame but URL failed: don't fall to VIP - show default circle below

    if (frameUrl == null || frameUrl.trim().isEmpty) {
      // 3. VIP frame fallback - ONLY when no purchased frame (socket or profile)
      if (!hasSocketFrame) {
        final userDataForFrame =
            (participantUserId != null &&
                participantUserId == roomSocketState.currentUserId)
            ? ref.watch(localUserProvider).whenOrNull(data: (v) => v)
            : profileFallback;
        final hasProfileFrame =
            userDataForFrame?.allAppliedEffect != null &&
            userDataForFrame!.allAppliedEffect!.isNotEmpty &&
            AppliedEffectHelper.hasFrameEffect(
              userDataForFrame.allAppliedEffect!,
            );
        if (!hasProfileFrame) {
          final vipLevelId = _getVipLevelId(
            participant,
            profileFallback: profileFallback,
          );
          if (vipLevelId > 0) {
            frameUrl = ref.read(vipProvider).getVIPFrameImage(vipLevelId);
          }
        }
      }
    }

    if (frameUrl != null && frameUrl.trim().isNotEmpty) {
      return Transform.scale(
        // scale: 1.46,
        scale: 1.85,
        child: CachedImage(imageUrl: frameUrl, fit: BoxFit.contain),
      );
    }
    return Transform.scale(
      scale: 1.46,
      child: Image.asset(
        Assets.assets.icons.myProfile.profileCircle.path,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildAvatarContent(
    VoicePartyParticipant participant,
    double profileSize,
  ) {
    /// ✅ 👉 FIRST PRIORITY: LOCK
    if (participant.isLocked) {
      return Transform.scale(
        scale: 1.4,
        child: Image.asset(
          Assets.assets.images.room.lock.path,
          fit: BoxFit.contain,
        ),
      );
    }

    /// Avatar present → nothing (handled above)
    if (participant.avatarUrl != null && participant.avatarUrl!.isNotEmpty) {
      return const SizedBox.shrink();
    }

    /// Placeholder seat
    if (participant.isPlaceholder) {
      if (widget.isHostSeat) {
        return Transform.scale(
          scale: 1.4,
          child: Image.asset(
            Assets.assets.images.room.redSofha.path,
            scale: 4,
            fit: BoxFit.contain,
          ),
        );
      }

      return Transform.scale(
        scale: 1.4,
        child: Image.asset(
          Assets.assets.images.room.userShaet.path,
          scale: 6,
          fit: BoxFit.contain,
        ),
      );
    }

    /// Default mic icon
    return Transform.scale(
      scale: 1.4,
      child: Image.asset(
        Assets.assets.images.room.goldMic.path,
        scale: 6,
        fit: BoxFit.cover,
      ),
    );
  }

  //
  // Widget _buildAvatarContent(
  //   VoicePartyParticipant participant,
  //   double profileSize,
  // ) {
  //   if (participant.avatarUrl != null && participant.avatarUrl!.isNotEmpty) {
  //     return const SizedBox.shrink();
  //   }
  //
  //   if (participant.isPlaceholder) {
  //     // Special case for host seat - always show red sofa
  //     if (widget.isHostSeat) {
  //       return Transform.scale(
  //         scale: 1.4,
  //         child: Image.asset(
  //           Assets.roomRedSofha,
  //           scale: 4,
  //           fit: BoxFit.contain,
  //         ),
  //       );
  //     }
  //     return Transform.scale(
  //       scale: 1.4,
  //       child: Image.asset(Assets.roomUserShaet, scale: 6, fit: BoxFit.contain),
  //     );
  //   }
  //
  //   return Transform.scale(
  //     scale: 1.4,
  //     child: Image.asset(
  //       participant.isMuted ? Assets.roomGoldMic : Assets.roomGoldMic,
  //       scale: 6,
  //       fit: BoxFit.cover,
  //     ),
  //   );
  // }
}

// import 'package:grandMastii/core/utils/app_sizing.dart';
// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/features/applied_effect/providers/applied_effect_provider.dart';
// import 'package:grandMastii/features/auth/models/applied_effect.dart';
// import 'package:grandMastii/features/voice_party/models/emoji_reaction.dart';
// import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
// import 'package:grandMastii/features/voice_party/models/room_member.dart';
// import 'package:grandMastii/features/voice_party/models/voice_party_participant.dart';
// import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
// import 'package:grandMastii/features/vip/providers/vip_provider.dart';
// import 'package:grandMastii/features/auth/models/user_data.dart';
// import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
// import 'package:grandMastii/generated/assets.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:grandMastii/shared/widgets/cached_image.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:lottie/lottie.dart';
//
// class UserProfile extends ConsumerStatefulWidget {
//   final VoicePartyParticipant participant;
//   final VoidCallback? onTap;
//   final EmojiReaction? emojiReaction;
//   final bool isHostSeat;
//
//   const UserProfile({
//     super.key,
//     required this.participant,
//     this.onTap,
//     this.emojiReaction,
//     this.isHostSeat = false,
//   });
//
//   @override
//   ConsumerState<UserProfile> createState() => _UserProfileState();
// }
//
// class _UserProfileState extends ConsumerState<UserProfile>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     );
//     _controller.repeat();
//     // When seat mounts, refresh to show worn frame (own + others)
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       final participantUserId = _parseParticipantUserId(widget.participant.id);
//       final currentUserId = ref.read(roomSocketProvider).currentUserId;
//       if (participantUserId != null) {
//         if (participantUserId == currentUserId) {
//           ref.invalidate(localUserProvider);
//           ref.invalidate(appliedFrameForUserProvider);
//         } else {
//           ref.invalidate(visitedUserProfileProvider(participantUserId));
//         }
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   void didUpdateWidget(UserProfile oldWidget) {
//     super.didUpdateWidget(oldWidget);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final profileSize = ScreenSize.width / 7.5;
//     final participant = widget.participant;
//     final roomSocketState = ref.watch(roomSocketProvider);
//     final participantUserId = _parseParticipantUserId(participant.id);
//
//     // // 🔥 PROPER DEBUG LOGS
//     // debugPrint("===== USER PROFILE DEBUG =====");
//     // debugPrint("Participant ID: ${participant.id}");
//     // debugPrint("Parsed User ID: $participantUserId");
//     // debugPrint("Name: ${participant.displayName}");
//     // debugPrint("Gift Value: ${participant.giftValue}");
//     // debugPrint("Is Speaking: ${participant.isSpeaking}");
//     // debugPrint("Is Muted: ${participant.isMuted}");
//     // debugPrint("Avatar: ${participant.avatarUrl}");
//     // debugPrint("Is Placeholder: ${participant.isPlaceholder}");
//
//     if (participantUserId != null) {
//       debugPrint(
//         "Socket Effects: ${roomSocketState.memberAllAppliedEffects[participantUserId]}",
//       );
//       debugPrint(
//         "VIP Level: ${roomSocketState.memberVipLevels[participantUserId]}",
//       );
//     }
//
//     debugPrint("================================");
//
//     // Always fetch profile for other users: VIP fallback + applied frame (purchased/worn)
//     final isOtherUser =
//         participantUserId != null &&
//         participantUserId != roomSocketState.currentUserId;
//     final profileAsync = isOtherUser
//         ? ref.watch(visitedUserProfileProvider(participantUserId))
//         : null;
//     final profileFallback = profileAsync?.whenOrNull(data: (v) => v);
//     final vipLevelId = _getVipLevelId(
//       participant,
//       profileFallback: profileFallback,
//     );
//     final isSpeaking =
//         participant.isSpeaking &&
//         !participant.isMuted &&
//         !participant.isPlaceholder;
//     final avatarUrl = participant.avatarUrl;
//     final hasVip = vipLevelId > 0;
//
//     // Keep animation running continuously for smoother transitions
//     if (!_controller.isAnimating) {
//       _controller.repeat();
//     }
//     if (participant.giftValue != null) {
//       debugPrint("❤️ Gift Value Found: ${participant.giftValue}");
//     } else {
//       debugPrint("❌ Gift Value NULL");
//     }
//     Widget content = Column(
//       children: [
//         Stack(
//           alignment: Alignment.center,
//           clipBehavior: Clip.hardEdge,
//           children: [
//             AnimatedOpacity(
//               opacity: isSpeaking ? 1.0 : 0.0,
//               duration: const Duration(milliseconds: 300),
//               child: AnimatedBuilder(
//                 animation: _controller,
//                 builder: (context, child) {
//                   return Stack(
//                     alignment: Alignment.center,
//                     clipBehavior: Clip.hardEdge,
//                     children: List.generate(4, (i) {
//                       // Better spacing between waves
//                       final waveOffset = i * 0.25;
//                       final progress = (_controller.value + waveOffset) % 1.0;
//
//                       // Smoother easing curve for scale
//                       final easedProgress = Curves.easeOut.transform(progress);
//                       // Scale from 1.0 to 2.0x (constrained to prevent overflow)
//                       final scale = 1.0 + (easedProgress * 1.0);
//
//                       // Smoother opacity fade - starts visible, fades out gradually
//                       final opacity = (1.0 - progress).clamp(0.0, 1.0);
//                       // Apply additional fade for smoother transition
//                       final finalOpacity = opacity * (1.0 - (progress * 0.3));
//
//                       return Transform.scale(
//                         scale: scale,
//                         child: Container(
//                           width: profileSize,
//                           height: profileSize,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: AppColor.primary.withValues(
//                                 alpha: 0.5 * finalOpacity,
//                               ),
//                               width: 1.5, // Thinner border
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: AppColor.primary.withValues(
//                                   alpha: 0.3 * finalOpacity,
//                                 ),
//                                 blurRadius: 8,
//                                 spreadRadius: 2,
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }),
//                   );
//                 },
//               ),
//             ),
//             Container(
//               width: profileSize,
//               height: profileSize,
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   _buildAvatarContent(participant, profileSize),
//                   if (avatarUrl != null && avatarUrl.isNotEmpty)
//                     Center(
//                       child: Transform.scale(
//                         scale: hasVip ? 0.88 : 1.0,
//                         child: ClipOval(
//                           child: SizedBox(
//                             width: profileSize,
//                             height: profileSize,
//                             child: participant.isLocked
//                                 ? ColorFiltered(
//                                     colorFilter: ColorFilter.mode(
//                                       Colors.red.withValues(alpha: 0.5),
//                                       BlendMode.darken,
//                                     ),
//                                     child: CachedImage(
//                                       imageUrl: avatarUrl,
//                                       fit: BoxFit.cover,
//                                     ),
//                                   )
//                                 : CachedImage(
//                                     imageUrl: avatarUrl,
//                                     fit: BoxFit.cover,
//                                   ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   // Frame: VIP frame for current user with VIP, default circle for everyone else
//                   if (avatarUrl != null && avatarUrl.isNotEmpty)
//                     Positioned.fill(
//                       child: _buildAvatarFrame(
//                         participant,
//                         profileFallback: profileFallback,
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//
//             if (!participant.isPlaceholder && participant.isMuted)
//               Positioned.fill(
//                 child: IgnorePointer(
//                   child: Container(
//                     margin: EdgeInsets.all(8),
//                     padding: const EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withValues(alpha: 0.6),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Image(
//                       image: AssetImage(Assets.assets.images.room.goldMic.path),
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ),
//               ),
//             if (participant.isLocked)
//               Positioned.fill(
//                 child: IgnorePointer(
//                   child: Container(
//                     margin: EdgeInsets.all(8),
//                     padding: const EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withValues(alpha: 0.6),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Image(
//                       image: AssetImage(Assets.assets.images.room.lock.path),
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ),
//               ),
//             if (widget.emojiReaction != null && !participant.isPlaceholder)
//               Positioned.fill(
//                 child: IgnorePointer(
//                   child: Align(
//                     alignment: Alignment.center,
//                     child: Lottie.network(widget.emojiReaction!.emoji),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//
//         AppSpacing.sizedBoxSm,
//
//         SizedBox(
//           width: profileSize,
//           child: Column(
//             children: [
//               _buildNameWithRoleBadge(context, roomSocketState),
//               if (participant.giftValue != null &&
//                   !participant.isPlaceholder) ...[
//                 // AppSpacing.sizedBoxXs,
//                 AppText(
//                   "❤️ ${participant.giftValue!}",
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   textAlign: TextAlign.center,
//                   style: TextStyles.caption2(context).copyWith(
//                     color: AppColor.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ],
//     );
//
//     // Wrap with GestureDetector if not placeholder and onTap is provided
//     if (!participant.isPlaceholder && widget.onTap != null) {
//       return GestureDetector(onTap: widget.onTap, child: content);
//     }
//
//     return content;
//   }
//
//   /// Build name with role badge: blue person icon for host, pink house icon for admin.
//   Widget _buildNameWithRoleBadge(
//     BuildContext context,
//     RoomSocketState roomSocketState,
//   ) {
//     final p = widget.participant;
//     final displayName = p.isPlaceholder && widget.isHostSeat
//         ? 'Host'
//         : p.displayName;
//     final textStyle = TextStyles.caption2(context).copyWith(
//       color: p.isPlaceholder
//           ? AppColor.white.withValues(alpha: .5)
//           : AppColor.white,
//       fontWeight: FontWeight.bold,
//     );
//
//     if (p.isPlaceholder) {
//       return AppText(
//         displayName,
//         maxLines: 1,
//         overflow: TextOverflow.ellipsis,
//         textAlign: TextAlign.center,
//         style: textStyle,
//       );
//     }
//
//     final participantUserId = _parseParticipantUserId(p.id);
//     RoomMember? member;
//     if (participantUserId != null) {
//       try {
//         member = roomSocketState.roomState.members.firstWhere(
//           (m) => m.userId == participantUserId && m.leftAt == null,
//         );
//       } catch (_) {}
//     }
//
//     final isHost =
//         member != null && roomSocketState.roomState.isMemberHost(member);
//     final isAdmin =
//         member != null && roomSocketState.roomState.isMemberAdmin(member);
//
//     Widget? roleIcon;
//     if (isHost) {
//       roleIcon = Container(
//         width: 14,
//         height: 14,
//         decoration: const BoxDecoration(
//           color: Color(0xFF4A90E2),
//           shape: BoxShape.circle,
//         ),
//         child: const Icon(Icons.person, size: 10, color: Colors.white),
//       );
//     } else if (isAdmin) {
//       roleIcon = Container(
//         width: 14,
//         height: 14,
//         decoration: const BoxDecoration(
//           color: Color(0xFFE91E8C),
//           shape: BoxShape.circle,
//         ),
//         child: const Icon(Icons.home, size: 10, color: Colors.white),
//       );
//     }
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (roleIcon != null) ...[roleIcon, const SizedBox(width: 4)],
//         Flexible(
//           child: AppText(
//             displayName,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             textAlign: TextAlign.center,
//             style: textStyle,
//           ),
//         ),
//       ],
//     );
//   }
//
//   int? _parseParticipantUserId(String id) {
//     var userId = int.tryParse(id);
//     if (userId == null && id.contains('_')) {
//       final parts = id.split('_');
//       if (parts.length > 1) userId = int.tryParse(parts.last);
//     }
//     return userId;
//   }
//
//   int _getVipLevelId(
//     VoicePartyParticipant participant, {
//     UserData? profileFallback,
//   }) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final participantUserId = _parseParticipantUserId(participant.id);
//     if (participantUserId == null) return 0;
//     return roomSocketState.memberVipLevels[participantUserId] ??
//         (participantUserId == roomSocketState.currentUserId
//             ? (ref.read(localUserProvider).value?.vipLevelId ?? 0)
//             : (profileFallback?.vipLevelId ?? 0));
//   }
//
//   /// Frame: real-time memberAllAppliedEffects first, else profile, then VIP.
//   /// Purchased frame (wear) has priority over VIP - never show VIP if user has purchased frame.
//   Widget _buildAvatarFrame(
//     VoicePartyParticipant participant, {
//     UserData? profileFallback,
//   }) {
//     final roomSocketState = ref.watch(roomSocketProvider);
//     final participantUserId = _parseParticipantUserId(participant.id);
//
//     // 1. Real-time: socket se memberAllAppliedEffects - sirf effect_type "frame" use karo
//     final socketEffects = participantUserId != null
//         ? roomSocketState.memberAllAppliedEffects[participantUserId]
//         : null;
//     final socketFrameEffects = socketEffects != null
//         ? AppliedEffectHelper.filterFrameEffects(socketEffects)
//         : <AppliedEffect>[];
//     final hasSocketFrame = socketFrameEffects.isNotEmpty;
//     final appliedFrameFromSocketAsync = socketFrameEffects.isNotEmpty
//         ? ref.watch(appliedFrameFromEffectsProvider(socketFrameEffects))
//         : const AsyncValue<String?>.data(null);
//
//     String? frameUrl;
//     if (appliedFrameFromSocketAsync.hasValue &&
//         appliedFrameFromSocketAsync.value != null &&
//         appliedFrameFromSocketAsync.value!.trim().isNotEmpty) {
//       frameUrl = appliedFrameFromSocketAsync.value;
//     } else if (!hasSocketFrame) {
//       // 2. Profile fallback only when socket has no frame (localUser / visitedUserProfile)
//       final userDataForFrame =
//           (participantUserId != null &&
//               participantUserId == roomSocketState.currentUserId)
//           ? ref.watch(localUserProvider).whenOrNull(data: (v) => v)
//           : profileFallback;
//
//       final appliedFrameAsync = ref.watch(
//         appliedFrameForUserProvider(userDataForFrame),
//       );
//       if (appliedFrameAsync.hasValue &&
//           appliedFrameAsync.value != null &&
//           appliedFrameAsync.value!.trim().isNotEmpty) {
//         frameUrl = appliedFrameAsync.value;
//       }
//     }
//     // If hasSocketFrame but URL failed: don't fall to VIP - show default circle below
//
//     if (frameUrl == null || frameUrl.trim().isEmpty) {
//       // 3. VIP frame fallback - ONLY when no purchased frame (socket or profile)
//       if (!hasSocketFrame) {
//         final userDataForFrame =
//             (participantUserId != null &&
//                 participantUserId == roomSocketState.currentUserId)
//             ? ref.watch(localUserProvider).whenOrNull(data: (v) => v)
//             : profileFallback;
//         final hasProfileFrame =
//             userDataForFrame?.allAppliedEffect != null &&
//             userDataForFrame!.allAppliedEffect!.isNotEmpty &&
//             AppliedEffectHelper.hasFrameEffect(
//               userDataForFrame.allAppliedEffect!,
//             );
//         if (!hasProfileFrame) {
//           final vipLevelId = _getVipLevelId(
//             participant,
//             profileFallback: profileFallback,
//           );
//           if (vipLevelId > 0) {
//             frameUrl = ref.read(vipProvider).getVIPFrameImage(vipLevelId);
//           }
//         }
//       }
//     }
//
//     if (frameUrl != null && frameUrl.trim().isNotEmpty) {
//       return Transform.scale(
//         scale: 1.79,
//         child: CachedImage(imageUrl: frameUrl, fit: BoxFit.contain),
//       );
//     }
//     return Transform.scale(
//       scale: 1.46,
//       child: Image.asset(
//         Assets.assets.icons.myProfile.profileCircle.path,
//         fit: BoxFit.cover,
//       ),
//     );
//   }
//
//   Widget _buildAvatarContent(
//     VoicePartyParticipant participant,
//     double profileSize,
//   ) {
//     if (participant.avatarUrl != null && participant.avatarUrl!.isNotEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     if (participant.isPlaceholder) {
//       // Special case for host seat - always show red sofa
//       if (widget.isHostSeat) {
//         return Transform.scale(
//           scale: 1.4,
//           child: Image.asset(
//             Assets.assets.images.room.redSofha.path,
//             scale: 4,
//             fit: BoxFit.contain,
//           ),
//         );
//       }
//       return Transform.scale(
//         scale: 1.4,
//         child: Image.asset(
//           Assets.assets.images.room.userShaet.path,
//           scale: 6,
//           fit: BoxFit.contain,
//         ),
//       );
//     }
//
//     return Transform.scale(
//       scale: 1.4,
//       child: Image.asset(
//         participant.isMuted
//             ? Assets.assets.images.room.goldMic.path
//             : Assets.assets.images.room.goldMic.path,
//         scale: 6,
//         fit: BoxFit.cover,
//       ),
//     );
//   }
// }
