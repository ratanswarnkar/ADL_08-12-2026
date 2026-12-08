import 'package:grandMastii/features/game/baishun/baishun_game_catalog.dart';
import 'dart:convert';

import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/emoji_picker_widget.dart';
import 'package:grandMastii/features/voice_party/widgets/gift_sheet.dart';
import 'package:grandMastii/features/voice_party/widgets/mic_options_dialog.dart';
import 'package:grandMastii/features/voice_party/widgets/new_room_settings_sheet.dart';
import 'package:grandMastii/features/voice_party/widgets/queue_management_sheet.dart';
import 'package:grandMastii/features/voice_party/widgets/send_message_field_logic.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:grandMastii/features/game/ludo_game/helper/ludo_voice_room_helper.dart';
import 'package:grandMastii/features/game/ludo_game/online/ui/widget/voice_party_ludo_package_sheet.dart';

import '../../chat/view/chat_tab.dart' show ChatsTab;
import '../../game/view/chess_room_joined_parser.dart';
import '../../game/helper/chess_voice_room_join_helper.dart';
import '../../game/live_games/widgets/all_games_modal.dart';
import '../../game/live_games/sheets/card_game_sheet.dart';
import '../../game/live_games/sheets/greedy_game_sheet.dart';
import '../../game/live_games/sheets/spin_game_sheet.dart';
import '../../game/live_games/sheets/dice_game_sheet.dart';

class RoomActionsUser extends ConsumerStatefulWidget {
  const RoomActionsUser({super.key});

  @override
  ConsumerState<RoomActionsUser> createState() => _RoomActionsUserState();
}

class _RoomActionsUserState extends ConsumerState<RoomActionsUser> {
  bool _isCreatingChessGame = false;
  bool _isCreatingLudoGame = false;
  final ApiClient _api = ApiClient.instance;

  // ── Chess: room host can create a lobby; everyone else joins via code ─────
  //
  // Future<void> _openChessOptions(BuildContext ctx) async {
  //   if (_isCreatingChessGame) return;
  //   final isVoiceRoomHost = ref
  //       .read(roomSocketProvider)
  //       .roomState
  //       .isCurrentUserHost();
  //   if (!isVoiceRoomHost) {
  //     _showJoinChessDialog(ctx);
  //     return;
  //   }
  //   await showModalBottomSheet<void>(
  //     context: ctx,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (sheetCtx) => SafeArea(
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           ListTile(
  //             leading: Icon(Icons.add_circle_outline, color: AppColor.primary),
  //             title: const AppText(
  //               'Create new chess game',
  //               fontWeight: FontWeight.w600,
  //             ),
  //             subtitle: AppText(
  //               'Only one player does this — you get a code to share.',
  //               fontSize: 12,
  //               color: Colors.grey.shade600,
  //             ),
  //             onTap: () {
  //               Navigator.pop(sheetCtx);
  //               _createNewChessGame(ctx);
  //             },
  //           ),
  //           Divider(height: 1, color: Colors.grey.shade300),
  //           // ListTile(
  //           //   leading: Icon(Icons.link, color: AppColor.primary),
  //           //   title: const AppText(
  //           //     'Join with room code',
  //           //     fontWeight: FontWeight.w600,
  //           //   ),
  //           //   subtitle: AppText(
  //           //     'Use the chess code someone shared.',
  //           //     fontSize: 12,
  //           //     color: Colors.grey.shade600,
  //           //     onTap: () {
  //           //       Navigator.pop(sheetCtx);
  //           //       _showJoinChessDialog(ctx);
  //           //     },
  //           //   ),
  //           // ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // // Ludo Options Sheet (Create ya Join) — only host can create (same rule as chess).
  // void _openLudoOptions(BuildContext context) {
  //   final isVoiceRoomHost = ref
  //       .read(roomSocketProvider)
  //       .roomState
  //       .isCurrentUserHost();
  //   if (!isVoiceRoomHost) {
  //     _showJoinLudoDialog(context);
  //     return;
  //   }
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     builder: (ctx) => Container(
  //       height: 220,
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //       ),
  //       child: Column(
  //         children: [
  //           const SizedBox(height: 15),
  //           const AppText(
  //             'Ludo Game',
  //             fontSize: 18,
  //             fontWeight: FontWeight.bold,
  //             color: Colors.black,
  //           ),
  //           const Divider(),
  //           ListTile(
  //             leading: const Icon(Icons.add_circle_outline, color: Colors.red),
  //             title: const AppText('Create New Game', color: Colors.black),
  //             onTap: () {
  //               Navigator.pop(ctx);
  //               _handleCreateLudo(); // Create function call
  //             },
  //           ),
  //           // ListTile(
  //           //   leading: const Icon(Icons.vpn_key_outlined, color: Colors.blue),
  //           //   title: const AppText('Join with Code', color: Colors.black),
  //           //   onTap: () {
  //           //     Navigator.pop(ctx);
  //           //     _showJoinLudoDialog(context);
  //           //   },
  //           // ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Ludo Create: package picker → REST createLudoRoom → chat invite → inline board.
  Future<void> _handleCreateLudo({int betAmount = 0}) async {
    if (_isCreatingLudoGame) return;
    if (!ref.read(roomSocketProvider).roomState.isCurrentUserHost()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only the room host can create a Ludo game.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _isCreatingLudoGame = true);

    final localUser = ref.read(localUserProvider).asData?.value;
    final uid = localUser?.id;
    final userId = localUser?.id.toString() ?? '';
    final userName = localUser?.name ?? 'Player';

    if (uid == null) {
      if (mounted) {
        setState(() => _isCreatingLudoGame = false);
      }
      return;
    }

    try {
      final ludoResult = await voicePartyLudoCreateRoomApi(
        userId: uid,
        betAmount: betAmount,
      );
      if (!ludoResult.isSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ludoResult.errorMessage ??
                    'Could not create Ludo room. Please try again.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }
      final ludoRoomId = ludoResult.roomCode!;

      final packageLabel = betAmount <= 0 ? 'Free' : '$betAmount diamonds';
      await ref
          .read(roomSocketProvider.notifier)
          .sendChatMessage(
            '🎲 ${userName.trim().isEmpty ? 'Host' : userName.trim()} started a $packageLabel Ludo match. Room code: $ludoRoomId — Tap Join to play!',
            type: 'ludo_invite',
            customMessage: jsonEncode({
              'ludo_room_id': ludoRoomId,
              'host_user_id': uid,
              'bet_amount': betAmount,
              'kind': 'voice_room_ludo_invite',
            }),
          );

      syncVoicePartyLudoGameToRoom(
        ref: ref,
        userIds: [uid],
        gameData: {
          'type': 'ludo',
          'roomCode': ludoRoomId,
          'ludo_room_id': ludoRoomId,
          'bet_amount': betAmount,
          'entryAmount': betAmount,
          'hostId': userId,
          'players': [
            {'userId': userId, 'name': userName},
          ],
        },
      );
      await _refreshCurrentUserWallet(uid);

      debugPrint('🎲 Ludo voice party session (API): $ludoRoomId');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ludo game started — code sent to chat.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error creating ludo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not start Ludo. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCreatingLudoGame = false);
      }
    }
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
  //
  // void _showJoinLudoDialog(BuildContext ctx) {
  //   showDialog<void>(
  //     context: ctx,
  //     builder: (_) =>
  //         _JoinLudoRoomCodeDialog(onJoinWithCode: _joinVoicePartyLudoWithCode),
  //   );
  // }
  //
  // Future<void> _joinVoicePartyLudoWithCode(String rawCode) async {
  //   if (_isCreatingLudoGame) return;
  //   setState(() => _isCreatingLudoGame = true);
  //   try {
  //     final localUser = ref.read(localUserProvider).asData?.value;
  //     final uid = localUser?.id;
  //     if (uid == null) return;
  //
  //     final resolved = await voicePartyLudoJoinRoomApi(
  //       userId: uid,
  //       roomCode: rawCode,
  //     );
  //     if (!mounted) return;
  //     if (resolved == null) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Could not join Ludo. Check the room code.'),
  //           behavior: SnackBarBehavior.floating,
  //         ),
  //       );
  //       return;
  //     }
  //
  //     syncVoicePartyLudoGameToRoom(
  //       ref: ref,
  //       userIds: [uid],
  //       gameData: {
  //         'type': 'ludo',
  //         'roomCode': resolved,
  //         'ludo_room_id': resolved,
  //       },
  //     );
  //
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Joining Ludo in the room view…'),
  //           behavior: SnackBarBehavior.floating,
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('Ludo join error: $e');
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Could not join Ludo. Please try again.'),
  //           behavior: SnackBarBehavior.floating,
  //         ),
  //       );
  //     }
  //   } finally {
  //     if (mounted) {
  //       setState(() => _isCreatingLudoGame = false);
  //     }
  //   }
  // }

  /// One player calls [findOrCreateGame]; receives [roomJoined] then waiting UI.
  /// Only the voice-room host may create a chess lobby.
  Future<void> _createNewChessGame(BuildContext ctx) async {
    if (_isCreatingChessGame) return;

    if (!ref.read(roomSocketProvider).roomState.isCurrentUserHost()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only the room host can create a chess game.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final localUser = ref.read(localUserProvider).asData?.value;
    final userId = localUser?.id.toString() ?? '';
    final userName = localUser?.name ?? 'Player';

    if (userId.isEmpty) return;

    setState(() => _isCreatingChessGame = true);

    _api.onChessRoomJoined((data) async {
      if (!mounted) return;
      final flat = flattenChessRoomJoinedPayload(data);
      if (flat.isEmpty) return;

      final roomId = flat['roomId']?.toString() ?? '';
      final turnPlayerId = flat['turnPlayerId']?.toString();
      final plist = flat['players'];
      final players = plist is List
          ? List<Map<String, dynamic>>.from(
              plist.map(
                (p) => p is Map
                    ? Map<String, dynamic>.from(p)
                    : <String, dynamic>{},
              ),
            )
          : <Map<String, dynamic>>[];
      final isMyTurn =
          turnPlayerId != null &&
          turnPlayerId.toString().trim() == userId.trim();
      bool? initialWTurn;
      final iw = flat['isWhiteTurn'];
      if (iw is bool) {
        initialWTurn = iw;
      } else if (iw is num) {
        initialWTurn = iw != 0;
      }

      _api.offChessRoomJoined();

      if (!mounted) return;
      setState(() => _isCreatingChessGame = false);

      if (roomId.isNotEmpty) {
        await ref
            .read(roomSocketProvider.notifier)
            .sendChatMessage(
              '♟️ ${userName.trim().isEmpty ? 'Host' : userName.trim()} started a chess match. Room code: $roomId — others: tap Join below or Game → Join with code.',
              type: kChessInviteGroupChatType,
              customMessage: jsonEncode({
                'chess_room_id': roomId,
                'kind': 'voice_room_chess_invite',
              }),
            );
      }

      final roomIdInt = int.tryParse(
        (ref.read(roomSocketProvider).currentRoomId ?? '').toString(),
      );
      final myUserIdInt = int.tryParse(userId.trim()) ?? 0;
      final userIds = players
          .map((e) => int.tryParse(e['userId']?.toString() ?? ''))
          .whereType<int>()
          .toList();
      ref
          .read(roomSocketProvider.notifier)
          .setRoomGameStatus(
            roomId: roomIdInt ?? 0,
            userIds: userIds,
            gameData: {
              'chessRoomId': roomId,
              'turnPlayerId': turnPlayerId,
              'isWhiteTurn': initialWTurn ?? true,
              'players': players,
              'isMyTurn': isMyTurn,
            },
          );
      if ((roomIdInt ?? 0) > 0) {
        _api.emitRoomUpdateGameStatus(
          roomId: roomIdInt ?? 0,
          userId: myUserIdInt,
          gameData: {
            'chessRoomId': roomId,
            'turnPlayerId': turnPlayerId,
            'isWhiteTurn': initialWTurn ?? true,
            'players': players,
            'isMyTurn': isMyTurn,
          },
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chess game enabled in room view.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });

    try {
      await _api.emitChessFindOrCreateGame(userId: userId, name: userName);
    } catch (e) {
      _api.offChessRoomJoined();
      if (mounted) {
        setState(() => _isCreatingChessGame = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create chess game. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showJoinChessDialog(BuildContext ctx) {
    final prefilled =
        ref.read(roomSocketProvider).roomState.room?.roomCode.trim() ?? '';
    showDialog<void>(
      context: ctx,
      builder: (_) => _JoinChessRoomCodeDialog(
        initialCode: prefilled,
        onJoinWithCode: (code) => _joinChessGameWithCode(ctx, code),
      ),
    );
  }

  Future<void> _joinChessGameWithCode(BuildContext ctx, String roomCode) async {
    setState(() => _isCreatingChessGame = true);
    await joinVoiceRoomChessWithCode(
      ref: ref,
      context: ctx,
      roomCode: roomCode,
      setBusy: (busy) {
        if (mounted) setState(() => _isCreatingChessGame = busy);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final micPosition = roomState.currentUserPosition;
    final hasMicPosition = micPosition != null;
    // final isHost = roomState.isCurrentUserHost();
    //
    // final roomType = roomState.room?.roomType ?? 1;

    return Container(
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.sm,
        right: AppSpacing.sm,
        top: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Mic button (when on seat)
          // _buildMicButton(
          //   context,
          //   ref,
          //   callState,
          //   callController,
          //   hasMicPosition,
          // ),
          // 2. Message writing area
          Expanded(child: _buildMessageInput(context, ref, hasMicPosition)),
          if (hasMicPosition) ...[
            AppSpacing.sizedBoxSm,
            _buildSeatMicToggle(context, ref),
          ],
          AppSpacing.sizedBoxSm,
          if (hasMicPosition)
            EmojiPickerWidget(
              onEmojiSelected: (emoji) {
                final roomSocketController = ref.read(
                  roomSocketProvider.notifier,
                );
                roomSocketController.sendEmojiReaction(emoji);
              },
            ),
          AppSpacing.sizedBoxSm,
          _buildGameButton(context, ref),
          AppSpacing.sizedBoxSm,
          _buildGiftButton(context, ref),
          AppSpacing.sizedBoxSm,
          _buildMessageList(context, ref, roomState),
          AppSpacing.sizedBoxSm,
          _buildSettingsButton(context, ref, roomState),
          // if (isHost) _buildSettingsButton(context, ref, roomState),
          Consumer(
            builder: (context, ref, child) {
              final roomSocketState = ref.watch(roomSocketProvider);
              final isQueueMode =
                  roomSocketState.roomState.room?.isQueueMode ?? false;
              if (!isQueueMode) return const SizedBox.shrink();

              final queuedMembers = roomSocketState.roomState
                  .getQueuedMembers();
              final queueCount = queuedMembers.length;

              return GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => const QueueManagementSheet(),
                  );
                },
                child: Stack(
                  children: [
                    if (queueCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Center(
                            child: Text(
                              queueCount > 99 ? '99+' : '$queueCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Container(
                      margin: EdgeInsetsGeometry.only(left: AppSpacing.sm),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColor.primary.withValues(alpha: 0.9),
                            AppColor.primary.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.queue_music,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Quick mute/unmute while seated (between emoji and games).
  Widget _buildSeatMicToggle(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(voicePartyCallProvider);
    final controller = ref.read(voicePartyCallProvider.notifier);
    final isMuted = callState.isMuted;
    final busy = callState.isMicBusy;

    return GestureDetector(
      onTap: busy ? null : () => controller.toggleMute(),
      onLongPress: () {
        showModalBottomSheet(
          isScrollControlled: true,
          context: context,
          backgroundColor: Colors.transparent,
          builder: (_) => const UserMicOptionsDialog(),
        );
      },
      child: Container(
        alignment: Alignment.center,
        height: ScreenSize.width / 10,
        width: ScreenSize.width / 10,
        // padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isMuted
                ? [
                    Colors.red.withValues(alpha: 0.9),
                    Colors.red.withValues(alpha: 0.7),
                  ]
                : [
                    AppColor.primary.withValues(alpha: 0.9),
                    AppColor.primary.withValues(alpha: 0.7),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isMuted ? Colors.red : AppColor.primary).withValues(
                alpha: 0.4,
              ),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          isMuted ? CupertinoIcons.mic_slash : CupertinoIcons.mic_fill,
          size: ScreenSize.width / 15,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildMicButton(
    BuildContext context,
    WidgetRef ref,
    VoicePartyCallState callState,
    VoicePartyCallController controller,
    bool hasMicPosition,
  ) {
    if (!hasMicPosition) {
      return const SizedBox.shrink();
    }

    final iconData = callState.isMuted
        ? CupertinoIcons.mic_slash
        : CupertinoIcons.mic_fill;
    final isMuted = callState.isMuted;

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          isScrollControlled: true,
          context: context,
          backgroundColor: Colors.transparent,
          builder: (_) => const UserMicOptionsDialog(),
        );
      },
      child: Container(
        margin: EdgeInsetsGeometry.only(right: AppSpacing.sm),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isMuted
                ? [
                    Colors.red.withValues(alpha: 0.9),
                    Colors.red.withValues(alpha: 0.7),
                  ]
                : [
                    AppColor.primary.withValues(alpha: 0.9),
                    AppColor.primary.withValues(alpha: 0.7),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isMuted ? Colors.red : AppColor.primary).withValues(
                alpha: 0.4,
              ),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(iconData, size: 22, color: Colors.white),
      ),
    );
  }

  Widget _buildMessageInput(
    BuildContext context,
    WidgetRef ref,
    bool hasMicPosition,
  ) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final isGroupChatEnabled =
        roomSocketState.roomState.room?.isGroupChatEnabled ?? true;
    return GestureDetector(
      onTap: () {
        // Check if group chat is enabled
        if (!isGroupChatEnabled) {
          context.showIOSInfoDialog(
            title: 'Group Chat Disabled',
            message: 'The host has disabled group chat for this room.',
            confirmText: 'OK',
            onConfirm: context.pop,
          );
          return;
        }

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => SendMessageSheet(),
        );
      },
      child: Container(
        height: ScreenSize.width / 10,
        constraints: BoxConstraints(
          maxWidth: ScreenSize.width * 0.25,
          // minWidth: ScreenSize.width * 0.1,
        ),
        padding: const EdgeInsets.only(
          left: AppSpacing.sm,
          right: AppSpacing.sm,
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        // alignment: Alignment.cen,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColor.primary.withValues(alpha: .2),
              AppColor.primary.withValues(alpha: .2),
              // Colors.white.withValues(alpha: 1),
              // Colors.white.withValues(alpha: .5),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AppText(
          'Say hi...',
          color: Colors.white,
          fontWeight: FontWeight.bold,
          style: TextStyles.caption(context).copyWith(
            color: AppColor.white.withValues(alpha: 0.7),
            fontSize: AspectSize.scale(context, 13),
          ),
        ),
      ),
    );
  }

  Widget _buildGiftButton(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          constraints: BoxConstraints(maxHeight: ScreenSize.height / 1.8),
          builder: (_) {
            return const GiftSheet();
          },
        );
      },
      child: Container(
        height: ScreenSize.width / 10,
        width: ScreenSize.width / 10,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Color(0xFFFFE7A3)),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFFFE7A3).withValues(alpha: 0.4),
              blurRadius: 3,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Image.asset(
          Assets.assets.icons.profile.giftBox.path,
          height: ScreenSize.width / 13,
          width: ScreenSize.width / 13,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  // ... (imports same rahenge)

  Widget _buildGameButton(BuildContext ctx, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final selected = await showAllGamesModal(
          ctx,
          isCreatingLudo: _isCreatingLudoGame,
          isCreatingChess: _isCreatingChessGame,
        );
        if (!mounted || selected == null) return;

        switch (selected) {
          case 'card':
            showCardGameSheet(context);
            break;
          case 'greedy':
            showGreedyGameSheet(context);
            break;
          case 'spin':
            showSpinGameSheet(context);
            break;
          case 'dice':
            showDiceGameSheet(context);
            break;
          case 'ludo':
            final betAmount = await showVoicePartyLudoPackagePicker(
              context,
              ref: ref,
            );
            if (!mounted || betAmount == null) return;
            _handleCreateLudo(betAmount: betAmount);
            break;
          case 'chess':
            _createNewChessGame(context);
            break;
          case 'more_games':
            showBaishunGameCatalog(context);
            break;
        }
      },
      child: Container(
        alignment: Alignment.center,
        height: ScreenSize.width / 10,
        width: ScreenSize.width / 10,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFFFE7A3)),
        ),
        child: Icon(Icons.videogame_asset_rounded, size: ScreenSize.width / 14),
      ),
    );
  }


  Widget _buildSettingsButton(
    BuildContext context,
    WidgetRef ref,
    dynamic roomState,
  ) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) => NewRoomSettingsSheet(
            roomState: roomState,
            initialViewFromTopBar: false,
          ),
        );
      },
      child: Container(
        height: ScreenSize.width / 10,
        width: ScreenSize.width / 10,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),

          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 6,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Image.asset(
          Assets.assets.icons.myProfile.settiing.path,
          height: ScreenSize.width / 12,
          width: ScreenSize.width / 12,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildMessageList(
    BuildContext context,
    WidgetRef ref,
    dynamic roomState,
  ) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) => const _ChatBottomSheet(),
        );
      },
      child: Container(
        height: ScreenSize.width / 10,
        width: ScreenSize.width / 10,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),

          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 6,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Image.asset(
          Assets.assets.icons.addPeople.path,
          height: ScreenSize.width / 14,
          width: ScreenSize.width / 14,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _ChatBottomSheet extends StatelessWidget {
  const _ChatBottomSheet();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: AppImageBackground(
        child: Column(
          children: [
            // Header with close button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText(
                    'Messages',
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: 18,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.black),
                  ),
                ],
              ),
            ),
            // Chat list
            const Expanded(child: ChatsTab()),
          ],
        ),
      ),
    );
  }
}

class _JoinChessRoomCodeDialog extends StatefulWidget {
  const _JoinChessRoomCodeDialog({
    required this.initialCode,
    required this.onJoinWithCode,
  });

  final String initialCode;
  final ValueChanged<String> onJoinWithCode;

  @override
  State<_JoinChessRoomCodeDialog> createState() =>
      _JoinChessRoomCodeDialogState();
}

class _JoinChessRoomCodeDialogState extends State<_JoinChessRoomCodeDialog> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Text('♟', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text(
            'Join Chess Game',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Paste the chess room code from the host (shown on their '
              'waiting screen after Chess). Replace the prefilled Voice '
              'room code if the host sends a different chess id.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              autofocus: true,
              textCapitalization: TextCapitalization.none,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'Chess room id (e.g. mg1kma)',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7C3AED),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            final code = _codeController.text.trim();
            if (code.isEmpty) return;
            Navigator.of(context).pop();
            widget.onJoinWithCode(code);
          },
          child: const Text('Join', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

class _JoinLudoRoomCodeDialog extends StatefulWidget {
  const _JoinLudoRoomCodeDialog({required this.onJoinWithCode});

  final Future<void> Function(String) onJoinWithCode;

  @override
  State<_JoinLudoRoomCodeDialog> createState() =>
      _JoinLudoRoomCodeDialogState();
}

class _JoinLudoRoomCodeDialogState extends State<_JoinLudoRoomCodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Join Ludo Game'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Room code (from chat or host)',
        ),
        textCapitalization: TextCapitalization.characters,
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            final raw = _controller.text.trim();
            if (raw.length < 4 || raw.length > 16) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enter a valid room code (4–16 characters).'),
                ),
              );
              return;
            }
            Navigator.of(context).pop();
            await widget.onJoinWithCode(raw);
          },
          child: const Text('Join'),
        ),
      ],
    );
  }
}
