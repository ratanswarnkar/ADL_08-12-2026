import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/game/components/dead_piece.dart';
import 'package:grandMastii/features/game/components/square.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/features/game/helper/chess_voice_room_join_helper.dart';
import 'package:grandMastii/features/game/helper/ludo_voice_room_helper.dart';
import 'package:grandMastii/features/game/ludo_game/helper/ludo_wallet_guard.dart';
import 'package:grandMastii/features/game/services/game_services.dart';
import 'package:grandMastii/features/game/view/chess_room_joined_parser.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_ids.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_profile_anchor.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_ui.dart';
import 'package:grandMastii/features/game/view/game_screen.dart'
    show WinnerPopup;
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/models/room_state.dart'
    as RoomModels;
import 'package:grandMastii/features/voice_party/models/voice_party_participant.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/features/applied_effect/providers/applied_effect_provider.dart';
import 'package:grandMastii/features/auth/models/applied_effect.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_minimize_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/features/voice_party/view/exit_confirm_overlay.dart';
import 'package:grandMastii/features/voice_party/view/pk_invite_dialog.dart';
import 'package:grandMastii/features/voice_party/view/view_room_participants_profile.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as provider_pkg;
import '../../bottom_navigation/controller/bottom_nav_controller.dart';
import '../../game/ludo_game/constant/model/player.dart';
import '../../game/ludo_game/online/provider/online_game_provider.dart';
import '../../game/ludo_game/online/service/socket_service.dart';
import '../../game/ludo_game/constant/enum/enum.dart';
import '../../game/ludo_game/online/ui/ludo_board_design/online_ludo_board.dart';
import '../../game/ludo_game/online/ui/widget/inline_ludo_session_panel.dart';
import '../models/pk_state.dart';
import '../services/room_theme_service.dart';
import '../widgets/admin_seat_options_sheet.dart';
import '../widgets/full_screen_gift_animation.dart';
import '../widgets/lucky_gift_throw_overlay.dart';
import '../widgets/lucky_glow_overlay.dart';
import '../widgets/comment_section.dart';
import '../widgets/level_one_user_placement.dart';
import '../widgets/mini_audio_player_bar.dart';
import '../widgets/participant_count_widget.dart';
import '../widgets/pk_battle_section.dart';
import '../widgets/gift_sheet.dart';
import '../../room_gifts/models/room_gift.dart';
// import '../../room_gifts/providers/room_gift_provider.dart'; // unused - GiftCalcBanner commented
import '../widgets/room_actions_user.dart';
import '../widgets/room_action_popup_sheet.dart';
import '../widgets/synchronized_video_player.dart';
import '../widgets/top_room_info.dart';
import '../widgets/entry_effect_video_overlay.dart';
import '../widgets/user_join_animation.dart';

/// Label for minimized PK view based on [PkStatus].
String _pkStatusLabel(PkStatus status) {
  switch (status) {
    case PkStatus.invited:
      return 'PK Invite';
    case PkStatus.started:
      return 'PK Battle';
    case PkStatus.ended:
      return 'PK Ended';
    case PkStatus.none:
      return 'PK';
  }
}

class VoicePartyScreen extends ConsumerStatefulWidget {
  const VoicePartyScreen({super.key, this.roomId, this.roomCode});

  final int? roomId;
  final String? roomCode;

  @override
  ConsumerState<VoicePartyScreen> createState() => _VoicePartyScreenState();
}

class _VoicePartyScreenState extends ConsumerState<VoicePartyScreen> {
  ProviderSubscription<VoicePartyCallState>? _callStateSubscription;
  ProviderSubscription<RoomMinimizeState>? _roomStateSubscription;
  ProviderSubscription<RoomSocketState>? _roomSocketSubscription;
  RoomMinimizeState _lastRoomState = const RoomMinimizeState();
  late VoicePartyCallController _callController;
  late RoomSocketController _roomSocketController;
  late AudioSharingNotifier _audioSharingNotifier;
  late RoomMinimizeController _roomMinimizeController;
  bool _hasJoinedRoom = false;
  bool _roomEndedDialogShown = false;
  bool _micRequestDialogShown = false;
  bool _kickedDialogShown = false;
  bool _blockedDialogShown = false;
  bool _showJoinAnimation = false;
  UserJoinAnimationData? _joinAnimationData;
  int _joinAnimationKey =
      0; // Unique key so each join gets fresh animation widget
  int? _lastJoinEffectUserId;
  DateTime? _lastJoinEffectAt;
  Timer? _joinBannerHideTimer;
  String? _entryEffectUrl;
  int _entryEffectKey = 0;
  final Set<int> _joinEffectResolvingUserIds = {};
  String? _inlineChessSyncKey;
  String? _inlineLudoSyncKey; // Ludo sync control ke liye
  bool _inlineChessWinnerPopupShown = false;
  bool _voicePartyChessGameOverListenerAttached = false;

  /// Guards LiveKit/audio setup so we only connect once after a successful join.
  bool _postJoinSetupDone = false;

  // Track delayed operations to cancel them on dispose
  final List<Timer> _activeTimers = [];

  // Combo tap accumulation - jitni bar tap utni bar add, ek saath bhejo
  int _accumulatedComboCount = 0;
  Timer? _comboDebounceTimer;
  static const _comboDebounceDuration = Duration(milliseconds: 1500);
  bool _isComboSending = false;

  get _logger => null;

  @override
  void dispose() {
    _comboDebounceTimer?.cancel();
    _comboDebounceTimer = null;
    _joinBannerHideTimer?.cancel();
    _joinBannerHideTimer = null;
    // Cancel all active timers to prevent memory leaks
    for (final timer in _activeTimers) {
      timer.cancel();
    }
    _activeTimers.clear();

    // Close all subscriptions
    _callStateSubscription?.close();
    _callStateSubscription = null;
    _roomStateSubscription?.close();
    _roomStateSubscription = null;
    _roomSocketSubscription?.close();
    _roomSocketSubscription = null;

    try {
      final gameCon = provider_pkg.Provider.of<GameController>(
        context,
        listen: false,
      );
      if (gameCon.onWinnerDetected == _handleInlineChessGameOver) {
        gameCon.onWinnerDetected = null;
      }
    } catch (_) {}
    _detachVoicePartyChessGameOverListener();

    // Minimized / restoring: keep socket/LiveKit for restore.
    // Exited: overlay already started teardown — avoid duplicate leave.
    // Important: restore uses [RoomState.restoring] (not active) so dispose of
    // a still-mounted screen does not leave+rejoin when opening the pill.
    final keepSession =
        _lastRoomState.state == RoomState.minimized ||
        _lastRoomState.state == RoomState.restoring ||
        _lastRoomState.state == RoomState.exited;
    if (!keepSession && _hasJoinedRoom) {
      // Screen removed by navigation (go(), deep link, notification, ...)
      // while still in the room: keep the session alive and show the
      // floating pill. Only an explicit Leave/Exit ends the session.
      final minimizeController = _roomMinimizeController;
      Future.microtask(minimizeController.minimizeIfActive);
    } else if (!keepSession) {
      // Join never completed: clean up the half-open session.
      Future.microtask(() async {
        await _callController.leaveRoom();
        _audioSharingNotifier.stopAndDisposeAudio();
      });
    } else if (_lastRoomState.state == RoomState.minimized ||
        _lastRoomState.state == RoomState.restoring) {
      // Capture watch position before YoutubePlayer unmounts fully from
      // restore — otherwise remount reloads join-time current_times.
      // _audioSharingNotifier.snapshotPlaybackForRestore();
    }
    // When minimized/restoring: do NOT stop audio so playback continues on reopen

    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _callController = ref.read(voicePartyCallProvider.notifier);
    _roomSocketController = ref.read(roomSocketProvider.notifier);
    _audioSharingNotifier = ref.read(audioSharingProvider.notifier);
    _roomMinimizeController = ref.read(roomMinimizeProvider.notifier);

    // Set room as active when screen is shown
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Capture before setActive() clears RoomState.restoring.
      final wasRestoring =
          ref.read(roomMinimizeProvider).state == RoomState.restoring;
      ref.read(roomMinimizeProvider.notifier).setActive();
      _startRoomStateListener();
      _registerCallStateListener();
      _registerRoomSocketListener();
      _registerMicRequestListener();
      _registerJoinAnimationListener();

      await _attemptInitialRoomJoin(wasRestoring: wasRestoring);
    });
  }

  Future<void> _attemptInitialRoomJoin({bool wasRestoring = false}) async {
    // Another join may be finishing (e.g. navigation race) — wait briefly
    for (var i = 0; i < 80 && mounted; i++) {
      if (!ref.read(roomSocketProvider).isJoining) break;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return;

    var currentRoomState = ref.read(roomSocketProvider);
    final targetRoomId = widget.roomId;
    final targetRoomCode = widget.roomCode;

    final matchesTarget =
        (targetRoomId != null &&
            currentRoomState.currentRoomId == targetRoomId) ||
        (targetRoomCode != null &&
            targetRoomCode.isNotEmpty &&
            currentRoomState.roomState.room?.roomCode == targetRoomCode);

    // Already in a room: reopen from minimized pill must not leave+rejoin.
    if (currentRoomState.isJoined &&
        currentRoomState.roomState.room != null &&
        (matchesTarget || wasRestoring)) {
      _completePostJoinSetup(
        runJoinAnimation: !wasRestoring,
        force: true,
        announceJoin: false,
        preserveMedia: wasRestoring || matchesTarget,
      );
      return;
    }

    _postJoinSetupDone = false;

    if (currentRoomState.isJoined) {
      await ref.read(roomSocketProvider.notifier).leaveRoom();
      await ref.read(voicePartyCallProvider.notifier).leaveRoom();
    }

    currentRoomState = ref.read(roomSocketProvider);
    if (currentRoomState.isJoining) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
    }

    if (widget.roomCode != null && widget.roomCode!.isNotEmpty) {
      await _joinRoomByCode(widget.roomCode!);
    } else if (widget.roomId != null && widget.roomId! > 0) {
      await _joinRoomByRoomId(widget.roomId!);
    } else {
      await _joinRandomRoom();
    }
  }

  /// One-shot LiveKit + audio sync after socket room is ready (idempotent).
  void _completePostJoinSetup({
    required bool runJoinAnimation,
    bool force = false,
    bool announceJoin = true,
    bool preserveMedia = false,
  }) {
    if (!mounted) return;
    if (!force && _postJoinSetupDone) return;
    final rs = ref.read(roomSocketProvider);
    if (!rs.roomState.isJoined || rs.roomState.room == null) return;

    _postJoinSetupDone = true;
    _hasJoinedRoom = true;

    if (runJoinAnimation) {
      _showOurJoinAnimation();
    }
    ref
        .read(audioSharingProvider.notifier)
        .syncInitialState(
          rs.currentRoomId,
          rs.roomState.room?.hostId,
          rs.currentUserId,
          roomType: rs.roomState.room?.roomType,
          isMediaAdmin: rs.roomState.canCurrentUserControlMedia(),
          preservePlayback: preserveMedia,
        );
    _connectToLiveKit(announceJoin: announceJoin);
    _ensureVoicePartyChessGameOverListener();
    _clearInlineChessIfNeeded(rs);
    _clearInlineLudoIfNeeded(rs);
    _syncInlineChessSession(rs);
    _syncInlineLudoSession(rs);
  }

  void _ensureVoicePartyChessGameOverListener() {
    if (_voicePartyChessGameOverListenerAttached) return;
    _voicePartyChessGameOverListenerAttached = true;
    ApiClient.instance.onChessGameOver(
      _onVoicePartyChessGameOverPacket,
      replaceExisting: false,
    );
    ApiClient.instance.onChessOpponentLeft(
      _onVoicePartyChessOpponentLeftPacket,
      replaceExisting: false,
    );
  }

  void _detachVoicePartyChessGameOverListener() {
    if (!_voicePartyChessGameOverListenerAttached) return;
    _voicePartyChessGameOverListenerAttached = false;
    ApiClient.instance.offChessGameOver();
    ApiClient.instance.offChessOpponentLeft();
  }

  void _onVoicePartyChessGameOverPacket(dynamic data) {
    if (!mounted || data is! Map) return;
    debugPrint('♟ VoiceParty received chess_game_over: $data');

    final m = Map<String, dynamic>.from(data);
    final winnerId = (m['winnerId'] ?? m['winner_id'] ?? '').toString().trim();
    final loserId = (m['loserId'] ?? m['loser_id'] ?? '').toString().trim();
    if (winnerId.isEmpty || loserId.isEmpty) return;

    final gameCon = provider_pkg.Provider.of<GameController>(
      context,
      listen: false,
    );
    gameCon.applySocketGameOverFromEvent(m);

    var winnerName = 'Opponent';
    final pd = gameCon.liveGameData?['playerData'];
    if (pd is List) {
      for (final e in pd) {
        if (e is! Map) continue;
        if (e['userId']?.toString().trim() == winnerId) {
          winnerName =
              e['name']?.toString() ?? e['userName']?.toString() ?? winnerName;
          break;
        }
      }
    }
    _handleInlineChessGameOver(winnerId, loserId, winnerName);
  }

  void _onVoicePartyChessOpponentLeftPacket(dynamic data) {
    if (!mounted || data is! Map) return;
    debugPrint('♟ VoiceParty received opponentLeft: $data');

    final roomState = ref.read(roomSocketProvider);
    final myId = roomState.currentUserId?.toString().trim() ?? '';
    if (myId.isEmpty || _inlineChessWinnerPopupShown) return;

    final gameCon = provider_pkg.Provider.of<GameController>(
      context,
      listen: false,
    );
    if (!gameCon.isSocketOnline && _inlineChessSyncKey == null) return;

    final opponentId = resolveChessOpponentUserId(
      roomState: roomState,
      gameController: gameCon,
      myUserId: myId,
    );
    if (opponentId == null) return;

    _handleInlineChessGameOver(myId, opponentId, 'Opponent');
  }

  void _handleOpponentLeftDuringInlineChess(RoomSocketState roomSocketState) {
    if (_inlineChessWinnerPopupShown) return;
    final myId = roomSocketState.currentUserId?.toString().trim() ?? '';
    if (myId.isEmpty) return;

    final gameCon = provider_pkg.Provider.of<GameController>(
      context,
      listen: false,
    );
    final opponentId = resolveChessOpponentUserId(
      roomState: roomSocketState,
      gameController: gameCon,
      myUserId: myId,
    );
    if (opponentId == null) return;

    _handleInlineChessGameOver(myId, opponentId, 'Opponent');
  }

  Future<void> _showOurJoinAnimation() async {
    if (!mounted) return;
    final roomSocketState = ref.read(roomSocketProvider);
    final currentUserId = roomSocketState.currentUserId;
    final roomState = roomSocketState.roomState;
    final currentMember = roomState.getCurrentUserMember();

    // VIP: await fresh localUser (handles "just purchased VIP" case), then memberVipLevels, then profile API fallback
    int vipLevelId = roomSocketState.memberVipLevels[currentUserId] ?? 0;
    if (vipLevelId == 0) {
      try {
        final localUser = await ref.read(localUserProvider.future);
        vipLevelId = localUser?.vipLevelId ?? 0;
      } catch (_) {}
    }
    if (vipLevelId == 0 && currentUserId != null) {
      try {
        final profile = await ref.read(
          visitedUserProfileProvider(currentUserId).future,
        );
        vipLevelId = profile?.vipLevelId ?? 0;
      } catch (_) {}
    }

    final localUser = ref.read(localUserProvider).value;
    final entryEffectUrl = await _resolveEntryEffectUrl(
      userId: currentUserId,
      eventData: null,
      isSelf: true,
    );
    final joinData = UserJoinAnimationData(
      userId: currentUserId ?? 0,
      name: localUser?.name ?? currentMember?.name ?? 'You',
      avatarUrl: localUser?.avatarUrl ?? currentMember?.avatarUrl,
      vipLevelId: vipLevelId,
      entryEffectUrl: entryEffectUrl,
    );
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _displayJoinAnimation(joinData);
    });
  }

  /// Shows join banner + entry effect. Dedupes if both local setup and
  /// roomnewuser:join fire for the same user.
  void _displayJoinAnimation(UserJoinAnimationData data) {
    final now = DateTime.now();
    final isSelf =
        data.userId != 0 &&
        data.userId == ref.read(roomSocketProvider).currentUserId;
    // Self: local setup + socket echo can arrive seconds apart.
    // Others: only collapse duplicate emits so quick re-joins still animate.
    final dedupeWindow = isSelf
        ? const Duration(seconds: 5)
        : const Duration(milliseconds: 1500);
    if (data.userId != 0 &&
        _lastJoinEffectUserId == data.userId &&
        _lastJoinEffectAt != null &&
        now.difference(_lastJoinEffectAt!) < dedupeWindow) {
      return;
    }
    _lastJoinEffectUserId = data.userId;
    _lastJoinEffectAt = now;

    final effectUrl = data.entryEffectUrl?.trim() ?? '';
    setState(() {
      _joinAnimationData = data;
      _showJoinAnimation = true;
      _joinAnimationKey++;
      _entryEffectUrl = effectUrl.isNotEmpty ? effectUrl : null;
      if (effectUrl.isNotEmpty) _entryEffectKey++;
    });

    // Previous join's timer must not hide this banner early.
    _joinBannerHideTimer?.cancel();
    _joinBannerHideTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() {
          _showJoinAnimation = false;
          _joinAnimationData = null;
        });
      }
    });
  }

  void _onEntryEffectDone(int key) {
    if (!mounted || key != _entryEffectKey) return;
    setState(() => _entryEffectUrl = null);
  }

  void _clearInlineLudoIfNeeded(RoomSocketState roomSocketState) {
    final gameData = roomSocketState.roomGameData;
    if (isVoiceRoomLudoGame(gameData)) return;

    if (_inlineLudoSyncKey == null) return;

    final ludoGame = provider_pkg.Provider.of<OnlineGameProvider>(
      context,
      listen: false,
    );

    ludoGame.leaveRoomForVoicePartyExit(
      roomSocketState.currentUserId?.toString(),
      roomCodeOverride: _inlineLudoSyncKey,
    );
    final currentUserId = roomSocketState.currentUserId;
    if (currentUserId != null && currentUserId > 0) {
      Future.microtask(() => _refreshCurrentUserWallet(currentUserId));
    }
    _inlineLudoSyncKey = null;
    if (mounted) setState(() {});
  }

  void _syncInlineLudoSession(RoomSocketState roomSocketState) {
    _clearInlineLudoIfNeeded(roomSocketState);

    final gameData = roomSocketState.roomGameData;
    if (gameData == null || gameData.isEmpty) return;

    final gType = (gameData['type'] ?? gameData['gameType'] ?? '')
        .toString()
        .toLowerCase();
    if (gType != 'ludo') return;

    final roomCode =
        (gameData['roomCode'] ??
                gameData['roomId'] ??
                gameData['ludo_room_id'] ??
                '')
            .toString()
            .trim();
    if (roomCode.isEmpty) return;

    final game = provider_pkg.Provider.of<OnlineGameProvider>(
      context,
      listen: false,
    );
    final alreadyInSession =
        game.roomCode == roomCode && game.state != OnlineProviderState.idle;
    if (alreadyInSession) {
      if (_inlineLudoSyncKey != roomCode) {
        _inlineLudoSyncKey = roomCode;
        if (mounted) setState(() {});
      }
      return;
    }

    // Spectators must tap Join. Only host / already-joined users auto-connect.
    if (!_isCurrentUserInVoiceLudo(roomSocketState, gameData)) return;

    if (roomCode == _inlineLudoSyncKey) return;

    final myId = roomSocketState.currentUserId.toString();
    debugPrint('🎲 Ludo Sync: Found Room Code $roomCode for User $myId');

    Future.microtask(() async {
      if (!mounted) return;
      if (_inlineLudoSyncKey == roomCode) return;

      final uid = roomSocketState.currentUserId;
      final betAmount = LudoWalletGuard.betAmountFromMap(
        Map<String, dynamic>.from(gameData),
      );
      if (uid != null && betAmount > 0) {
        final block = await LudoWalletGuard.blockReasonIfCannotAfford(
          userId: uid,
          betAmount: betAmount,
        );
        if (block != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(block),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
      }

      if (!mounted) return;
      final ludoGame = provider_pkg.Provider.of<OnlineGameProvider>(
        context,
        listen: false,
      );

      await ludoGame.init();
      if (!mounted) return;

      if (ludoGame.roomCode != roomCode ||
          ludoGame.state == OnlineProviderState.idle) {
        ludoGame.joinRoom(roomCode: roomCode, playerId: myId);
        if (uid != null) {
          await _refreshCurrentUserWallet(uid);
        }
      }

      _inlineLudoSyncKey = roomCode;
      if (mounted) setState(() {});

      if (gameData['players'] != null) {
        ludoGame.applyFullStateSync(gameData);
      }
    });
  }

  bool _isCurrentUserLudoHost(
    RoomSocketState roomSocketState,
    Map<String, dynamic> gameData,
  ) {
    final uid = roomSocketState.currentUserId;
    if (uid == null) return false;
    final hostRaw = gameData['hostId'] ?? gameData['host_id'];
    final hostId = int.tryParse(hostRaw?.toString() ?? '');
    return hostId != null && hostId == uid;
  }

  bool _isCurrentUserInVoiceLudo(
    RoomSocketState roomSocketState,
    Map<String, dynamic> gameData,
  ) {
    final uid = roomSocketState.currentUserId;
    if (uid == null) return false;
    if (_isCurrentUserLudoHost(roomSocketState, gameData)) return true;
    return roomSocketState.roomGameUserIds.contains(uid);
  }

  Future<void> _refreshCurrentUserWallet(int userId) async {
    try {
      await ref.read(walletControllerProvider.notifier).bootstrap(
            userId,
            forceRefresh: true,
          );
      ref.invalidate(localUserProvider);
      await ref.read(localUserProvider.future);
    } catch (_) {
      // Ignore profile wallet refresh failure so Ludo flow remains stable.
    }
  }

  Future<void> _joinRoomByCode(String roomCode) async {
    try {
      final success = await _roomSocketController.joinRoomByCode(
        roomCode,
        context: context,
        shouldCheckPassword: false,
      );

      if (success && mounted) {
        _completePostJoinSetup(runJoinAnimation: true);
      } else {
        // If join by code fails, show informative message
        final errorMessage = ref.read(roomSocketProvider).errorMessage;
        if (mounted) {
          context.showIOSInfoDialog(
            title: 'Oops!',
            message:
                errorMessage ??
                'Unable to join the room. Please check the room code and try again.',
            confirmText: 'Ok',
            onConfirm: () {
              context.pop();
            },
          );
        }
      }
    } on RoomJoinException catch (e) {
      // Handle "No active room available" error
      if (e.isNoRoomAvailable && mounted) {
        context.showIOSInfoDialog(
          title: 'Oops!',
          message:
              'Their is no active party room found at a moment please try again later.',
          confirmText: 'Ok',
          onConfirm: () {
            context.pop();
          },
        );
      }
    } catch (e) {
      // Handle other errors
      if (mounted) {
        showErrorMessage(context, 'Error: ${e.toString()}');
      }
    }
  }

  Future<void> _joinRoomByRoomId(int roomId) async {
    try {
      final success = await _roomSocketController.joinRoomByRoomId(
        roomId,
        context: context,
        shouldCheckPassword: false,
      );

      if (success && mounted) {
        _completePostJoinSetup(runJoinAnimation: true);
      } else {
        final errorMessage = ref.read(roomSocketProvider).errorMessage;
        if (mounted) {
          context.showIOSInfoDialog(
            title: 'Oops!',
            message:
                errorMessage ??
                'Unable to join the room. Please try again.',
            confirmText: 'Ok',
            onConfirm: () {
              context.pop();
            },
          );
        }
      }
    } on RoomJoinException catch (e) {
      if (e.isNoRoomAvailable && mounted) {
        context.showIOSInfoDialog(
          title: 'Oops!',
          message:
              'Their is no active party room found at a moment please try again later.',
          confirmText: 'Ok',
          onConfirm: () {
            context.pop();
          },
        );
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Error: ${e.toString()}');
      }
    }
  }

  void _handleInlineChessGameOver(
    String winnerId,
    String loserId,
    String winnerName,
  ) {
    if (!mounted || _inlineChessWinnerPopupShown) return;

    final myId =
        ref.read(roomSocketProvider).currentUserId?.toString().trim() ?? '';
    if (myId.isEmpty) return;
    if (myId != winnerId && myId != loserId) return;

    _inlineChessWinnerPopupShown = true;
    final isWinner = myId == winnerId;
    final popupTitle = isWinner ? '🏆 You Won!' : '😔 Game Over';
    final popupMessage = isWinner
        ? 'Your opponent left the room. You win!'
        : '$winnerName won — opponent left the room.';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => WinnerPopup(
        winnerName: winnerName,
        isWinner: isWinner,
        popupTitle: popupTitle,
        popupMessage: popupMessage,
      ),
    ).then((_) async {
      if (!mounted) return;
      final gameCon = provider_pkg.Provider.of<GameController>(
        context,
        listen: false,
      );
      gameCon.clearSocketChessSession(keepGameOverListener: false);
      await clearVoiceRoomChessSession(
        ref: ref,
        gameController: gameCon,
        emitChessLeave: false,
      );
      _inlineChessSyncKey = null;
      _inlineChessWinnerPopupShown = false;
      if (mounted) setState(() {});
    });
  }

  void _clearInlineChessIfNeeded(RoomSocketState roomSocketState) {
    final gameData = roomSocketState.roomGameData;
    if (isVoiceRoomChessGame(gameData)) return;

    final gameCon = provider_pkg.Provider.of<GameController>(
      context,
      listen: false,
    );
    if (_inlineChessWinnerPopupShown) return;

    final pendingWinner = (gameCon.liveGameData?['winnerId']?.toString() ?? '')
        .trim();
    final pendingLoser = (gameCon.liveGameData?['loserId']?.toString() ?? '')
        .trim();
    if (pendingWinner.isNotEmpty && pendingLoser.isNotEmpty) return;

    final hadLocalChess =
        _inlineChessSyncKey != null ||
        gameCon.isSocketOnline ||
        (gameCon.liveGameData ?? const {}).isNotEmpty;
    if (!hadLocalChess) return;

    // game_data cleared while inline chess was active — opponent left the room.
    // Handle forfeit locally; keep chess_game_over listener for server event.
    if (_inlineChessSyncKey != null && gameCon.isSocketOnline) {
      _handleOpponentLeftDuringInlineChess(roomSocketState);
      return;
    }

    gameCon.clearSocketChessSession(keepGameOverListener: true);
    _inlineChessSyncKey = null;
    if (mounted) setState(() {});
  }

  void _syncInlineChessSession(RoomSocketState roomSocketState) {
    _clearInlineChessIfNeeded(roomSocketState);

    final gameData = roomSocketState.roomGameData;
    if (gameData == null || gameData.isEmpty) return;
    if (!isVoiceRoomChessGame(gameData)) return;
    final roomCode = (gameData['chessRoomId'] ?? gameData['roomId'] ?? '')
        .toString()
        .trim();
    if (roomCode.isEmpty) return;

    final me =
        roomSocketState.currentUserId?.toString() ??
        gameData['myUserId']?.toString() ??
        '';
    if (me.isEmpty) return;

    final playersRaw = gameData['players'];
    final players = playersRaw is List
        ? playersRaw
              .whereType<Map>()
              .map(
                (e) => normalizeChessPlayerMap(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : <Map<String, dynamic>>[];
    final normalizedPlayers = <Map<String, dynamic>>[...players];

    final activeMembers = [...roomSocketState.roomState.members]
      ..removeWhere((m) => m.leftAt != null || m.isKicked || m.isBanned)
      ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    for (final member in activeMembers) {
      final exists = normalizedPlayers.any(
        (p) => p['userId']?.toString() == member.userId.toString(),
      );
      if (!exists) {
        normalizedPlayers.add(
          normalizeChessPlayerMap({
            'userId': member.userId.toString(),
            'name': member.name.isNotEmpty ? member.name : 'User',
            'avatar_url': member.avatarUrl,
            'isWhite': normalizedPlayers.isEmpty ? true : false,
          }),
        );
      }
    }

    if (normalizedPlayers.isEmpty) {
      normalizedPlayers.add({'userId': me, 'name': 'You', 'isWhite': true});
    }
    if (normalizedPlayers.length == 1) {
      normalizedPlayers.add({
        'userId': 'opponent_waiting_1',
        'name': 'Waiting',
        'isWhite': false,
      });
    }
    if (normalizedPlayers.length > 2) {
      final self = normalizedPlayers.firstWhere(
        (p) => p['userId']?.toString() == me,
        orElse: () => <String, dynamic>{
          'userId': me,
          'name': 'You',
          'isWhite': true,
        },
      );
      final firstOpponent = normalizedPlayers.firstWhere(
        (p) => p['userId']?.toString() != me,
        orElse: () => <String, dynamic>{
          'userId': 'opponent_waiting_1',
          'name': 'Waiting',
          'isWhite': false,
        },
      );
      normalizedPlayers
        ..clear()
        ..add(self)
        ..add(firstOpponent);
    }
    final syncKey =
        '$roomCode|${normalizedPlayers.map((e) => e['userId']).join(',')}';
    if (syncKey == _inlineChessSyncKey) return;

    final turnPlayerId = gameData['turnPlayerId']?.toString();
    final iw = gameData['isWhiteTurn'];
    final initialIsWhiteTurn = iw is bool ? iw : (iw is num ? iw != 0 : true);

    final gameCon = provider_pkg.Provider.of<GameController>(
      context,
      listen: false,
    );
    gameCon.configureSocketOnlineSession(
      roomId: roomCode,
      myUserId: me,
      players: normalizedPlayers,
      iCreatedLobby: false,
      initialIsWhiteTurn: initialIsWhiteTurn,
      initialTurnPlayerId: turnPlayerId,
    );
    gameCon.initializeBoard(context);
    final boardRaw = gameData['board'];
    if (boardRaw is List) {
      gameCon.applySocketAuthoritativeBoardGrid(boardRaw);
    }
    gameCon.onWinnerDetected = _handleInlineChessGameOver;
    unawaited(gameCon.attachSocketChessListeners());
    _inlineChessSyncKey = syncKey;

    final winnerId = gameCon.liveGameData?['winnerId']?.toString() ?? '';
    final loserId = gameCon.liveGameData?['loserId']?.toString() ?? '';
    if (winnerId.isNotEmpty &&
        loserId.isNotEmpty &&
        !_inlineChessWinnerPopupShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        gameCon.onWinnerDetected?.call(winnerId, loserId, 'Opponent');
      });
    }
  }

  bool _canInlineChessEmoji(GameController gameCon) {
    return gameCon.isSocketOnline &&
        (gameCon.gameRoomId?.isNotEmpty ?? false) &&
        gameCon.socketMyUserId.isNotEmpty;
  }

  void _openInlineChessEmojiPicker(
    BuildContext context,
    GameController gameCon,
  ) {
    final gid = gameCon.gameRoomId;
    final me = gameCon.socketMyUserId;
    if (gid == null || gid.isEmpty || me.isEmpty) return;
    final raw = gameCon.liveGameData?['playerData'];
    final list = raw is List
        ? raw.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    showChessGameEmojiPicker(
      context: context,
      gameId: gid,
      myUserId: me,
      playerData: list,
    );
  }

  VoidCallback? _inlineChessEmojiTapFor(
    BuildContext context,
    GameController gameCon,
    String? userId,
  ) {
    if (!_canInlineChessEmoji(gameCon)) return null;
    final id = (userId ?? '').trim();
    if (id.isEmpty || id == gameCon.socketMyUserId) return null;
    return () => _openInlineChessEmojiPicker(context, gameCon);
  }

  Widget _inlineChessPanel(BuildContext context) {
    final gameCon = provider_pkg.Provider.of<GameController>(context);
    final pd = gameCon.liveGameData?['playerData'];
    final players = pd is List
        ? pd.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
    final p1 = players.isNotEmpty
        ? (players.first['name']?.toString() ?? 'Player 1')
        : 'Player 1';
    final p2 = players.length > 1
        ? (players[1]['name']?.toString() ?? 'Player 2')
        : 'Player 2';
    final p1Id = players.isNotEmpty
        ? players.first['userId']?.toString()
        : null;
    final p2Id = players.length > 1 ? players[1]['userId']?.toString() : null;
    final p1Avatar = players.isNotEmpty
        ? _chessAvatarFromPlayer(players.first)
        : null;
    final p2Avatar = players.length > 1
        ? _chessAvatarFromPlayer(players[1])
        : null;
    final currentTurnId = gameCon.liveGameData?['turnPlayerId']?.toString();

    final showEmoji = _canInlineChessEmoji(gameCon);

    return GameEmojiInlineLayer(
      showFab: showEmoji,
      fabTop: 6,
      fabRight: 6,
      onOpenPicker: () => _openInlineChessEmojiPicker(context, gameCon),
      child: Container(
      height: ScreenSize.height * 0.33,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // final sideWidth = 100,
          // final sideWidth = math.min(60.0, constraints.maxWidth * 0.23);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: ScreenSize.width * 0.12,
                child: Column(
                  children: [
                    _inlinePlayerBadge(
                      name: p1,
                      userId: p1Id,
                      avatarUrl: p1Avatar,
                      isTurn: currentTurnId == p1Id,
                      alignRight: false,
                      onEmojiTap: _inlineChessEmojiTapFor(
                        context,
                        gameCon,
                        p1Id,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: _inlineCapturedColumn(
                        label: 'White',
                        pieces: gameCon.whitePiecesTaken,
                        isWhite: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    // padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        // padding: const EdgeInsets.all(25),
                        itemCount: 64,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 8,
                            ),
                        itemBuilder: (context, index) {
                          final row = index ~/ 8;
                          final col = index % 8;
                          final isSelected =
                              gameCon.selectedRow == row &&
                              gameCon.selectedCol == col;
                          final isValidMove = gameCon.validMoves.any(
                            (e) => e[0] == row && e[1] == col,
                          );
                          return Square(
                            isWhitePlayer: true,
                            isWhite: (row + col) % 2 == 0,
                            piece: gameCon.board[row][col],
                            isSelected: isSelected,
                            isValidMove: isValidMove,
                            highlightCheckVictim: gameCon
                                .highlightsSocketCheckVictim(row, col),
                            highlightCheckAttacker: gameCon
                                .highlightsSocketCheckAttacker(row, col),
                            highlightLastMoveFrom: gameCon
                                .highlightsLastMoveFrom(row, col),
                            highlightLastMoveTo: gameCon.highlightsLastMoveTo(
                              row,
                              col,
                            ),
                            onTap: () =>
                                gameCon.setBoardCase(row, col, context),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: ScreenSize.width * 0.12,
                child: Column(
                  children: [
                    _inlinePlayerBadge(
                      name: p2,
                      userId: p2Id,
                      avatarUrl: p2Avatar,
                      isTurn: currentTurnId == p2Id,
                      alignRight: true,
                      onEmojiTap: _inlineChessEmojiTapFor(
                        context,
                        gameCon,
                        p2Id,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: _inlineCapturedColumn(
                        label: 'Black',
                        pieces: gameCon.blackPiecesTaken,
                        isWhite: false,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
    );
  }

  String? _chessAvatarFromPlayer(Map<String, dynamic> player) {
    for (final key in [
      'avatarUrl',
      'avatar_url',
      'avatar',
      'myImage',
      'userImage',
    ]) {
      final value = player[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  Widget _inlinePlayerBadge({
    required String name,
    required String? userId,
    required String? avatarUrl,
    required bool isTurn,
    required bool alignRight,
    VoidCallback? onEmojiTap,
  }) {
    final displayId = (userId ?? '').trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isTurn ? AppColor.primary : Colors.white24,
          width: isTurn ? 1.3 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
          if (displayId.isNotEmpty)
            AppText(
              '#$displayId',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              color: Colors.white60,
              fontSize: 7,
            ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: alignRight
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              if (onEmojiTap != null)
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: InkWell(
                    onTap: onEmojiTap,
                    borderRadius: BorderRadius.circular(6),
                    child: const Icon(
                      Icons.emoji_emotions_outlined,
                      color: AppColor.primary,
                      size: 16,
                    ),
                  ),
                ),
              Align(
                alignment: alignRight
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: _inlinePlayerAvatar(avatarUrl, userId: userId),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inlinePlayerAvatar(String? avatarUrl, {String? userId}) {
    final hasAvatar = avatarUrl != null && avatarUrl.trim().isNotEmpty;
    final avatar = Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white24),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasAvatar
          ? CachedImage(imageUrl: avatarUrl, fit: BoxFit.cover)
          : const Icon(Icons.person, color: Colors.white70, size: 16),
    );
    const avatarSize = 26.0;
    final anchorId = GameEmojiIds.normalize(userId);
    if (anchorId == null) return avatar;
    return GameEmojiProfileAnchor(
      playerId: anchorId,
      size: avatarSize,
      child: avatar,
    );
  }

  Widget _inlineCapturedColumn({
    required String label,
    required List<dynamic> pieces,
    required bool isWhite,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: ListView.builder(
              itemCount: pieces.length,
              itemBuilder: (context, index) {
                final piece = pieces[index];
                return SizedBox(
                  width: 12,
                  height: 12,
                  child: DeadPiece(
                    imagePath: piece.imagePath as String? ?? '',
                    isWhite: isWhite,
                    type: piece.type,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _connectToLiveKit({bool announceJoin = true}) {
    // After joining room socket, also connect to LiveKit for audio
    _callController.enableAutoConnect();
    final roomState = ref.read(roomSocketProvider).roomState;
    // Only connect to LiveKit if we have a valid room from backend
    final roomName = roomState.room?.roomCode;
    if (roomName == null) {
      debugPrint('⚠️ No room code available - Cannot connect to LiveKit');
      return;
    }
    final micPosition = roomState.currentUserPosition;
    _callController.updateSession(
      VoiceCallSessionConfig(roomName: roomName, mode: VoiceCallMode.party),
    );
    _callController.ensureConnected();
    // Aggressively disable mic if mic_position is null (user not on a seat)
    // This applies to all users including host - host must manually take mic
    if (micPosition == null) {
      // Only announce on a real join — not when restoring a minimized room.
      if (announceJoin) {
        final roomSocketController = ref.read(roomSocketProvider.notifier);
        final message = Label.userRoomJoinMessage;
        roomSocketController.sendChatMessage(message);
      }
      // _showMicRequestDialog(
      //   null,
      //   'You are not on a mic seat. grab the mic and start chatting!',
      // ); // Commented out - simplified UI
      debugPrint(
        '🔇 User has no mic_position - Setting up aggressive mic disable',
      );

      // Multiple attempts to ensure mic is disabled
      _disableMicAggressively();
    }
  }

  void _disableMicAggressively() {
    // Attempt 1: Immediate check after a short delay
    final timer1 = Timer(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      final liveKitService = ref.read(liveKitServiceProvider);
      if (liveKitService.isConnected && !liveKitService.isMuted) {
        debugPrint('🔇 Attempt 1: Disabling mic immediately');
        liveKitService.disableMicrophone();
      }
    });
    _activeTimers.add(timer1);

    // Attempt 2: After LiveKit connection settles
    final timer2 = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final liveKitService = ref.read(liveKitServiceProvider);
      final roomState = ref.read(roomSocketProvider).roomState;
      final micPosition = roomState.currentUserPosition;

      if (micPosition == null &&
          liveKitService.isConnected &&
          !liveKitService.isMuted) {
        debugPrint('🔇 Attempt 2: Disabling mic after connection settles');
        liveKitService.disableMicrophone();
      }
    });
    _activeTimers.add(timer2);

    // Attempt 3: Final check after room update
    final timer3 = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      final liveKitService = ref.read(liveKitServiceProvider);
      final roomState = ref.read(roomSocketProvider).roomState;
      final micPosition = roomState.currentUserPosition;

      if (micPosition == null &&
          liveKitService.isConnected &&
          !liveKitService.isMuted) {
        debugPrint('🔇 Attempt 3: Final mic disable check');
        liveKitService.disableMicrophone();
      }
    });
    _activeTimers.add(timer3);
  }

  Future<void> _joinRandomRoom() async {
    try {
      final success = await _roomSocketController.joinRandomRoom();

      if (success && mounted) {
        _completePostJoinSetup(runJoinAnimation: true);
      } else {
        // If random room join fails, show informative message
        final errorMessage = ref.read(roomSocketProvider).errorMessage;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                errorMessage ??
                    'Unable to join a room at the moment. Please try again.',
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () {
                  _joinRandomRoom();
                },
              ),
            ),
          );
        }
      }
    } on RoomJoinException catch (e) {
      // Handle "No active room available" error
      if (e.isNoRoomAvailable && mounted) {
        showErrorMessage(context, 'No available party room available');
        // Show message but don't auto-navigate - let user manually go back
      }
    } catch (e) {
      // Handle other errors
      if (mounted) {
        showErrorMessage(context, 'Error: ${e.toString()}');
      }
    }
  }

  void _registerRoomSocketListener() {
    _roomSocketSubscription ??= ref.listenManual<RoomSocketState>(
      roomSocketProvider,
      (previous, next) {
        if (!mounted) return;

        final wasJoined = previous?.roomState.isJoined ?? false;
        if (!wasJoined &&
            next.roomState.isJoined &&
            next.roomState.room != null &&
            !_postJoinSetupDone) {
          _completePostJoinSetup(runJoinAnimation: true);
        }

        // Check if user was blocked from the room
        if (next.wasBlocked && (previous?.wasBlocked != true)) {
          _showBlockedDialog();
        } else if (next.wasKicked && (previous?.wasKicked != true)) {
          // User has been kicked - show dialog and exit
          _showKickedDialog();
        }
        if (next.roomState.isJoined) {
          _clearInlineChessIfNeeded(next);
          _clearInlineLudoIfNeeded(next);
          _syncInlineChessSession(next);
          _syncInlineLudoSession(next);
        }
        // Check if room status changed to "ended"
        final previousStatus = previous?.roomState.room?.status;
        final currentStatus = next.roomState.room?.status;

        if (currentStatus == 'ended' && previousStatus != 'ended') {
          // Room has been ended - show dialog
          _showRoomEndedDialog();
        }

        // Handle errors
        if (next.hasError && previous?.errorMessage != next.errorMessage) {
          final messenger = ScaffoldMessenger.of(context);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(next.errorMessage ?? 'Room error'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      },
    );
  }

  void _showKickedDialog() {
    if (!mounted || _kickedDialogShown || _blockedDialogShown) return;
    _kickedDialogShown = true;
    context.showIOSInfoDialog(
      isDismissible: false,
      title: 'Kicked out',
      message: 'You have been kicked out by admin. See you next time.',
      confirmText: 'Go to Home',
      onConfirm: () {
        ref.read(roomMinimizeProvider.notifier).exitRoom();
        ref.read(audioSharingProvider.notifier).stopAndDisposeAudio();

        if (mounted) context.pop();
        final router = ref.read(appRouterProvider);
        Future.microtask(() => router.go(RoutePath.home));

        // LiveKit was already force-disconnected on kick detection; leave is idempotent.
        unawaited(
          Future.wait([
            ref.read(roomSocketProvider.notifier).leaveRoom(),
            ref.read(voicePartyCallProvider.notifier).leaveRoom(),
          ]),
        );
      },
    );
  }

  void _showBlockedDialog() {
    if (!mounted || _blockedDialogShown) return;
    _blockedDialogShown = true;
    context.showIOSInfoDialog(
      isDismissible: false,
      title: 'Blocked',
      message:
          'You have been blocked from this room and cannot rejoin until a host or admin unblocks you.',
      confirmText: 'Go to Home',
      onConfirm: () {
        ref.read(roomMinimizeProvider.notifier).exitRoom();
        ref.read(audioSharingProvider.notifier).stopAndDisposeAudio();

        if (mounted) context.pop();
        final router = ref.read(appRouterProvider);
        Future.microtask(() => router.go(RoutePath.home));

        unawaited(
          Future.wait([
            ref.read(roomSocketProvider.notifier).leaveRoom(),
            ref.read(voicePartyCallProvider.notifier).leaveRoom(),
          ]),
        );
      },
    );
  }

  void _showRoomEndedDialog() {
    if (!mounted || _roomEndedDialogShown) return;
    _roomEndedDialogShown = true;
    context.showIOSInfoDialog(
      isDismissible: false,
      title: 'Party over',
      message:
          'The voice party just ended — get ready for an even bigger one next time!',
      confirmText: "Go to Home",
      onConfirm: () async {
        // Room ended: this is a real exit, never minimize to the pill.
        ref.read(roomMinimizeProvider.notifier).exitRoom();
        if (_hasJoinedRoom) {
          await _roomSocketController.leaveRoom();
        }
        await _callController.leaveRoom();

        if (mounted) {
          context.pop(); // Close dialog
          // Navigate to home
          final router = ref.read(appRouterProvider);
          Future.microtask(() {
            router.go(RoutePath.home);
          });
        }
      },
    );
  }

  void _registerCallStateListener() {
    _callStateSubscription ??= ref.listenManual<VoicePartyCallState>(
      voicePartyCallProvider,
      (previous, next) {
        if (!mounted || !next.hasError) return;
        if (previous?.errorMessage == next.errorMessage) return;
        final messenger = ScaffoldMessenger.of(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.errorMessage ?? 'Voice party error'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
    );
  }

  void _registerMicRequestListener() {
    // Listen for mic requests through the socket service
    final socketService = ref.read(roomSocketServiceProvider);
    socketService.onMicRequest((data) {
      if (!mounted || _micRequestDialogShown) return;

      final currentUserId = ref.read(roomSocketProvider).currentUserId;
      final targetUserId = data['target_user_id'] as int?;
      final hostId = data['host_id'] as int?;
      final message = data['message'] as String?;

      // Check if this request is for the current user
      if (currentUserId != null && targetUserId == currentUserId) {
        _micRequestDialogShown = true;
        _showMicRequestDialog(hostId, message);
      }
    });
  }

  void _registerJoinAnimationListener() {
    final socketService = ref.read(roomSocketServiceProvider);

    socketService.onUserJoin((data) async {
      if (!mounted) return;
      final joinUserId = _parseInt(data['userid'] ?? data['user_id']);
      // Duplicate emit while the first one is still resolving — skip extra API calls.
      if (joinUserId != null && !_joinEffectResolvingUserIds.add(joinUserId)) {
        return;
      }
      try {
        await _handleUserJoinEvent(data, joinUserId);
      } finally {
        if (joinUserId != null) _joinEffectResolvingUserIds.remove(joinUserId);
      }
    });
  }

  Future<void> _handleUserJoinEvent(
    Map<String, dynamic> data,
    int? joinUserId,
  ) async {
      if (!mounted) return;
      final roomSocketState = ref.read(roomSocketProvider);
      final currentUserId = roomSocketState.currentUserId;
      final localUser = ref.read(localUserProvider).value;

      final name =
          data['name'] as String? ??
          _getFromMap(data['userdetails'], 'name') as String? ??
          'User';
      final avatarUrl =
          data['avatar_url'] as String? ??
          _getFromMap(data['userdetails'], 'avatar_url') as String?;

      // VIP: event data -> memberVipLevels -> localUser (self) -> profile API fallback
      int vipLevelId =
          _parseInt(data['vip_level_id']) ??
          _parseInt(_getFromMap(data['userdetails'], 'vip_level_id')) ??
          0;
      if (vipLevelId == 0 && joinUserId != null) {
        vipLevelId = roomSocketState.memberVipLevels[joinUserId] ?? 0;
      }
      if (vipLevelId == 0 &&
          joinUserId != null &&
          joinUserId == currentUserId &&
          localUser != null) {
        vipLevelId = localUser.vipLevelId ?? 0;
      }
      if (vipLevelId == 0 && joinUserId != null) {
        try {
          final profile = await ref.read(
            visitedUserProfileProvider(joinUserId).future,
          );
          vipLevelId = profile?.vipLevelId ?? 0;
        } catch (_) {}
      }

      final entryEffectUrl = await _resolveEntryEffectUrl(
        userId: joinUserId,
        eventData: data,
        isSelf: joinUserId != null && joinUserId == currentUserId,
      );

      if (!mounted) return;
      _displayJoinAnimation(
        UserJoinAnimationData(
          userId: joinUserId ?? 0,
          name: name,
          avatarUrl: avatarUrl,
          vipLevelId: vipLevelId,
          entryEffectUrl: entryEffectUrl,
        ),
      );
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  static dynamic _getFromMap(dynamic map, String key) {
    if (map is! Map) return null;
    return map[key];
  }

  /// Resolve applied entry effect media URL without backend join-payload changes.
  /// Same gift lookup as room frames (item_id → store gift.animation).
  ///
  /// Order:
  /// 1) join event applied_effects (if present)
  /// 2) memberAllAppliedEffects from room state
  /// 3) fresh profile API allAppliedEffect (works for everyone; matches effect_type "Entry")
  /// 4) localUser for self
  Future<String?> _resolveEntryEffectUrl({
    required int? userId,
    Map<String, dynamic>? eventData,
    required bool isSelf,
  }) async {
    final helper = ref.read(appliedEffectProvider);

    Future<String?> fromEffects(List<AppliedEffect> effects) async {
      if (effects.isEmpty) return null;
      final url = await helper.getEntryEffectImageFromEffects(effects);
      if (url != null && url.trim().isNotEmpty) return url;
      return null;
    }

    // 1) Join event payload (if backend already sends it)
    final eventUrl = await fromEffects(
      _parseAppliedEffectsFromJoinEvent(eventData),
    );
    if (eventUrl != null) return eventUrl;

    // 2) Room members applied_effects (same source as seat frames)
    if (userId != null) {
      final socketEffects =
          ref.read(roomSocketProvider).memberAllAppliedEffects[userId];
      if (socketEffects != null && socketEffects.isNotEmpty) {
        final url = await fromEffects(socketEffects);
        if (url != null) return url;
      }
    }

    // 3) Profile API — main path for everyone without join-payload changes.
    // Also uses the joiner's purchased_gifts if this device lacks the store gift.
    if (userId != null) {
      try {
        ref.invalidate(visitedUserProfileProvider(userId));
        final requesterId =
            ref.read(roomSocketProvider).currentUserId ??
            ref.read(localUserProvider).value?.id ??
            0;
        final url = await helper.fetchEntryEffectUrlForUser(
          userId,
          requesterId: requesterId,
        );
        if (url != null && url.trim().isNotEmpty) return url;
      } catch (_) {}
    }

    // 4) Self local cache (after Wear)
    if (isSelf) {
      try {
        ref.invalidate(localUserProvider);
        final localUser = await ref.read(localUserProvider.future);
        final url = await helper.getEntryEffectImage(localUser);
        if (url != null && url.trim().isNotEmpty) return url;
      } catch (_) {}
    }

    return null;
  }

  List<AppliedEffect> _parseAppliedEffectsFromJoinEvent(
    Map<String, dynamic>? data,
  ) {
    if (data == null) return const [];
    final raw =
        data['applied_effects'] ??
        data['appliedEffects'] ??
        data['all_applied_effect'] ??
        data['allAppliedEffect'] ??
        _getFromMap(data['userdetails'], 'applied_effects') ??
        _getFromMap(data['userdetails'], 'allAppliedEffect');
    if (raw == null) return const [];
    List<dynamic>? list;
    if (raw is List) {
      list = raw;
    }
    if (list == null || list.isEmpty) return const [];
    final effects = <AppliedEffect>[];
    for (final e in list) {
      if (e is Map<String, dynamic>) {
        try {
          effects.add(AppliedEffect.fromJson(e));
        } catch (_) {}
      } else if (e is Map) {
        try {
          effects.add(AppliedEffect.fromJson(Map<String, dynamic>.from(e)));
        } catch (_) {}
      }
    }
    return effects;
  }

  void _showMicRequestDialog(int? hostId, String? message) {
    if (!mounted) return;

    // Get host name from room members
    final roomSocketState = ref.read(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    String hostName = 'Host';

    if (hostId != null) {
      try {
        final hostMember = roomState.members.firstWhere(
          (m) => m.userId == hostId && m.leftAt == null,
        );
        hostName = hostMember.name;
      } catch (e) {
        // Host not found, use default
      }
    }

    context.showIOSConfirmationDialog(
      title: 'Mic Request',
      message: message ?? '$hostName is requesting you to take the mic',
      confirmText: 'Take Mic',
      cancelText: 'Not now',
      onConfirm: () {
        _micRequestDialogShown = false;
        // Find next available position and sit on it
        final nextPosition = roomState.getNextAvailablePosition();
        if (nextPosition != null) {
          _roomSocketController.sitOnPosition(nextPosition);
        } else {
          showErrorMessage(context, 'No available seats');
        }
        // context.pop();
      },
      onCancel: () {
        _micRequestDialogShown = false;
        context.pop();
      },
    );
  }

  void _startRoomStateListener() {
    _lastRoomState = ref.read(roomMinimizeProvider);
    _roomStateSubscription ??= ref.listenManual<RoomMinimizeState>(
      roomMinimizeProvider,
      (previous, next) {
        _lastRoomState = next;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final callState = ref.watch(voicePartyCallProvider);

    // ... (connection check logic) ...

    return PopScope(
      canPop: false, // System back ko block karein
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final roomSocketState = ref.read(roomSocketProvider);
        final roomGameData = roomSocketState.roomGameData;

        // Check if any inline game (Chess/Ludo) is active
        final hasActiveGame = roomGameData != null && roomGameData.isNotEmpty;

        if (hasActiveGame) {
          // 1. Agar game chal raha hai toh Pop-up dikhao
          final bool? leaveGame = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF1D001C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const AppText(
                "Leave Game?",
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              content: const AppText(
                "Are you sure? Leaving now will end the match and you will lose.",
                color: Colors.white70,
                fontSize: 14,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const AppText("Cancel", color: Colors.grey),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const AppText(
                    "Leave Game",
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );

          // 2. Agar user ne "Leave Game" confirm kiya
          if (leaveGame == true) {
            final gameCon = provider_pkg.Provider.of<GameController>(
              context,
              listen: false,
            );
            final ludoGame = provider_pkg.Provider.of<OnlineGameProvider>(
              context,
              listen: false,
            );

            await handleVoiceRoomChessOnExit(ref: ref, gameController: gameCon);
            await handleVoiceRoomLudoOnExit(ref: ref, ludoGame: ludoGame);

            // Room UI se game board hatao aur seats normal karo
            ref.read(roomSocketProvider.notifier).clearRoomGameStatus();
          }
          return; // Game context mein handle ho gaya, minimize nahi hoga
        }

        // 3. Agar game nahi chal raha, toh direct minimize (Puraana logic)
        ref.read(roomMinimizeProvider.notifier).minimizeRoom();
        context.go(RoutePath.home);
        ref.read(bottomNavControllerProvider.notifier).setIndex(0);
      },
      child: Scaffold(
        // ... rest of your code

        // return PopScope(
        //   canPop: false, // System back ko block karein
        //   onPopInvokedWithResult: (didPop, result) {
        //     if (didPop) return;
        //
        //     // 🔥 LOGIC CHANGE: No dialog here, direct minimize
        //     ref.read(roomMinimizeProvider.notifier).minimizeRoom();
        //
        //     // Home screen par bhej dein aur bottom nav index 0 karein
        //     context.go(RoutePath.home);
        //     ref.read(bottomNavControllerProvider.notifier).setIndex(0);
        //   },
        //   // @override
        //   // Widget build(BuildContext context) {
        //   //   ScreenSize.init(context);
        //   //
        //   //   final callState = ref.watch(voicePartyCallProvider);
        //   //
        //   //   if (!callState.joinAttempted && !callState.isConnecting) {
        //   //     WidgetsBinding.instance.addPostFrameCallback((_) {
        //   //       if (!mounted) return;
        //   //       _callController.ensureConnected();
        //   //     });
        //   //   }
        //   //
        //   //   return PopScope(
        //   //     canPop: false,
        //   //     onPopInvokedWithResult: (didPop, result) async {
        //   //       if (didPop) return;
        //   //
        //   //       final status = await showDialog<bool>(
        //   //         context: context,
        //   //         builder: (_) => ExitRoomConfirmOverlayScreen(),
        //   //       );
        //   //
        //   //       if (status == true) {
        //   //         context.pop(); // allow exit
        //   //       }
        //   //     },
        //   child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent),
        body: Consumer(
          builder: (context, ref, child) {
            final roomSocketState = ref.watch(roomSocketProvider);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _clearInlineChessIfNeeded(roomSocketState);
              _clearInlineLudoIfNeeded(roomSocketState);
              _syncInlineChessSession(roomSocketState);
              _syncInlineLudoSession(roomSocketState);
            });
            final room = roomSocketState.roomState.room;
            final themeId = room?.themeId ?? 1;
            final themeImageUrl = RoomThemeService.getThemeImageUrl(
              ref,
              themeId,
            );
            final isNetworkImage = RoomThemeService.isNetworkUrl(themeImageUrl);

            return SizedBox(
              height: ScreenSize.height,
              width: ScreenSize.width,
              child: Stack(
                alignment: AlignmentGeometry.center,
                children: [
                  Positioned.fill(
                    child: isNetworkImage
                        ? CachedImage(
                            imageUrl: themeImageUrl,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(themeImageUrl, fit: BoxFit.cover),
                  ),

                  SafeArea(
                    top: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Top bar with user info
                        const TopbarRoomInfo(),
                        AppSpacing.sizedBoxSm,

                        Consumer(
                          builder: (context, ref, child) {
                            final roomState = ref.watch(roomSocketProvider);
                            final roomType =
                                roomState.roomState.room?.roomType ?? 1;

                            if (roomType == 3) {
                              // Video room - show video player prominently
                              return Column(
                                children: [
                                  const SynchronizedVideoPlayer(),
                                  AppSpacing.sizedBoxMd,
                                ],
                              );
                            } else {
                              // Audio room - no video player here
                              return const SizedBox.shrink();
                            }
                          },
                        ),
                        // AppSpacing.sizedBoxMd,
                        Builder(
                          builder: (context) {
                            final roomSocketState = ref.watch(
                              roomSocketProvider,
                            );
                            final roomState = roomSocketState.roomState;
                            final gameCon = provider_pkg
                                .Provider.of<GameController>(context);
                            final roomGameData = roomSocketState.roomGameData;
                            final hasInlineChess =
                                isVoiceRoomChessGame(roomGameData) ||
                                (_inlineChessSyncKey != null &&
                                    gameCon.isSocketOnline);
                            final hasInlineLudo =
                                _inlineLudoSyncKey != null &&
                                isVoiceRoomLudoGame(roomGameData);
                            final hasInlineGame =
                                hasInlineChess || hasInlineLudo;

                            // Use room socket participants if available, otherwise fall back to LiveKit
                            final isCharismaOn =
                                roomState.room?.isCharisma ?? false;
                            final chrishmaList = roomSocketState.chrishmaList;
                            final participants = _buildParticipants(
                              roomState: roomState,
                              liveKitParticipants: callState.participants,
                              maxSeats:
                                  roomState.room?.maxUsers ??
                                  callState.participantCapacity,
                              chrishmaList: chrishmaList,
                              isCharismaOn: isCharismaOn,
                            );

                            final maxSeats =
                                roomState.room?.maxUsers ??
                                callState.participantCapacity;

                            final showPkBattle =
                                roomSocketState.pkState.showPkBattle;
                            final shouldUseHorizontalSeats =
                                showPkBattle || hasInlineGame;

                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasInlineGame)
                                  LevelOneUserPlacement(
                                    key: ValueKey(
                                      'seats_${roomState.room?.id ?? 'no_room'}_$maxSeats',
                                    ),
                                    participants: participants,
                                    maxSeats: maxSeats,
                                    scrollHorizontal: true,
                                    compactHorizontal: false,
                                    registerGameEmojiAnchors: true,
                                    onSeatTap: roomState.isJoined
                                        ? (position) => _handleSeatTap(
                                            position,
                                            roomState,
                                          )
                                        : null,
                                    onParticipantTap: (userId) {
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
                                    },
                                  )
                                else
                                  LevelOneUserPlacement(
                                    key: ValueKey(
                                      'seats_${roomState.room?.id ?? 'no_room'}_$maxSeats',
                                    ),
                                    participants: participants,
                                    maxSeats: maxSeats,
                                    scrollHorizontal: shouldUseHorizontalSeats,
                                    compactHorizontal: false,
                                    onSeatTap: roomState.isJoined
                                        ? (position) => _handleSeatTap(
                                            position,
                                            roomState,
                                          )
                                        : null,
                                    onParticipantTap: (userId) {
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
                                    },
                                  ),

                                if (hasInlineGame) ...[
                                  const SizedBox(height: 5),
                                  Builder(
                                    builder: (context) {
                                      final gameData =
                                          roomSocketState.roomGameData;
                                      final gameType =
                                          (gameData?['type'] ?? 'chess')
                                              .toString()
                                              .toLowerCase();

                                      return Container(
                                        // Half screen area define karein
                                        height: gameType == 'ludo'
                                            ? ScreenSize.height * 0.55
                                            : ScreenSize.height * 0.31,
                                        width: ScreenSize.width * 0.95,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.4),
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                          border: Border.all(
                                            color: Colors.white10,
                                          ),
                                        ),
                                        // Switcher
                                        child: gameType == 'ludo'
                                            ? LudoInlinePanel(
                                                onGameExit: () {
                                                  ref
                                                      .read(roomSocketProvider
                                                          .notifier)
                                                      .clearRoomGameStatus();
                                                },
                                              )
                                            : _inlineChessPanel(context),
                                      );
                                    },
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        Container(
                          padding: EdgeInsets.only(left: 20),
                          alignment: AlignmentDirectional.topStart,
                          child: ParticipantCountWidget(),
                        ),
                        Consumer(
                          builder: (context, ref, _) {
                            final roomSocketState = ref.watch(
                              roomSocketProvider,
                            );
                            final pkState = roomSocketState.pkState;
                            final minimized = roomSocketState.pkDialogMinimized;
                            if (!pkState.showPkBattle || minimized) {
                              return const SizedBox.shrink();
                            }
                            return PkBattleSection(
                              pkState: pkState,
                              onMinimize: () => ref
                                  .read(roomSocketProvider.notifier)
                                  .minimizePkDialog(),
                            );
                          },
                        ),
                        AppSpacing.sizedBoxSm,
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(child: CommentSection()),
                              Column(
                                children: [
                                  containerWidget(
                                    Assets.assets.images.room.coinGift.path,
                                    () {
                                      RoomActionPopupSheet.show(
                                        context: context,
                                        imagePath: Assets
                                            .assets
                                            .images
                                            .room
                                            .coinGift
                                            .path,
                                        title: 'Room Coin Gift',
                                      );
                                    },
                                  ),
                                  // AppSpacing.sizedBoxXl,
                                  containerWidget(
                                    Assets.assets.images.room.roketImg.path,
                                    () {
                                      RoomActionPopupSheet.show(
                                        context: context,
                                        imagePath: Assets
                                            .assets
                                            .images
                                            .room
                                            .roketImg
                                            .path,
                                        title: 'Room Coin Gift',
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        AppSpacing.sizedBoxSm,

                        Stack(
                          clipBehavior: Clip.none,
                          children: [RoomActionsUser()],
                        ),
                      ],
                    ),
                  ),

                  const FullScreenGiftAnimation(),
                  const LuckyGiftThrowOverlay(),


                  const LuckyGlowOverlay(),

                  // const CompactGiftBanner(),
                  Consumer(
                    builder: (context, ref, _) {
                      final roomState = ref.watch(roomSocketProvider);
                      final showCombo = roomState.showComboButton;
                      if (!showCombo) return const SizedBox.shrink();

                      return Positioned(
                        left: 0,
                        right: 0,
                        bottom: MediaQuery.of(context).padding.bottom + 72,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // if (comboGift != null && receiverCount > 0)
                            //   _GiftCalcBanner(
                            //     gift: comboGift,
                            //     comboCount: comboType,
                            //     receiverCount: receiverCount,
                            //     costPerGift: costPerGift,
                            //     totalCost: totalCost,
                            //   ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: _ComboButtonWithBorder(
                                  onTap: () => _onComboTapped(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final roomSocketState = ref.watch(roomSocketProvider);
                      final pkState = roomSocketState.pkState;
                      final minimized = roomSocketState.pkDialogMinimized;
                      final showPkDialog =
                          pkState.showInviteDialog ||
                          pkState.status == PkStatus.ended;
                      if (!showPkDialog || minimized) {
                        return const SizedBox.shrink();
                      }
                      return Positioned.fill(
                        child: PkInviteDialog(
                          pkState: pkState,
                          onClose: () => ref
                              .read(roomSocketProvider.notifier)
                              .minimizePkDialog(),
                        ),
                      );
                    },
                  ),
                  // Connection status overlay
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10,
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final roomSocketState = ref.watch(roomSocketProvider);
                        if (roomSocketState.isConnected) {
                          return const SizedBox.shrink();
                        }

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              AppSpacing.sizedBoxSm,
                              AppText(
                                'Reconnecting...',
                                style: TextStyles.caption(context).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final roomSocketState = ref.watch(roomSocketProvider);
                      final pkState = roomSocketState.pkState;
                      final minimized = roomSocketState.pkDialogMinimized;
                      final isPkActive =
                          pkState.showInviteDialog || pkState.showPkBattle;
                      if (!isPkActive || !minimized) {
                        return const SizedBox.shrink();
                      }
                      return Positioned(
                        bottom: ScreenSize.height / 4,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => ref
                              .read(roomSocketProvider.notifier)
                              .expandPkDialog(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xs,
                              horizontal: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              // shape: BoxShape.circle,
                              border: Border(
                                top: BorderSide(color: Color(0xfff5db95)),
                                left: BorderSide(color: Color(0xfff5db95)),
                                bottom: BorderSide(color: Color(0xfff5db95)),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(50),
                                bottomLeft: Radius.circular(50),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: AspectSize.scale(context, 30),
                                  height: AspectSize.scale(context, 30),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.red,
                                        Colors.deepPurpleAccent,
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: AppText(
                                      'PK',
                                      style: TextStyles.viewAllBtn(context)
                                          .copyWith(
                                            color: AppColor.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ),
                                AppSpacing.sizedBoxXs,
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      _pkStatusLabel(pkState.status),
                                      style: TextStyles.caption2(context)
                                          .copyWith(
                                            color: const Color(0xfff5db95),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    if (pkState.secondsLeft != null)
                                      AppText(
                                        formatCountdown(pkState.secondsLeft!),
                                        style: TextStyles.caption2(
                                          context,
                                        ).copyWith(color: AppColor.white),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            // const Icon(
                            //   Icons.shield_outlined,
                            //   color: Color(0xfff5db95),
                            //   size: 28,
                            // ),
                          ),
                          // Container(
                          //   padding: const EdgeInsets.all(10),
                          //   decoration: BoxDecoration(
                          //     color: Colors.black54,
                          //     shape: BoxShape.circle,
                          //     border: Border.all(
                          //       color: const Color(0xfff5db95),
                          //       width: 2,
                          //     ),
                          //     boxShadow: [
                          //       BoxShadow(
                          //         color: Colors.black26,
                          //         blurRadius: 8,
                          //         offset: const Offset(0, 2),
                          //       ),
                          //     ],
                          //   ),
                          //   child: const Icon(
                          //     Icons.shield_outlined,
                          //     color: Color(0xfff5db95),
                          //     size: 28,
                          //   ),
                          // ),
                        ),
                      );
                    },
                  ),

                  Positioned(
                    right: -2,
                    bottom: ScreenSize.height / 6,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final roomState = ref.watch(roomSocketProvider);
                        final roomType =
                            roomState.roomState.room?.roomTopicId ?? 1;

                        if ((roomType == 'music' || roomType == 'chat') &&
                            roomState.roomState.room!.roomType != 3) {
                          // Audio room - show only minimized bar; tap opens full player in bottom sheet
                          return const MiniAudioPlayerBar();
                        } else {
                          // Video room - no audio player at bottom
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10,
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final roomSocketState = ref.watch(roomSocketProvider);
                        if (roomSocketState.isConnected) {
                          return const SizedBox.shrink();
                        }

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              AppSpacing.sizedBoxSm,
                              AppText(
                                'Reconnecting...',
                                style: TextStyles.caption(context).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  if (_entryEffectUrl != null)
                    Builder(
                      builder: (_) {
                        final effectKey = _entryEffectKey;
                        return EntryEffectVideoOverlay(
                          key: ValueKey('entry_effect_$effectKey'),
                          effectUrl: _entryEffectUrl!,
                          onDone: () => _onEntryEffectDone(effectKey),
                        );
                      },
                    ),
                  if (_showJoinAnimation) ...[
                    UserJoinAnimation(
                      key: ValueKey(_joinAnimationKey),
                      joinData: _joinAnimationData,
                    ),
                  ],
                
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget containerWidget(String imagePath, dynamic onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 5, right: 10),
        height: 65,
        width: ScreenSize.width * 0.15,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.black.withValues(alpha: 0.5),
          image: DecorationImage(image: AssetImage(imagePath)),
        ),
      ),
    );
  }

  /// Combo btn tap - each tap = +1 gift, debounce then send accumulated total.
  void _onComboTapped(BuildContext context) {
    if (_isComboSending) return;

    final roomState = ref.read(roomSocketProvider);
    // Combo mode ready only when last gift + receivers are known.
    if (roomState.lastComboGiftId == null ||
        roomState.lastComboReceiverIds == null ||
        roomState.lastComboReceiverIds!.isEmpty) {
      return;
    }

    // Always +1 per tap (never multiply by previous batch size).
    _accumulatedComboCount += 1;

    final currentShown = roomState.comboTapCount ?? 0;
    ref.read(roomSocketProvider.notifier).updateComboBannerDisplay(
          currentShown + 1,
        );

    _comboDebounceTimer?.cancel();
    _comboDebounceTimer = Timer(_comboDebounceDuration, () async {
      if (!mounted) return;
      if (_isComboSending) return;
      final toSend = _accumulatedComboCount;
      _accumulatedComboCount = 0;
      _comboDebounceTimer = null;
      if (toSend < 1) return;

      _isComboSending = true;
      try {
        await handleComboButtonTap(
          context,
          ref,
          closeSheetIfOpen: false,
          effectiveComboCount: toSend,
        );
      } finally {
        if (mounted) _isComboSending = false;
      }
    });
  }

  // void _handleSeatTap(int position, RoomModels.RoomState roomState) {
  //   final currentUserId = roomState.currentUserId;
  //   final isHostOrAdmin = roomState.isCurrentUserHostOrAdmin();
  //   final maxSeats = roomState.room?.maxUsers ?? 10;
  //
  //   // Check if this is a host seat position
  //   final isHostSeat = _isHostSeatPosition(position, maxSeats);
  //
  //   // If this is a host seat and user is not host/admin, prevent access
  //   if (isHostSeat && !isHostOrAdmin) {
  //     showInfoMessage(context, 'Only the host can sit on this special seat.');
  //     return;
  //   }
  //
  //   // Check if seat is occupied
  //   RoomMember? memberOnSeat;
  //   try {
  //     memberOnSeat = roomState.members.firstWhere(
  //       (m) => m.micPosition == position && m.leftAt == null,
  //     );
  //   } catch (e) {
  //     memberOnSeat = null;
  //   }
  //
  //   final isEmptySeat = memberOnSeat == null;
  //
  //   // Direct seat join: tap any empty seat and sit immediately without confirmation.
  //   if (isEmptySeat) {
  //     _roomSocketController.sitOnPosition(position);
  //     return;
  //   }
  //
  //   // If not host/admin and clicking on occupied seat (by someone else), open profile directly
  //   if (!isHostOrAdmin) {
  //     final targetUserId = memberOnSeat.userId;
  //     if (targetUserId != currentUserId) {
  //       showModalBottomSheet(
  //         backgroundColor: Colors.transparent,
  //         isScrollControlled: true,
  //         context: context,
  //         builder: (_) {
  //           return ViewVisitorProfileAndRespectiveActions(
  //             userId: targetUserId,
  //             isFromVoiceParty: true,
  //           );
  //         },
  //       );
  //       return;
  //     }
  //   }
  //
  //   // For hosts or when viewing own seat, show admin seat options sheet
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     isScrollControlled: true,
  //     builder: (_) =>
  //         AdminSeatOptionsSheet(position: position, roomState: roomState),
  //   );
  // }

  void _handleSeatTap(int position, RoomModels.RoomState roomState) {
    final currentUserId = roomState.currentUserId;
    final isHostOrAdmin = roomState.isCurrentUserHostOrAdmin();
    final maxSeats = roomState.room?.maxUsers ?? 10;

    // Check if this is a host seat position
    final isHostSeat = _isHostSeatPosition(position, maxSeats);

    // If this is a host seat and user is not host/admin, prevent access
    if (isHostSeat && !isHostOrAdmin) {
      showInfoMessage(context, 'Only the host can sit on this special seat.');
      return;
    }

    // Check if seat is occupied
    RoomMember? memberOnSeat;
    try {
      memberOnSeat = roomState.members.firstWhere(
        (m) => m.micPosition == position && m.leftAt == null,
      );
    } catch (e) {
      memberOnSeat = null;
    }

    final isEmptySeat = memberOnSeat == null;

    // --- LOGIC UPDATED HERE ---

    if (isEmptySeat) {
      if (isHostOrAdmin) {
        // AGAR ADMIN/HOST HAI: Empty seat par tap karne par management options dikhao (Lock/Sit/etc)
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) =>
              AdminSeatOptionsSheet(position: position, roomState: roomState),
        );
      } else {
        // AGAR NORMAL USER HAI: Empty seat par tap karne par direct baitha do (Seat Change)
        _roomSocketController.sitOnPosition(position);
      }
      return;
    }

    // --- OCCUPIED SEAT LOGIC ---

    // If not host/admin and clicking on occupied seat (by someone else), open profile directly
    if (!isHostOrAdmin) {
      final targetUserId = memberOnSeat.userId;
      if (targetUserId != currentUserId) {
        showModalBottomSheet(
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          context: context,
          builder: (_) {
            return ViewVisitorProfileAndRespectiveActions(
              userId: targetUserId,
              isFromVoiceParty: true,
            );
          },
        );
        return;
      }
    }

    // For hosts managing someone else or when viewing own occupied seat, show options sheet
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          AdminSeatOptionsSheet(position: position, roomState: roomState),
    );
  }

  bool _isHostSeatPosition(int position, int maxSeats) {
    // Always only 1 host seat at position 1 for all configurations
    return position == 1;
  }

  List<VoicePartyParticipant> _buildParticipants({
    required RoomModels.RoomState roomState,
    required List<VoicePartyParticipant> liveKitParticipants,
    required int maxSeats,
    Map<int, String> chrishmaList = const {},
    bool isCharismaOn = false,
  }) {
    if (!roomState.isJoined || roomState.room == null) {
      // Fall back to LiveKit participants if room socket not joined
      return liveKitParticipants;
    }

    final List<VoicePartyParticipant> participants = [];
    // Get all members on seats (both muted and unmuted)
    final membersOnSeats = roomState.getMembersOnSeats();
    final currentUserId = roomState.currentUserId;

    // Create a map of LiveKit participants by user ID for speaking state lookup
    // LiveKit participant ID might be in format "{name}_{userId}" or just userId (string or int)

    final liveKitMapByUserId = <int, bool>{};
    for (final liveKitParticipant in liveKitParticipants) {
      if (!liveKitParticipant.isPlaceholder) {
        // Try to extract user ID from participant ID
        // Format might be "{name}_{userId}" or just userId string
        final participantId = liveKitParticipant.id;
        int? userId;

        // First try extracting from format "{name}_{userId}"
        if (participantId.contains('_')) {
          final parts = participantId.split('_');
          if (parts.length >= 2) {
            // Try parsing the last part as int (userId)
            userId = int.tryParse(parts.last);
          }
        }

        // If that fails, try parsing the whole ID as direct user ID
        userId ??= int.tryParse(participantId);

        // If we found a user ID, store the speaking state
        if (userId != null) {
          liveKitMapByUserId[userId] = liveKitParticipant.isSpeaking;
        }
      }
    }

    // Create a map of position -> member for quick lookup
    final positionMap = <int, RoomMember>{};
    for (final member in membersOnSeats) {
      if (member.micPosition != null) {
        positionMap[member.micPosition!] = member;
      }
    }

    // Build participants array with positions 1 to maxSeats
    for (int position = 1; position <= maxSeats; position++) {
      final member = positionMap[position];
      final isLocked = roomState.isPositionLocked(position);

      if (member != null) {
        // Get speaking state from LiveKit participant if available
        final memberId = member.userId.toString();
        final isSpeaking = liveKitMapByUserId[member.userId] ?? false;

        final giftValue = isCharismaOn
            ? (chrishmaList[member.userId] ?? '0')
            : null;
        // Show member on seat - isMuted is based on isOnMic status
        // If isOnMic is 0, they are muted; if 1, they are unmuted
        participants.add(
          VoicePartyParticipant(
            id: memberId,
            displayName: member.name,
            isLocal: member.userId == currentUserId,
            isMuted: !member.isOnMic, // Show mute icon if isOnMic is 0
            isSpeaking: isSpeaking, // Get from LiveKit participant
            avatarUrl: member.avatarUrl,
            isLocked: isLocked,
            giftValue: giftValue,
          ),
        );
      } else {
        // Empty seat (locked or available)
        participants.add(
          VoicePartyParticipant.placeholder(
            id: 'seat_$position',
            displayName: isLocked ? 'Locked' : 'No. $position',
            isLocked: isLocked,
          ),
        );
      }
    }

    return participants;
  }
}

/// Calculation banner shown above combo button on voice party screen.
// ignore: unused_element
class _GiftCalcBanner extends StatelessWidget {
  final RoomGift gift;
  final int comboCount;
  final int receiverCount;
  final int costPerGift;
  final int totalCost;

  const _GiftCalcBanner({
    required this.gift,
    required this.comboCount,
    required this.receiverCount,
    required this.costPerGift,
    required this.totalCost,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(10),
      ),
      child: RichText(
        textAlign: TextAlign.left,
        text: TextSpan(
          style: const TextStyle(fontSize: 16),
          children: [
            TextSpan(
              text: '$costPerGift',
              style: const TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            const TextSpan(
              text: ' × ',
              style: TextStyle(color: Colors.white54, fontSize: 15),
            ),
            TextSpan(
              text: '$comboCount',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            if (receiverCount > 1) ...[
              const TextSpan(
                text: ' × ',
                style: TextStyle(color: Colors.white54, fontSize: 15),
              ),
              TextSpan(
                text: '$receiverCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
            ],
            const TextSpan(
              text: ' = ',
              style: TextStyle(color: Colors.white54, fontSize: 15),
            ),
            TextSpan(
              text: '$totalCost',
              style: const TextStyle(
                color: Colors.greenAccent,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Combo button with 5 sec animated border - inline in voice party screen.
class _ComboButtonWithBorder extends StatefulWidget {
  const _ComboButtonWithBorder({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ComboButtonWithBorder> createState() => _ComboButtonWithBorderState();
}

class _ComboButtonWithBorderState extends State<_ComboButtonWithBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            const btnSize = 52.0;
            const strokeW = 3.0;
            return SizedBox(
              width: btnSize + strokeW,
              height: btnSize + strokeW,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: btnSize,
                    height: btnSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColor.primary.withValues(alpha: 0.9),
                          AppColor.primary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primary.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AppText(
                        'COMBO',
                        style: TextStyles.caption(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ComboBorderPainter(
                        progress: _controller.value,
                        strokeWidth: strokeW,
                        buttonSize: btnSize,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ComboBorderPainter extends CustomPainter {
  _ComboBorderPainter({
    required this.progress,
    this.strokeWidth = 3,
    this.buttonSize = 52,
  });

  final double progress;
  final double strokeWidth;
  final double buttonSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (buttonSize / 2) + (strokeWidth / 2);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ComboBorderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.buttonSize != buttonSize;
}

// VoicePartyScreen.dart ke neeche ye Widget update karein:

class LudoBoardWidget extends StatelessWidget {
  final bool isInline;
  const LudoBoardWidget({super.key, this.isInline = false});

  @override
  Widget build(BuildContext context) {
    final ludoState = provider_pkg.Provider.of<OnlineGameProvider>(context);
    final players = ludoState.players; // Provider se players list

    return LayoutBuilder(
      builder: (context, constraints) {
        // Beech ka board size (Chess ki tarah square)
        double boardSize = constraints.maxHeight * 0.9;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Left Player (Blue/Red)
            if (players.isNotEmpty)
              _playerBox(
                players[0],
                ludoState.currentPlayer?.id == players[0].id,
              ),

            // Actual Game Board
            Container(
              width: boardSize,
              height: boardSize,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  const OnlineLudoBoard(), // Aapka asli board pieces ke saath
            ),

            // Right Player (Green/Yellow)
            if (players.length > 1)
              _playerBox(
                players[1],
                ludoState.currentPlayer?.id == players[1].id,
              )
            else
              // Agar dusra player nahi hai toh waiting dikhayein
              _waitingBox(),
          ],
        );
      },
    );
  }

  Widget _playerBox(Player player, bool isTurn) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isTurn ? Colors.amber : Colors.white24,
              width: 2,
            ),
          ),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white10,
            child: ClipOval(
              child: (player.avatarUrl != null &&
                      player.avatarUrl!.trim().isNotEmpty)
                  ? CachedImage(
                      imageUrl: player.avatarUrl!.trim(),
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                      errorWidget: const Icon(
                        Icons.person,
                        color: Colors.white70,
                        size: 20,
                      ),
                    )
                  : const Icon(Icons.person, color: Colors.white70, size: 20),
            ),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 50,
          child: Text(
            player.name ?? 'Player',
            style: const TextStyle(color: Colors.white, fontSize: 10),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _waitingBox() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.white10,
          child: const Icon(
            Icons.hourglass_empty,
            color: Colors.white24,
            size: 16,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Waiting",
          style: TextStyle(color: Colors.white24, fontSize: 10),
        ),
      ],
    );
  }
}

class LudoInlinePanel extends StatelessWidget {
  final VoidCallback? onGameExit;

  const LudoInlinePanel({
    super.key,
    this.onGameExit,
  });

  @override
  Widget build(BuildContext context) {
    return InlineLudoSessionPanel(onGameExit: onGameExit);
  }
}
