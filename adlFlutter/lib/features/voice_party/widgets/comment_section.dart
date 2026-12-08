import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/features/vip/providers/vip_provider.dart';
import 'package:grandMastii/features/voice_party/models/gift_received.dart';
import 'package:grandMastii/features/game/helper/chess_voice_room_join_helper.dart';
import 'package:grandMastii/features/game/ludo_game/helper/ludo_voice_room_helper.dart';
import 'package:grandMastii/features/game/ludo_game/helper/ludo_wallet_guard.dart';
import 'package:grandMastii/features/voice_party/models/room_chat_message.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/view/view_room_participants_profile.dart';
import 'package:grandMastii/features/voice_party/widgets/chat_mention_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommentSection extends ConsumerStatefulWidget {
  const CommentSection({super.key});

  @override
  ConsumerState<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends ConsumerState<CommentSection> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;
  int _selectedTab = 2;
  bool _gameInviteJoinBusy = false; // Renamed from _chessInviteJoinBusy

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _openUserProfile(BuildContext context, int userId) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (_) {
        return ViewVisitorProfileAndRespectiveActions(
          userId: userId,
          isFromVoiceParty: true,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final chatMessages = roomSocketState.chatMessages;

    if (chatMessages.length > _lastMessageCount) {
      _lastMessageCount = chatMessages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollToBottom();
        }
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildChatTabs(context),
        AppSpacing.sizedBoxSm,
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.md),
            controller: _scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedTab == 2) ...[
                  userWelcomeMessageWithInfo(context),
                  AppSpacing.sizedBoxMd,
                  if (roomState.room?.roomBio != null &&
                      roomState.room!.roomBio!.trim().isNotEmpty) ...[
                    _buildRoomBioTile(context, roomState.room!.roomBio!),
                    AppSpacing.sizedBoxMd,
                  ],
                ],
                ..._getFilteredMessages(chatMessages, roomState).map((message) {
                  final isCurrentUser =
                      message.userId == roomState.currentUserId;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildChatMessage(
                      context,
                      message: message,
                      isCurrentUser: isCurrentUser,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChatTabs(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          _buildTab(context, 'All', 0),
          AppSpacing.sizedBoxMd,
          _buildTab(context, 'Gifts', 1),
          AppSpacing.sizedBoxMd,
          _buildTab(context, 'Chat', 2),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, String label, int index) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        color: Colors.transparent,
        child: AppText(
          label,
          style: TextStyles.viewAllBtn(context).copyWith(
            color: isSelected
                ? AppColor.white
                : AppColor.white.withValues(alpha: 0.7),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
          ),
        ),
      ),
    );
  }

  List<RoomChatMessage> _getFilteredMessages(
    List<RoomChatMessage> messages,
    dynamic roomState,
  ) {
    switch (_selectedTab) {
      case 0:
        return messages;
      case 1:
        return messages.where((msg) {
          final lowerMessage = msg.message.toLowerCase();
          return lowerMessage.contains('sent') ||
              lowerMessage.contains('lucky') ||
              lowerMessage.contains('coins') ||
              lowerMessage.contains('gift') ||
              lowerMessage.contains('congratulations');
        }).toList();
      case 2:
        return messages.where((msg) {
          final lowerMessage = msg.message.toLowerCase();
          return !lowerMessage.contains('sent') &&
              !lowerMessage.contains('lucky') &&
              !lowerMessage.contains('coins') &&
              !lowerMessage.contains('congratulations');
        }).toList();
      default:
        return messages;
    }
  }

  Widget _buildChatMessage(
    BuildContext context, {
    required RoomChatMessage message,
    required bool isCurrentUser,
    String roomName = '',
  }) {
    final userName =
        message.userDetails?.name ??
        _getMemberName(message.userId) ??
        'Unknown User';

    final avatarUrl =
        message.userDetails?.avatarUrl ?? _getMemberAvatar(message.userId);

    final roomSocketState = ref.watch(roomSocketProvider);
    final effectiveVipLevelId = _getVipLevelIdForChat(
      message.userId,
      isCurrentUser,
      roomSocketState,
    );

    final isHost = _isUserHost(message.userId);
    final currentUserId = ref.read(roomSocketProvider).roomState.currentUserId;
    final roomSocketController = ref.read(roomSocketProvider.notifier);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              context: context,
              builder: (_) {
                return ViewVisitorProfileAndRespectiveActions(
                  userId: message.userId,
                  isFromVoiceParty: true,
                );
              },
            );
          },
          child: CachedCircleAvatar(
            imageUrl: avatarUrl ?? kPresetAvatars[0],
            radius: AspectSize.scale(context, 15),
          ),
        ),
        AppSpacing.sizedBoxMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    context: context,
                    builder: (_) {
                      return ViewVisitorProfileAndRespectiveActions(
                        userId: message.userId,
                        isFromVoiceParty: true,
                      );
                    },
                  );
                },
                child: Row(
                  children: [
                    AppText(
                      userName,
                      style: TextStyles.caption(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isHost) ...[
                      AppSpacing.sizedBoxXs,
                      Icon(
                        Icons.shield_moon,
                        size: AspectSize.scale(context, 12),
                        color: AppColor.white,
                      ),
                    ],
                    if (message.isMentioningUser(currentUserId) &&
                        message.userId != currentUserId) ...[
                      AppSpacing.sizedBoxXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.gold.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColor.gold.withValues(alpha: 0.5),
                          ),
                        ),
                        child: AppText(
                          'mentioned you',
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.sizedBoxXs,
              if ((message.message == Label.userRoomJoinMessage &&
                  message.userId != currentUserId))
                Container(
                  constraints: BoxConstraints(maxWidth: ScreenSize.width / 2.3),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      AppText(message.message, color: AppColor.bottomNavDarkBg),
                      if (message.message == Label.userRoomJoinMessage &&
                          message.userId != currentUserId)
                        GestureDetector(
                          onTap: () {
                            final greetMessage = Label.userWelcomeGreet
                                .replaceFirst('{}', userName)
                                .replaceFirst('{i}', roomName);
                            roomSocketController.sendChatMessage(greetMessage);
                          },
                          child: AppText('  👋'),
                        ),
                    ],
                  ),
                )
              else if (message.isGiftMessage && message.customMessage != null)
                _buildGiftMessageWidget(context, message)
              // MODIFIED: Ab ye Chess aur Ludo dono invites handle karega
              else if (_isChessVoiceRoomInvite(message) ||
                  _isLudoVoiceRoomInvite(message))
                _buildGameInviteBubble(context, message)
              else
                _buildMessageBubble(
                  context,
                  message: message,
                  vipLevelId: effectiveVipLevelId,
                  currentUserId: currentUserId,
                ),
            ],
          ),
        ),
      ],
    );
  }

  // --- NEW LUDO HELPERS ---
  bool _isLudoVoiceRoomInvite(RoomChatMessage m) {
    if (m.customMessage != null && m.customMessage!.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(m.customMessage!);
        if (decoded is Map && decoded['ludo_room_id'] != null) return true;
      } catch (_) {}
    }
    return m.message.toLowerCase().contains('ludo room code');
  }

  String? _ludoRoomCodeFromMessage(RoomChatMessage m) {
    if (m.customMessage != null && m.customMessage!.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(m.customMessage!);
        if (decoded is Map && decoded['ludo_room_id'] != null) {
          return decoded['ludo_room_id'].toString().trim();
        }
      } catch (_) {}
    }
    final match = RegExp(
      r'Ludo room code:\s*(\S+)',
      caseSensitive: false,
    ).firstMatch(m.message);
    return match?.group(1);
  }

  int _ludoBetAmountFromMessage(RoomChatMessage m) {
    if (m.customMessage == null || m.customMessage!.trim().isEmpty) {
      return 0;
    }
    try {
      final decoded = jsonDecode(m.customMessage!);
      if (decoded is Map) {
        return LudoWalletGuard.betAmountFromMap(
          Map<String, dynamic>.from(decoded),
        );
      }
    } catch (_) {}
    return 0;
  }

  int? _ludoHostUserIdFromMessage(RoomChatMessage m) {
    if (m.customMessage == null || m.customMessage!.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(m.customMessage!);
      if (decoded is Map) {
        final h = decoded['host_user_id'] ?? decoded['hostId'];
        if (h != null) return int.tryParse(h.toString());
      }
    } catch (_) {}
    return null;
  }

  Widget _buildGiftMessageWidget(
    BuildContext context,
    RoomChatMessage message,
  ) {
    try {
      if (message.customMessage == null) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: AppText(
            message.message,
            style: TextStyles.caption(context).copyWith(color: AppColor.white),
          ),
        );
      }

      final giftData =
          jsonDecode(message.customMessage!) as Map<String, dynamic>;
      final gift = GiftReceived.fromJson(giftData);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _AnimatedGiftChatCard(gift: gift),
          const SizedBox(height: 2),
        ],
      );
    } catch (e) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: AppText(
          message.message,
          style: TextStyles.caption(context).copyWith(color: AppColor.white),
        ),
      );
    }
  }

  String? _getMemberName(int userId) {
    final roomSocketState = ref.read(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    try {
      final member = roomState.members.firstWhere(
        (m) => m.userId == userId && m.leftAt == null,
      );
      return member.name;
    } catch (e) {
      return null;
    }
  }

  String? _getMemberAvatar(int userId) {
    final roomSocketState = ref.read(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    try {
      final member = roomState.members.firstWhere(
        (m) => m.userId == userId && m.leftAt == null,
      );
      return member.avatarUrl;
    } catch (e) {
      return null;
    }
  }

  bool _isUserHost(int userId) {
    final roomSocketState = ref.read(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    try {
      final member = roomState.members.firstWhere(
        (m) => m.userId == userId && m.leftAt == null,
      );
      return member.role == 'host';
    } catch (e) {
      return false;
    }
  }

  bool _isChessVoiceRoomInvite(RoomChatMessage m) {
    if (m.isChessInviteMessage) return true;
    return RegExp(
      r'Room code:\s*\S+',
      caseSensitive: false,
    ).hasMatch(m.message);
  }

  String? _chessRoomCodeFromMessage(RoomChatMessage m) {
    if (m.customMessage != null && m.customMessage!.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(m.customMessage!);
        if (decoded is Map && decoded['chess_room_id'] != null) {
          final s = decoded['chess_room_id'].toString().trim();
          if (s.isNotEmpty) return s;
        }
      } catch (_) {}
    }
    final match = RegExp(r'Room code:\s*(\S+)').firstMatch(m.message);
    return match?.group(1);
  }

  // MODIFIED: Name changed to handle Ludo/Chess
  Widget _buildGameInviteBubble(BuildContext context, RoomChatMessage message) {
    final isLudo = _isLudoVoiceRoomInvite(message);
    final code = isLudo
        ? (_ludoRoomCodeFromMessage(message) ?? '')
        : (_chessRoomCodeFromMessage(message) ?? '');

    final currentUserId = ref.read(roomSocketProvider).roomState.currentUserId;
    final isSender = message.userId == currentUserId;

    return Container(
      constraints: BoxConstraints(maxWidth: ScreenSize.width / 1.25),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isLudo
                ? Colors.orange.shade800
                : AppColor.primary.withValues(alpha: 0.95),
            isLudo
                ? Colors.red.shade900
                : Colors.deepPurple.shade800.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(isLudo ? '🎲' : '♟️', style: const TextStyle(fontSize: 18)),
              AppSpacing.sizedBoxXs,
              Expanded(
                child: AppText(
                  isLudo ? 'Ludo invite' : 'Chess invite',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxXs,
          AppText(
            message.message,
            style: TextStyles.caption2(context).copyWith(
              color: AppColor.white.withValues(alpha: 0.95),
              height: 1.35,
            ),
          ),
          // if (code.isNotEmpty) ...[
          //   AppSpacing.sizedBoxSm,
          //   Container(
          //     padding: const EdgeInsets.symmetric(
          //       horizontal: AppSpacing.sm,
          //       vertical: AppSpacing.xs,
          //     ),
          //     decoration: BoxDecoration(
          //       color: Colors.black.withValues(alpha: 0.25),
          //       borderRadius: BorderRadius.circular(8),
          //     ),
          //     child: Row(
          //       children: [
          //         Expanded(
          //           child: SelectableText(
          //             code,
          //             style: TextStyles.caption(context).copyWith(
          //               color: AppColor.white,
          //               fontWeight: FontWeight.w700,
          //               letterSpacing: 0.5,
          //             ),
          //           ),
          //         ),
          //         TextButton(
          //           onPressed: () async {
          //             await Clipboard.setData(ClipboardData(text: code));
          //             if (!context.mounted) return;
          //             ScaffoldMessenger.of(context).showSnackBar(
          //               SnackBar(
          //                 content: Text(
          //                   '${isLudo ? 'Ludo' : 'Chess'} room code copied',
          //                 ),
          //                 behavior: SnackBarBehavior.floating,
          //               ),
          //             );
          //           },
          //           child: AppText(
          //             'Copy',
          //             style: TextStyles.caption2(
          //               context,
          //             ).copyWith(color: AppColor.white),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ],
          if (code.isNotEmpty && !isSender) ...[
            AppSpacing.sizedBoxSm,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.white,
                  foregroundColor: AppColor.primary,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _gameInviteJoinBusy
                    ? null
                    : () async {
                        setState(() => _gameInviteJoinBusy = true);

                        if (isLudo) {
                          final localUser = ref
                              .read(localUserProvider)
                              .asData
                              ?.value;
                          final uid = localUser?.id;
                          if (uid == null) {
                            if (mounted) {
                              setState(() => _gameInviteJoinBusy = false);
                            }
                            return;
                          }
                          try {
                            final betAmount = _ludoBetAmountFromMessage(
                              message,
                            );
                            final joinResult = await voicePartyLudoJoinRoomApi(
                              userId: uid,
                              roomCode: code,
                              knownBetAmount: betAmount,
                            );
                            if (!context.mounted) return;
                            if (!joinResult.isSuccess) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    joinResult.errorMessage ??
                                        'Could not join Ludo. Check the room code.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            final resolved = joinResult.roomCode!;
                            final hostUid = _ludoHostUserIdFromMessage(message);
                            final selfId =
                                ref.read(roomSocketProvider).currentUserId ?? 0;
                            final ids = <int>{
                              if (hostUid != null) hostUid,
                              if (selfId > 0) selfId,
                            }.toList();

                            syncVoicePartyLudoGameToRoom(
                              ref: ref,
                              userIds: ids.isEmpty ? [uid] : ids,
                              gameData: {
                                'type': 'ludo',
                                'roomCode': resolved,
                                'ludo_room_id': resolved,
                                if (betAmount > 0) 'bet_amount': betAmount,
                                if (betAmount > 0) 'entryAmount': betAmount,
                                if (hostUid != null)
                                  'hostId': hostUid.toString(),
                              },
                            );
                            await _refreshCurrentUserWallet(uid);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Ludo lobby opened in the room view.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ludoApiErrorMessage(e)),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _gameInviteJoinBusy = false);
                            }
                          }
                        } else {
                          // --- CHESS JOIN ACTION ---
                          await joinVoiceRoomChessWithCode(
                            ref: ref,
                            context: context,
                            roomCode: code,
                            setBusy: (b) {
                              if (mounted) {
                                setState(() => _gameInviteJoinBusy = b);
                              }
                            },
                          );
                        }
                      },
                child: _gameInviteJoinBusy
                    ? SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColor.primary,
                        ),
                      )
                    : AppText(
                        'Join game',
                        style: TextStyles.caption(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColor.primary,
                        ),
                      ),
              ),
            ),
          ],
          // if (isSender && code.isNotEmpty)
          //   Padding(
          //     padding: const EdgeInsets.only(top: AppSpacing.sm),
          //     child: AppText(
          //       'Others can tap Join above to enter your lobby.',
          //       style: TextStyles.caption2(context).copyWith(
          //         color: AppColor.white.withValues(alpha: 0.85),
          //         fontStyle: FontStyle.italic,
          //       ),
          //     ),
          //   ),
        ],
      ),
    );
  }

  int _getVipLevelIdForChat(
    int userId,
    bool isCurrentUser,
    RoomSocketState roomSocketState,
  ) {
    final fromApi = roomSocketState.memberVipLevels[userId];
    if (fromApi != null && fromApi > 0) return fromApi;
    if (isCurrentUser) {
      return ref.read(localUserProvider).value?.vipLevelId ?? 0;
    }
    final profileAsync = ref.watch(visitedUserProfileProvider(userId));
    final fromProfile = profileAsync.whenOrNull(data: (v) => v?.vipLevelId);
    return fromProfile ?? 0;
  }

  Future<void> _refreshCurrentUserWallet(int userId) async {
    try {
      await ref
          .read(walletControllerProvider.notifier)
          .bootstrap(userId, forceRefresh: true);
      ref.invalidate(localUserProvider);
      await ref.read(localUserProvider.future);
    } catch (_) {
      // Ignore profile wallet refresh failure; keep user flow stable.
    }
  }

  Widget _buildMessageBubble(
    BuildContext context, {
    required RoomChatMessage message,
    required int vipLevelId,
    required int? currentUserId,
  }) {
    final vipBubbleUrl = vipLevelId > 0
        ? ref.read(vipProvider).getVIPBubbleImage(vipLevelId)
        : null;
    final hasVipBubble = vipBubbleUrl != null && vipBubbleUrl.trim().isNotEmpty;
    final mentionsMe =
        message.isMentioningUser(currentUserId) &&
        message.userId != currentUserId;
    final hasMention = message.taggedUserId != null;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: hasVipBubble
            ? null
            : (mentionsMe
                  ? AppColor.gold.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: .6)),
        borderRadius: BorderRadius.circular(10),
        border: mentionsMe
            ? Border.all(color: AppColor.gold.withValues(alpha: 0.55), width: 1)
            : null,
        image: hasVipBubble
            ? DecorationImage(
                image: CachedNetworkImageProvider(vipBubbleUrl),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: hasMention
          ? ChatMentionText(
              text: message.message,
              taggedUserId: message.taggedUserId,
              taggedUserName: message.taggedUserName,
              baseStyle: TextStyles.caption(
                context,
              ).copyWith(color: const Color.fromARGB(255, 2, 2, 2)),
              onMentionTap: (userId) => _openUserProfile(context, userId),
            )
          : AppText(
              message.message,
              style: TextStyles.caption(
                context,
              ).copyWith(color: AppColor.white),
            ),
    );
  }

  Widget userWelcomeMessageWithInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppText(
        "Welcome to ADL VoiceChat! Please Chat in decent Manners .",
        style: TextStyles.caption(context).copyWith(color: AppColor.tealColor),
      ),
    );
  }

  Widget _buildRoomBioTile(BuildContext context, String roomBio) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColor.primary,
            AppColor.primary,
            Colors.purpleAccent.shade700,
          ],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppText(
        roomBio,
        style: TextStyles.caption(
          context,
        ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
// class CommentSection extends ConsumerStatefulWidget {
//   const CommentSection({super.key});
//
//   @override
//   ConsumerState<CommentSection> createState() => _CommentSectionState();
// }
//
// class _CommentSectionState extends ConsumerState<CommentSection> {
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   int _lastMessageCount = 0;
//   int _selectedTab = 2;
//   bool _chessInviteJoinBusy = false;
//
//   @override
//   void dispose() {
//     _messageController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   void _scrollToBottom() {
//     if (_scrollController.hasClients) {
//       _scrollController.animateTo(
//         _scrollController.position.maxScrollExtent,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final roomSocketState = ref.watch(roomSocketProvider);
//     final roomState = roomSocketState.roomState;
//     final chatMessages = roomSocketState.chatMessages;
//
//     // Only scroll when new messages are added (not on every rebuild)
//     if (chatMessages.length > _lastMessageCount) {
//       _lastMessageCount = chatMessages.length;
//       // Defer scroll to next frame to avoid blocking build
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           _scrollToBottom();
//         }
//       });
//     }
//
//     return Column(
//       // mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Chat tabs: All, Gifts, Chat
//         _buildChatTabs(context),
//         AppSpacing.sizedBoxSm,
//
//         // Chat messages scrollable area
//         Expanded(
//           child: SingleChildScrollView(
//             padding: EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.md),
//             controller: _scrollController,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Welcome messages (keep at top) - only show in Chat tab
//                 if (_selectedTab == 2) ...[
//                   userWelcomeMessageWithInfo(context),
//                   // AppSpacing.sizedBoxMd,
//                   // userWelcomeToOtherMessageWithInfo(context),
//                   AppSpacing.sizedBoxMd,
//                   if (roomState.room?.roomBio != null &&
//                       roomState.room!.roomBio!.trim().isNotEmpty) ...[
//                     _buildRoomBioTile(context, roomState.room!.roomBio!),
//                     AppSpacing.sizedBoxMd,
//                   ],
//                 ],
//
//                 // Real chat messages - filter based on selected tab
//                 ..._getFilteredMessages(chatMessages, roomState).map((message) {
//                   final isCurrentUser =
//                       message.userId == roomState.currentUserId;
//
//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: AppSpacing.md),
//                     child: _buildChatMessage(
//                       context,
//                       message: message,
//                       isCurrentUser: isCurrentUser,
//                     ),
//                   );
//                 }),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildChatTabs(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
//       child: Row(
//         children: [
//           _buildTab(context, 'All', 0),
//           AppSpacing.sizedBoxMd,
//           _buildTab(context, 'Gifts', 1),
//           AppSpacing.sizedBoxMd,
//           _buildTab(context, 'Chat', 2),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTab(BuildContext context, String label, int index) {
//     final isSelected = _selectedTab == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedTab = index;
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(
//           horizontal: AppSpacing.sm,
//           vertical: AppSpacing.sm,
//         ),
//         color: Colors.transparent,
//         // decoration: BoxDecoration(
//         //   color: isSelected
//         //       ? AppColor.primary.withValues(alpha: 0.8)
//         //       : Colors.transparent,
//         //   borderRadius: BorderRadius.circular(20),
//         //   border: Border.all(
//         //     color: isSelected
//         //         ? AppColor.primary
//         //         : Colors.white.withValues(alpha: 0.3),
//         //     width: 1,
//         //   ),
//         // ),
//         child: AppText(
//           label,
//           style: TextStyles.viewAllBtn(context).copyWith(
//             color: isSelected
//                 ? AppColor.white
//                 : AppColor.white.withValues(alpha: 0.7),
//             fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
//           ),
//         ),
//       ),
//     );
//   }
//
//   List<RoomChatMessage> _getFilteredMessages(
//     List<RoomChatMessage> messages,
//     dynamic roomState,
//   ) {
//     switch (_selectedTab) {
//       case 0:
//         return messages;
//       case 1:
//         return messages.where((msg) {
//           final lowerMessage = msg.message.toLowerCase();
//           return lowerMessage.contains('sent') ||
//               lowerMessage.contains('lucky') ||
//               lowerMessage.contains('coins') ||
//               lowerMessage.contains('gift') ||
//               lowerMessage.contains('congratulations');
//         }).toList();
//       case 2:
//         return messages.where((msg) {
//           final lowerMessage = msg.message.toLowerCase();
//           return !lowerMessage.contains('sent') &&
//               !lowerMessage.contains('lucky') &&
//               !lowerMessage.contains('coins') &&
//               !lowerMessage.contains('congratulations');
//         }).toList();
//       default:
//         return messages;
//     }
//   }
//
//   Widget _buildChatMessage(
//     BuildContext context, {
//     required RoomChatMessage message,
//     required bool isCurrentUser,
//     String roomName = '',
//   }) {
//     // Use userDetails from message (preferred) or fallback to room members
//     final userName =
//         message.userDetails?.name ??
//         _getMemberName(message.userId) ??
//         'Unknown User';
//
//     final avatarUrl =
//         message.userDetails?.avatarUrl ?? _getMemberAvatar(message.userId);
//
//     // VIP level: memberVipLevels (API), localUserProvider (current user), profile fallback (others)
//     final roomSocketState = ref.watch(roomSocketProvider);
//     final effectiveVipLevelId = _getVipLevelIdForChat(
//       message.userId,
//       isCurrentUser,
//       roomSocketState,
//     );
//
//     // Check if user is host from room members
//     final isHost = _isUserHost(message.userId);
//     final currentUserId = ref.read(roomSocketProvider).roomState.currentUserId;
//     final roomSocketController = ref.read(roomSocketProvider.notifier);
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         GestureDetector(
//           onTap: () {
//             showModalBottomSheet(
//               backgroundColor: Colors.transparent,
//               isScrollControlled: true,
//               context: context,
//               builder: (_) {
//                 return ViewVisitorProfileAndRespectiveActions(
//                   userId: message.userId,
//                   isFromVoiceParty: true,
//                 );
//               },
//             );
//           },
//           child: CachedCircleAvatar(
//             imageUrl: avatarUrl ?? kPresetAvatars[0],
//             radius: AspectSize.scale(context, 15),
//           ),
//         ),
//         AppSpacing.sizedBoxMd,
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               GestureDetector(
//                 onTap: () {
//                   showModalBottomSheet(
//                     backgroundColor: Colors.transparent,
//                     isScrollControlled: true,
//                     context: context,
//                     builder: (_) {
//                       return ViewVisitorProfileAndRespectiveActions(
//                         userId: message.userId,
//                         isFromVoiceParty: true,
//                       );
//                     },
//                   );
//                 },
//                 child: Row(
//                   children: [
//                     AppText(
//                       userName,
//                       style: TextStyles.caption(context).copyWith(
//                         color: AppColor.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     if (isHost) ...[
//                       AppSpacing.sizedBoxXs,
//                       Icon(
//                         Icons.shield_moon,
//                         size: AspectSize.scale(context, 12),
//                         color: AppColor.white,
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               AppSpacing.sizedBoxXs,
//               if ((message.message == Label.userRoomJoinMessage &&
//                   message.userId != currentUserId))
//                 Container(
//                   constraints: BoxConstraints(maxWidth: ScreenSize.width / 2.3),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: AppSpacing.md,
//                     vertical: AppSpacing.sm,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withValues(alpha: .6),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     children: [
//                       AppText(message.message, color: AppColor.white),
//                       if (message.message == Label.userRoomJoinMessage &&
//                           message.userId != currentUserId)
//                         GestureDetector(
//                           onTap: () {
//                             final greetMessage = Label.userWelcomeGreet
//                                 .replaceFirst(
//                                   '{}',
//                                   userName,
//                                 ) // Replaces the name
//                                 .replaceFirst(
//                                   '{i}',
//                                   roomName,
//                                 ); // Replaces the opening tag with the room name;
//                             roomSocketController.sendChatMessage(greetMessage);
//                           },
//                           child: AppText('  👋'),
//                         ),
//                     ],
//                   ),
//                 )
//               else if (message.isGiftMessage && message.customMessage != null)
//                 _buildGiftMessageWidget(context, message)
//               else if (_isChessVoiceRoomInvite(message))
//                 _buildChessInviteBubble(context, message)
//               else
//                 _buildMessageBubble(
//                   context,
//                   message: message,
//                   vipLevelId: effectiveVipLevelId,
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildGiftMessageWidget(
//     BuildContext context,
//     RoomChatMessage message,
//   ) {
//     try {
//       // Parse custom_message JSON string
//       if (message.customMessage == null) {
//         return Container(
//           padding: const EdgeInsets.symmetric(
//             horizontal: AppSpacing.md,
//             vertical: AppSpacing.sm,
//           ),
//           decoration: BoxDecoration(
//             color: Colors.black.withValues(alpha: .6),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: AppText(
//             message.message,
//             style: TextStyles.caption(context).copyWith(color: AppColor.white),
//           ),
//         );
//       }
//
//       final giftData =
//           jsonDecode(message.customMessage!) as Map<String, dynamic>;
//       final gift = GiftReceived.fromJson(giftData);
//
//       // Show animated gift item with message text below
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           _AnimatedGiftChatCard(gift: gift),
//           const SizedBox(height: 2),
//           // Message text below the gift
//           // Container(
//           //   constraints: BoxConstraints(maxWidth: ScreenSize.width / 1.4),
//           //   decoration: BoxDecoration(color: Colors.black.withValues(alpha: .4),borderRadius: BorderRadius.circular(5)),
//           //   padding: const EdgeInsets.symmetric(
//           //     horizontal: AppSpacing.sm,
//           //     vertical: AppSpacing.xs,
//           //   ),
//           //   child: AppText(
//           //     message.message,
//           //     style: TextStyles.caption(
//           //       context,
//           //     ).copyWith(color: AppColor.white),
//           //   ),
//           // ),
//         ],
//       );
//     } catch (e) {
//       // Fallback to regular message if parsing fails
//       return Container(
//         padding: const EdgeInsets.symmetric(
//           horizontal: AppSpacing.md,
//           vertical: AppSpacing.sm,
//         ),
//         decoration: BoxDecoration(
//           color: Colors.black.withValues(alpha: .6),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: AppText(
//           message.message,
//           style: TextStyles.caption(context).copyWith(color: AppColor.white),
//         ),
//       );
//     }
//   }
//
//   // Helper methods to get member info from room state (fallback)
//   String? _getMemberName(int userId) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final roomState = roomSocketState.roomState;
//     try {
//       final member = roomState.members.firstWhere(
//         (m) => m.userId == userId && m.leftAt == null,
//       );
//       return member.name;
//     } catch (e) {
//       return null;
//     }
//   }
//
//   String? _getMemberAvatar(int userId) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final roomState = roomSocketState.roomState;
//     try {
//       final member = roomState.members.firstWhere(
//         (m) => m.userId == userId && m.leftAt == null,
//       );
//       return member.avatarUrl;
//     } catch (e) {
//       return null;
//     }
//   }
//
//   bool _isUserHost(int userId) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final roomState = roomSocketState.roomState;
//     try {
//       final member = roomState.members.firstWhere(
//         (m) => m.userId == userId && m.leftAt == null,
//       );
//       return member.role == 'host';
//     } catch (e) {
//       return false;
//     }
//   }
//
//   bool _isChessVoiceRoomInvite(RoomChatMessage m) {
//     if (m.isChessInviteMessage) return true;
//     return RegExp(
//       r'Room code:\s*\S+',
//       caseSensitive: false,
//     ).hasMatch(m.message);
//   }
//
//   String? _chessRoomCodeFromMessage(RoomChatMessage m) {
//     if (m.customMessage != null && m.customMessage!.trim().isNotEmpty) {
//       try {
//         final decoded = jsonDecode(m.customMessage!);
//         if (decoded is Map && decoded['chess_room_id'] != null) {
//           final s = decoded['chess_room_id'].toString().trim();
//           if (s.isNotEmpty) return s;
//         }
//       } catch (_) {}
//     }
//     final match = RegExp(r'Room code:\s*(\S+)').firstMatch(m.message);
//     return match?.group(1);
//   }
//
//   Widget _buildChessInviteBubble(
//     BuildContext context,
//     RoomChatMessage message,
//   ) {
//     final code = _chessRoomCodeFromMessage(message) ?? '';
//     final currentUserId = ref.read(roomSocketProvider).roomState.currentUserId;
//     final isSender = message.userId == currentUserId;
//
//     return Container(
//       constraints: BoxConstraints(maxWidth: ScreenSize.width / 1.25),
//       padding: const EdgeInsets.symmetric(
//         horizontal: AppSpacing.md,
//         vertical: AppSpacing.sm,
//       ),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppColor.primary.withValues(alpha: 0.95),
//             Colors.deepPurple.shade800.withValues(alpha: 0.9),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.25),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             children: [
//               const Text('♟️', style: TextStyle(fontSize: 18)),
//               AppSpacing.sizedBoxXs,
//               Expanded(
//                 child: AppText(
//                   'Chess invite',
//                   style: TextStyles.caption(context).copyWith(
//                     color: AppColor.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           AppSpacing.sizedBoxXs,
//           AppText(
//             message.message,
//             style: TextStyles.caption2(context).copyWith(
//               color: AppColor.white.withValues(alpha: 0.95),
//               height: 1.35,
//             ),
//           ),
//           if (code.isNotEmpty) ...[
//             AppSpacing.sizedBoxSm,
//             Container(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: AppSpacing.sm,
//                 vertical: AppSpacing.xs,
//               ),
//               decoration: BoxDecoration(
//                 color: Colors.black.withValues(alpha: 0.25),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: SelectableText(
//                       code,
//                       style: TextStyles.caption(context).copyWith(
//                         color: AppColor.white,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () async {
//                       await Clipboard.setData(ClipboardData(text: code));
//                       if (!context.mounted) return;
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text('Chess room code copied'),
//                           behavior: SnackBarBehavior.floating,
//                         ),
//                       );
//                     },
//                     child: AppText(
//                       'Copy',
//                       style: TextStyles.caption2(
//                         context,
//                       ).copyWith(color: AppColor.white),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//           if (code.isNotEmpty && !isSender) ...[
//             AppSpacing.sizedBoxSm,
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColor.white,
//                   foregroundColor: AppColor.primary,
//                   padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 onPressed: _chessInviteJoinBusy
//                     ? null
//                     : () async {
//                         setState(() => _chessInviteJoinBusy = true);
//                         await joinVoiceRoomChessWithCode(
//                           ref: ref,
//                           context: context,
//                           roomCode: code,
//                           setBusy: (b) {
//                             if (mounted) {
//                               setState(() => _chessInviteJoinBusy = b);
//                             }
//                           },
//                         );
//                       },
//                 child: _chessInviteJoinBusy
//                     ? SizedBox(
//                         height: 18,
//                         width: 18,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: AppColor.primary,
//                         ),
//                       )
//                     : AppText(
//                         'Join game',
//                         style: TextStyles.caption(context).copyWith(
//                           fontWeight: FontWeight.bold,
//                           color: AppColor.primary,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//           if (isSender && code.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.only(top: AppSpacing.sm),
//               child: AppText(
//                 'Others can tap Join above to enter your lobby.',
//                 style: TextStyles.caption2(context).copyWith(
//                   color: AppColor.white.withValues(alpha: 0.85),
//                   fontStyle: FontStyle.italic,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   /// VIP level for chat bubble: memberVipLevels, localUser (current), profile fallback (others)
//   int _getVipLevelIdForChat(
//     int userId,
//     bool isCurrentUser,
//     RoomSocketState roomSocketState,
//   ) {
//     final fromApi = roomSocketState.memberVipLevels[userId];
//     if (fromApi != null && fromApi > 0) return fromApi;
//     if (isCurrentUser) {
//       return ref.read(localUserProvider).value?.vipLevelId ?? 0;
//     }
//     // Fallback: fetch profile for other users
//     final profileAsync = ref.watch(visitedUserProfileProvider(userId));
//     final fromProfile = profileAsync.whenOrNull(data: (v) => v?.vipLevelId);
//     return fromProfile ?? 0;
//   }
//
//   /// Build message bubble - VIP bubble when user has VIP, else default black box
//   Widget _buildMessageBubble(
//     BuildContext context, {
//     required RoomChatMessage message,
//     required int vipLevelId,
//   }) {
//     final vipBubbleUrl = vipLevelId > 0
//         ? ref.read(vipProvider).getVIPBubbleImage(vipLevelId)
//         : null;
//     final hasVipBubble = vipBubbleUrl != null && vipBubbleUrl.trim().isNotEmpty;
//
//     return Container(
//       padding: const EdgeInsets.symmetric(
//         horizontal: AppSpacing.md,
//         vertical: AppSpacing.sm,
//       ),
//       decoration: BoxDecoration(
//         color: hasVipBubble ? null : Colors.white.withValues(alpha: .6),
//         borderRadius: BorderRadius.circular(10),
//         image: hasVipBubble
//             ? DecorationImage(
//                 image: CachedNetworkImageProvider(vipBubbleUrl),
//                 fit: BoxFit.cover,
//               )
//             : null,
//       ),
//       child: AppText(
//         message.message,
//         style: TextStyles.caption(context).copyWith(color: AppColor.white),
//       ),
//     );
//   }
//
//   Widget userWelcomeMessageWithInfo(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(
//         horizontal: AppSpacing.md,
//         vertical: AppSpacing.sm,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white.withValues(alpha: .6),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: AppText(
//         "Welcome to ADL VoiceChat! Please Chat in decent Manners .",
//         style: TextStyles.caption(context).copyWith(color: AppColor.tealColor),
//       ),
//     );
//   }
//
//   Widget userWelcomeToOtherMessageWithInfo(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(
//         horizontal: AppSpacing.md,
//         vertical: AppSpacing.sm,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.black.withValues(alpha: .6),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: AppText(
//         "Welcome everyone! Let's chat and have fun together!",
//         style: TextStyles.caption(context).copyWith(color: AppColor.tealColor),
//       ),
//     );
//   }
//
//   Widget _buildRoomBioTile(BuildContext context, String roomBio) {
//     return Container(
//       padding: const EdgeInsets.symmetric(
//         horizontal: AppSpacing.md,
//         vertical: AppSpacing.sm,
//       ),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppColor.primary,
//             AppColor.primary,
//             Colors.purpleAccent.shade700,
//           ],
//         ),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: AppText(
//         roomBio,
//         style: TextStyles.caption(
//           context,
//         ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
//       ),
//     );
//   }
// }

/// Animated gift chat card widget with interactive design
class _AnimatedGiftChatCard extends StatefulWidget {
  final GiftReceived gift;

  const _AnimatedGiftChatCard({required this.gift});

  @override
  State<_AnimatedGiftChatCard> createState() => _AnimatedGiftChatCardState();
}

class _AnimatedGiftChatCardState extends State<_AnimatedGiftChatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isHovered = true),
      onTapUp: (_) => setState(() => _isHovered = false),
      onTapCancel: () => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          constraints: BoxConstraints(maxWidth: ScreenSize.width / 1.4),
          padding: const EdgeInsets.only(
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            top: 2,
            bottom: AppSpacing.sm,
          ),

          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gift animation with rotation
                  // AnimatedBuilder(
                  //   animation: _controller,
                  //   builder: (context, child) {
                  //     return Transform.scale(
                  //       scale: _scaleAnimation.value,
                  //       child: Transform.rotate(
                  //         angle: _rotationAnimation.value,
                  //         child: Container(
                  //           width: AspectSize.scale(context, 60),
                  //           height: AspectSize.scale(context, 60),
                  //           decoration: BoxDecoration(
                  //             shape: BoxShape.circle,
                  //             gradient: RadialGradient(
                  //               colors: [
                  //                 Colors.white.withValues(alpha: 0.4),
                  //                 Colors.transparent,
                  //               ],
                  //             ),
                  //             boxShadow: [
                  //               BoxShadow(
                  //                 color: Colors.white.withValues(alpha: 0.5),
                  //                 blurRadius: 8,
                  //                 spreadRadius: 1,
                  //               ),
                  //               BoxShadow(
                  //                 color: Colors.amber.withValues(alpha: 0.3),
                  //                 blurRadius: 10,
                  //                 spreadRadius: 0.5,
                  //               ),
                  //             ],
                  //           ),
                  //           child: CachedImage(
                  //             imageUrl: widget.gift.gift.animation,
                  //             fit: BoxFit.contain,
                  //           ),
                  //         ),
                  //       ),
                  //     );
                  //   },
                  // ),
                  // Gift info section - compact
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Gift name with icon
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.card_giftcard,
                            size: AspectSize.scale(context, 12),
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: AppText(
                              widget.gift.gift.name,
                              style: TextStyles.caption2(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    offset: const Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Target label: "Whole seat" or "All room" (no specific person name/image)
                  // Container(
                  //   width: 1,
                  //   height: 40,
                  //   color: Colors.white.withValues(alpha: 0.3),
                  //   margin: const EdgeInsets.symmetric(horizontal: 6),
                  // ),
                  // Column(
                  //   mainAxisSize: MainAxisSize.min,
                  //   children: [
                  //     Icon(
                  //       widget.gift.senderId == widget.gift.receiverId
                  //           ? Icons.groups
                  //           : Icons.event_seat,
                  //       size: 14,
                  //       color: Colors.white.withValues(alpha: 0.9),
                  //     ),
                  //     const SizedBox(height: 4),
                  //     AppText(
                  //       widget.gift.senderId == widget.gift.receiverId
                  //           ? 'All room'
                  //           : 'Whole seat',
                  //       style: TextStyles.caption(context).copyWith(
                  //         color: Colors.white,
                  //         fontWeight: FontWeight.w600,
                  //         fontSize: 11,
                  //         shadows: [
                  //           Shadow(
                  //             color: Colors.black.withValues(alpha: 0.5),
                  //             offset: const Offset(0, 1),
                  //             blurRadius: 2,
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for sparkle effect
class _SparklePainter extends CustomPainter {
  final double animationValue;

  _SparklePainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw sparkles at different positions
    final sparkles = [
      Offset(size.width * 0.2, size.height * 0.3),
      Offset(size.width * 0.8, size.height * 0.2),
      Offset(size.width * 0.7, size.height * 0.7),
      Offset(size.width * 0.3, size.height * 0.8),
    ];

    for (var i = 0; i < sparkles.length; i++) {
      final sparkle = sparkles[i];
      final opacity = (0.3 + (animationValue + i * 0.25) % 1.0 * 0.7);
      final sparklePaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      // Draw star shape
      final path = Path();
      final radius = 3.0;
      for (var j = 0; j < 5; j++) {
        final angle = (j * 4 * math.pi / 5) - math.pi / 2;
        final x =
            sparkle.dx + radius * (j % 2 == 0 ? 1 : 0.5) * math.cos(angle);
        final y =
            sparkle.dy + radius * (j % 2 == 0 ? 1 : 0.5) * math.sin(angle);
        if (j == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
