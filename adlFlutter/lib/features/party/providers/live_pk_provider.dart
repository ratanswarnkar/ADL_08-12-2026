import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'pk_gift_vfx_provider.dart';

/// Live PK tracing:
/// - Debug / profile: `_logLivePk` + full `📊 after_socket_event` snapshots after each PK socket handler.
/// - Release: off unless `flutter run --release --dart-define=LIVE_PK_LOG=true`.
const bool kLivePkSocketLog = bool.fromEnvironment(
  'LIVE_PK_LOG',
  defaultValue: false,
);

void _logLivePk(String message) {
  if (kDebugMode || kLivePkSocketLog) {
    debugPrint('🎮 [LivePK] $message');
  }
}

/// One-line UI/socket snapshot — run with `--dart-define=LIVE_PK_LOG=true` in release if needed.
void _logPkSnapshot(String tag, LivePkState s) {
  if (!(kDebugMode || kLivePkSocketLog)) return;
  debugPrint(
    '🎮 [LivePK] 📊 $tag | '
    'status=${s.status.name} live=${s.liveId} me=${s.currentUserId} host=${s.isHost} '
    'pkUid=${s.pkUid} inviterLive=${s.inviterLiveId} inviteeLive=${s.inviteeLiveId} '
    'userA=${s.userA} userB=${s.userB} '
    'score=${s.scoreA}-${s.scoreB} '
    'secondsLeft=${s.secondsLeft} battleSec=${s.battleDurationSeconds} '
    'displaySec=${s.displaySecondsLeft} caption="${s.pkCountdownCaption}" '
    'inviteLocal=${s.inviteAcceptedLocally} peerInvite=${s.peerAcceptedInvite} '
    'waitTick=${s.hasReceivedWaitTick} showVisuals=${s.showPkVisuals} '
    'isRun=${s.isRunning} deadlinePhase=${s.isPkAcceptDeadlinePhase} '
    'canAccept=${s.canCurrentUserAccept}',
  );
}

/// Trim + stable string so both devices match [userA]/[userB]/[winner] from socket payloads.
String? livePkNormalizeUserId(String? id) {
  if (id == null) return null;
  final t = id.trim();
  return t.isEmpty ? null : t;
}

/// Use this instead of `==` for winner / userA / userB (avoids 12 vs "12" / spaces).
bool livePkUserIdsMatch(String? a, String? b) {
  final x = livePkNormalizeUserId(a);
  final y = livePkNormalizeUserId(b);
  if (x == null || y == null) {
    return false;
  }
  return x == y;
}

String _describeScoreSource(Map<String, dynamic> map) {
  final nested = map['scores'];
  if (nested is Map && nested.isNotEmpty) {
    return 'scores=${Map<String, dynamic>.from(nested)}';
  }
  const keys = ['red', 'blue', 'score_a', 'score_b', 'scoreA', 'scoreB'];
  final onRoot = keys.where((k) => map.containsKey(k)).toList();
  if (onRoot.isNotEmpty) {
    return 'root keys $onRoot';
  }
  return 'no score fields in payload (rely on last pk:score in state)';
}

enum LivePkStatus { idle, invited, waiting, started, ended }

class LivePkGiftHistoryEntry {
  const LivePkGiftHistoryEntry({
    this.id,
    this.senderId,
    this.receiverId,
    this.team,
    this.senderImage,
    this.giftImage,
    required this.senderName,
    required this.giftName,
    required this.giftValue,
  });

  final int? id;
  final int? senderId;
  final int? receiverId;
  final String? team;
  final String? senderImage;
  final String? giftImage;
  final String senderName;
  final String giftName;
  final int giftValue;
}

class LivePkTopGifter {
  const LivePkTopGifter({
    required this.displayName,
    required this.totalGiftValue,
    this.senderId,
    this.avatarUrl,
  });

  final String displayName;
  final int totalGiftValue;
  final int? senderId;
  final String? avatarUrl;
}

class LivePkState {
  const LivePkState({
    required this.status,
    required this.liveId,
    required this.currentUserId,
    required this.isHost,
    required this.pkUid,
    required this.userA,
    required this.userB,
    required this.scoreA,
    required this.scoreB,
    required this.secondsLeft,
    required this.message,
    required this.winnerUserId,
    required this.inviteAcceptedLocally,

    /// Room broadcast [pk:accept] — opponent accepted; host/viewers use this (guest uses [inviteAcceptedLocally]).
    required this.peerAcceptedInvite,
    required this.hasReceivedWaitTick,
    this.totalMyPkGiftValue = 0,
    this.battleDurationSeconds,
    this.inviterLiveId,
    this.inviteeLiveId,
    this.giftHistory = const [],
  });

  final LivePkStatus status;
  final String? liveId;

  /// Inviter's room for cross-room [pk_join_invite] — keep [liveId] as this device's room.
  final String? inviterLiveId;

  /// Invitee's room — stored on inviter when [requestPk] is sent (cross-room PK).
  final String? inviteeLiveId;
  final String? currentUserId;
  final bool isHost;
  final String? pkUid;
  final String? userA;
  final String? userB;
  final int scoreA;
  final int scoreB;
  final int? secondsLeft;
  final String? message;
  final String? winnerUserId;
  final bool inviteAcceptedLocally;
  final bool peerAcceptedInvite;

  /// First `pk:wait_tick` (host side) so borders can show before `pk:start`.
  final bool hasReceivedWaitTick;

  /// This device: total coins sent in PK session (gifts to A or B — both count as what you sent).
  final int totalMyPkGiftValue;

  /// Host-selected PK battle length (seconds), from request / invite / server ACK — shown correctly on invitee UI (5/10/15 min).
  final int? battleDurationSeconds;
  final List<LivePkGiftHistoryEntry> giftHistory;

  static const LivePkState initial = LivePkState(
    status: LivePkStatus.idle,
    liveId: null,
    currentUserId: null,
    isHost: false,
    pkUid: null,
    userA: null,
    userB: null,
    scoreA: 0,
    scoreB: 0,
    secondsLeft: null,
    message: null,
    winnerUserId: null,
    inviteAcceptedLocally: false,
    peerAcceptedInvite: false,
    hasReceivedWaitTick: false,
    totalMyPkGiftValue: 0,
    battleDurationSeconds: null,
    inviterLiveId: null,
    inviteeLiveId: null,
    giftHistory: const [],
  );

  bool get isRunning => status == LivePkStatus.started;

  /// True while invite/wait phase and opponent has not accepted yet — UI shows lobby deadline (`pk:wait_tick`).
  bool get isPkAcceptDeadlinePhase =>
      !isRunning &&
      (status == LivePkStatus.invited || status == LivePkStatus.waiting) &&
      !(inviteAcceptedLocally || peerAcceptedInvite);

  /// Pre-accept: lobby countdown from [secondsLeft] (`pk:wait_tick`, ~120s). After accept: battle length
  /// ([battleDurationSeconds], e.g. 600) until `pk:start`; battle uses [secondsLeft] from `pk:running_tick`.
  int? get displaySecondsLeft {
    if (isRunning) {
      return secondsLeft;
    }
    if (status == LivePkStatus.invited || status == LivePkStatus.waiting) {
      final accepted = inviteAcceptedLocally || peerAcceptedInvite;
      if (!accepted) {
        return secondsLeft;
      }
      if (battleDurationSeconds != null) {
        return battleDurationSeconds;
      }
      // Avoid showing lobby countdown as “PK length” if battle seconds weren’t parsed.
      final lobbySec = secondsLeft;
      if (lobbySec != null && lobbySec <= 180) {
        return null;
      }
      return secondsLeft;
    }
    return secondsLeft;
  }

  /// Short label for PK countdown chip (live strip / overlay).
  String get pkCountdownCaption {
    if (isRunning) return 'PK time left';
    if (status == LivePkStatus.invited || status == LivePkStatus.waiting) {
      if (isPkAcceptDeadlinePhase) return 'Accept within';
      return 'Waiting to start';
    }
    return 'Waiting to start';
  }

  /// `pk:gift_live` — after invite, during wait or battle (not in invite-only state).
  bool get canSendPkGifts =>
      status == LivePkStatus.waiting || status == LivePkStatus.started;

  /// Borders / VS / strip: `pk:start` ke alawa bhi accept/wait_tick ke baad dikhe.
  bool get showPkVisuals =>
      isRunning ||
      inviteAcceptedLocally ||
      (status == LivePkStatus.waiting && isHost && hasReceivedWaitTick);
  bool get isActive =>
      status == LivePkStatus.invited ||
      status == LivePkStatus.waiting ||
      status == LivePkStatus.started;
  bool get isCurrentUserA =>
      currentUserId != null &&
      userA != null &&
      livePkUserIdsMatch(currentUserId, userA);
  bool get isCurrentUserB =>
      currentUserId != null &&
      userB != null &&
      livePkUserIdsMatch(currentUserId, userB);
  bool get isCurrentUserParticipant => isCurrentUserA || isCurrentUserB;

  List<LivePkTopGifter> topGiftersForTeam(String team, {int limit = 3}) {
    final wanted = team.trim().toUpperCase();
    if (wanted != 'A' && wanted != 'B') return const [];
    final map = <String, LivePkTopGifter>{};
    for (final e in giftHistory) {
      final t = e.team?.trim().toUpperCase();
      if (t != wanted) continue;
      final name = e.senderName.trim().isEmpty
          ? 'Unknown'
          : e.senderName.trim();
      final key = '${e.senderId ?? -1}:$name';
      final prev = map[key];
      map[key] = LivePkTopGifter(
        displayName: name,
        senderId: e.senderId,
        avatarUrl: e.senderImage,
        totalGiftValue: (prev?.totalGiftValue ?? 0) + e.giftValue,
      );
    }
    final list = map.values.toList()
      ..sort((a, b) => b.totalGiftValue.compareTo(a.totalGiftValue));
    if (list.length <= limit) return list;
    return list.sublist(0, limit);
  }

  bool get canCurrentUserAccept {
    if (status != LivePkStatus.invited && status != LivePkStatus.waiting) {
      return false;
    }
    return isCurrentUserB && !inviteAcceptedLocally;
  }

  LivePkState copyWith({
    LivePkStatus? status,
    String? liveId,
    String? currentUserId,
    bool? isHost,
    String? pkUid,
    String? userA,
    String? userB,
    int? scoreA,
    int? scoreB,
    int? secondsLeft,
    String? message,
    String? winnerUserId,
    bool? inviteAcceptedLocally,
    bool? peerAcceptedInvite,
    bool? hasReceivedWaitTick,
    int? totalMyPkGiftValue,
    int? battleDurationSeconds,
    String? inviterLiveId,
    String? inviteeLiveId,
    List<LivePkGiftHistoryEntry>? giftHistory,
    bool clearMessage = false,
    bool clearPkIdentity = false,
    bool clearWinner = false,
    bool clearInviterLiveId = false,
    bool clearInviteeLiveId = false,
  }) {
    return LivePkState(
      status: status ?? this.status,
      liveId: liveId ?? this.liveId,
      inviterLiveId: (clearPkIdentity || clearInviterLiveId)
          ? null
          : (inviterLiveId ?? this.inviterLiveId),
      inviteeLiveId: (clearPkIdentity || clearInviteeLiveId)
          ? null
          : (inviteeLiveId ?? this.inviteeLiveId),
      currentUserId: currentUserId ?? this.currentUserId,
      isHost: isHost ?? this.isHost,
      pkUid: clearPkIdentity ? null : (pkUid ?? this.pkUid),
      userA: clearPkIdentity ? null : (userA ?? this.userA),
      userB: clearPkIdentity ? null : (userB ?? this.userB),
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      message: clearMessage ? null : (message ?? this.message),
      winnerUserId: clearWinner ? null : (winnerUserId ?? this.winnerUserId),
      inviteAcceptedLocally: clearPkIdentity
          ? false
          : (inviteAcceptedLocally ?? this.inviteAcceptedLocally),
      peerAcceptedInvite: clearPkIdentity
          ? false
          : (peerAcceptedInvite ?? this.peerAcceptedInvite),
      hasReceivedWaitTick: clearPkIdentity
          ? false
          : (hasReceivedWaitTick ?? this.hasReceivedWaitTick),
      totalMyPkGiftValue: clearPkIdentity
          ? 0
          : (totalMyPkGiftValue ?? this.totalMyPkGiftValue),
      battleDurationSeconds: clearPkIdentity
          ? null
          : (battleDurationSeconds ?? this.battleDurationSeconds),
      giftHistory: clearPkIdentity
          ? const []
          : (giftHistory ?? this.giftHistory),
    );
  }
}

final livePkProvider = StateNotifierProvider<LivePkNotifier, LivePkState>((
  ref,
) {
  return LivePkNotifier(
    ApiClient.instance,
    onRemotePkGiftVfx: (giftValue, senderId, {int? giftCatalogId}) {
      if (giftValue > 0) {
        ref
            .read(pkGiftVfxEventProvider.notifier)
            .fire(giftValue, senderId, giftCatalogId: giftCatalogId);
      }
    },
  );
});

class LivePkNotifier extends StateNotifier<LivePkState> {
  LivePkNotifier(
    this._apiClient, {
    void Function(int giftValue, int? senderId, {int? giftCatalogId})?
    onRemotePkGiftVfx,
  }) : _onRemotePkGiftVfx = onRemotePkGiftVfx,
       super(LivePkState.initial);

  final ApiClient _apiClient;
  final void Function(int giftValue, int? senderId, {int? giftCatalogId})?
  _onRemotePkGiftVfx;

  /// Dedupe when [pk:score_update] replays the same send without a reliable sender (echo).
  DateTime? _localPkVfxAt;
  int? _localPkVfxValue;
  String? _localPkVfxTeam;

  bool _listenersAttached = false;
  bool _sessionActive = true;
  bool _listenerAttachRetryScheduled = false;

  /// True when [pk_join_invite] handler is on the socket.
  bool get arePkListenersAttached => _listenersAttached;
  Function(dynamic)? _pkInviteListener;
  Function(dynamic)? _pkJoinInviteListener;
  Function(dynamic)? _pkAcceptBroadcastListener;
  Function(dynamic)? _pkWaitTickListener;
  Function(dynamic)? _pkStartListener;
  Function(dynamic)? _pkRunningTickListener;
  Function(dynamic)? _pkScoreUpdateListener;
  Function(dynamic)? _pkScoreListener;
  Function(dynamic)? _pkEndListener;
  Function(dynamic)? _pkRejectedListener;
  Function(dynamic)? _pkTimeoutListener;
  Function(dynamic)? _pkCancelledListener;
  Function(dynamic)? _pkGiftHistoryListener;
  void initialize({
    required String liveId,
    required String currentUserId,
    required bool isHost,
  }) {
    _logLivePk(
      'initialize → liveId=$liveId currentUserId=$currentUserId isHost=$isHost',
    );
    _sessionActive = true;
    state = state.copyWith(
      liveId: liveId,
      currentUserId: livePkNormalizeUserId(currentUserId) ?? currentUserId,
      isHost: isHost,
      clearMessage: true,
    );
    ensureListenersAttached();
    _logPkSnapshot('after_initialize', state);
  }

  /// Register user room + attach PK listeners (safe to call multiple times).
  void ensureListenersAttached() {
    _emitSocketUserRegistration();
    _attachListenersIfNeeded();
    if (!_listenersAttached) {
      _scheduleListenerAttachRetry();
    }
  }
  // void initialize({
  //   required String liveId,
  //   required String currentUserId,
  //   required bool isHost,
  // }) {
  //   _logLivePk(
  //     'initialize → liveId=$liveId currentUserId=$currentUserId isHost=$isHost',
  //   );
  //   _sessionActive = true;
  //   state = state.copyWith(
  //     liveId: liveId,
  //     currentUserId: livePkNormalizeUserId(currentUserId) ?? currentUserId,
  //     isHost: isHost,
  //     clearMessage: true,
  //   );
  //   _attachListenersIfNeeded();
  //   _logPkSnapshot('after_initialize', state);
  // }

  String _pkSessionHint(Map<String, dynamic> map) {
    final lid = map['live_id']?.toString() ?? map['liveId']?.toString();
    final pk = map['pk_uid']?.toString();
    return 'payload[live_id=$lid pk_uid=$pk] '
        'state[live=${state.liveId} pk=${state.pkUid}] '
        '_matchesLiveId=${_matchesLiveId(map)} _samePkUid=${_samePk(map['pk_uid'])}';
  }

  void _emitSocketUserRegistration() {
    final uid = livePkNormalizeUserId(state.currentUserId);
    if (uid == null) return;
    _apiClient.identifyUser(uid);
    _logLivePk('Socket register_user emitted: $uid');
  }

  void _scheduleListenerAttachRetry() {
    if (_listenerAttachRetryScheduled) return;
    _listenerAttachRetryScheduled = true;
    var attempts = 0;
    void tick() {
      if (!mounted || !_sessionActive) {
        _listenerAttachRetryScheduled = false;
        return;
      }
      if (_listenersAttached) {
        _listenerAttachRetryScheduled = false;
        return;
      }
      attempts++;
      ensureListenersAttached();
      if (_listenersAttached || attempts >= 40) {
        _listenerAttachRetryScheduled = false;
        if (!_listenersAttached) {
          _logLivePk(
            'pk_join_invite listener attach gave up after $attempts attempts',
          );
        }
        return;
      }
      Future.delayed(const Duration(milliseconds: 500), tick);
    }

    Future.delayed(const Duration(milliseconds: 300), tick);
  }

  /// Cross-room [pk_join_invite] — inviter is userA; this device is userB (invitee).
  void _applyPkJoinInviteFromMap(Map<String, dynamic> map) {
    final me = livePkNormalizeUserId(state.currentUserId);
    if (me == null) {
      _logLivePk('pk_join_invite ignored — currentUserId not set yet');
      return;
    }
    final inviter = livePkNormalizeUserId(
      map['inviterId']?.toString() ??
          map['inviter_id']?.toString() ??
          map['userA']?.toString() ??
          map['user_a']?.toString(),
    );
    final invited = livePkNormalizeUserId(
      map['invitedUserId']?.toString() ??
          map['invited_user_id']?.toString() ??
          map['userB']?.toString() ??
          map['user_b']?.toString(),
    );
    if (invited != null && !livePkUserIdsMatch(invited, me)) {
      _logLivePk(
        'pk_join_invite ignored — not for this user (invited=$invited me=$me)',
      );
      return;
    }
    final inviterLiveId =
        map['liveId']?.toString() ??
        map['live_id']?.toString() ??
        map['inviterLiveId']?.toString() ??
        map['inviter_live_id']?.toString();
    final battleSec =
        _scheduledBattleSecondsFromInviteEvent(map) ??
        state.battleDurationSeconds;
    final lobbySec = _inviteCountdownSeconds(map, state);
    final pkUid = _readPkUidFromMap(map);
    _queueSocketStateUpdate((s) {
      return s.copyWith(
        status: LivePkStatus.invited,
        inviterLiveId: inviterLiveId,
        pkUid: pkUid ?? s.pkUid,
        userA: inviter ?? s.userA,
        userB: me,
        battleDurationSeconds: battleSec,
        secondsLeft: lobbySec ?? 120,
        scoreA: 0,
        scoreB: 0,
        message: map['message']?.toString() ?? 'Incoming PK invitation',
        inviteAcceptedLocally: false,
        peerAcceptedInvite: false,
        hasReceivedWaitTick: false,
        totalMyPkGiftValue: 0,
      );
    });
    if (inviterLiveId != null &&
        inviterLiveId.isNotEmpty &&
        (inviter == null || inviter.isEmpty)) {
      unawaited(_resolveAndStoreInviterUserA(inviterLiveId, me));
    }
  }

  Future<void> _resolveAndStoreInviterUserA(String liveId, String me) async {
    final host = await _fetchHostUserIdForLive(liveId, excludeUserId: me);
    if (!mounted || !_sessionActive || host == null) return;
    if (state.userA != null && state.userA!.isNotEmpty) return;
    state = state.copyWith(userA: host);
    _logLivePk('pk_join_invite resolved inviter userA=$host from live $liveId');
  }

  Future<String?> _fetchHostUserIdForLive(
    String liveId, {
    required String excludeUserId,
  }) async {
    final users = await _apiClient.fetchLiveUsersOnce(liveId);
    if (users == null || users.isEmpty) {
      _logLivePk('fetchLiveUsersOnce empty for liveId=$liveId');
      return null;
    }
    return _pickInviterUserIdFromLiveUsers(users, excludeUserId);
  }

  /// Host / first non-self participant in inviter live (for `pk:request_live` userA).
  static String? _pickInviterUserIdFromLiveUsers(
    List<Map<String, dynamic>> users,
    String excludeUserId,
  ) {
    String? fallback;
    for (final m in users) {
      final uid = livePkNormalizeUserId(
        m['userId']?.toString() ??
            m['user_id']?.toString() ??
            m['id']?.toString(),
      );
      if (uid == null || livePkUserIdsMatch(uid, excludeUserId)) continue;
      final role = (m['role'] ?? m['user_role'] ?? m['userRole'] ?? m['type'])
          .toString()
          .toLowerCase()
          .trim();
      final isHost =
          m['isHost'] == true ||
          m['is_host'] == true ||
          m['is_host_user'] == true ||
          role == 'host' ||
          role == 'broadcaster' ||
          role == 'anchor';
      if (isHost) return uid;
      fallback ??= uid;
    }
    return fallback;
  }

  void _attachListenersIfNeeded() {
    if (_listenersAttached) return;
    final socket = _apiClient.socketService.rawSocket;
    if (socket == null) {
      _logLivePk('rawSocket is null — PK socket listeners not attached');
      return;
    }
    _logLivePk('attaching PK listeners to rawSocket (live)');

    _pkJoinInviteListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk_join_invite raw (flattened): $map');
      _applyPkJoinInviteFromMap(map);
    };
    socket.off(ApiConfig.pkJoinInviteEvent, _pkJoinInviteListener);
    socket.on(ApiConfig.pkJoinInviteEvent, _pkJoinInviteListener!);

    _pkInviteListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:invite raw (flattened): $map');
      if (!_matchesLiveId(map)) {
        _logLivePk('pk:invite SKIPPED (live_id): ${_pkSessionHint(map)}');
        return;
      }
      final userA = _readUserA(map);
      final userB = _readUserB(map);
      _queueSocketStateUpdate((s) {
        final battleSec =
            _scheduledBattleSecondsFromInviteEvent(data) ??
            s.battleDurationSeconds;
        final lobbySec = _inviteCountdownSeconds(map, s);
        final pkUid = _readPkUidFromMap(map);
        _logLivePk(
          'pk:invite apply battleDurationSeconds=$battleSec lobbySecondsLeft=$lobbySec '
          'users A=${userA ?? s.userA} B=${userB ?? s.userB} pkUid=$pkUid',
        );
        return s.copyWith(
          status: LivePkStatus.invited,
          pkUid: pkUid ?? s.pkUid,
          userA: userA ?? s.userA,
          userB: userB ?? s.userB,
          battleDurationSeconds: battleSec,
          secondsLeft: lobbySec,
          scoreA: 0,
          scoreB: 0,
          message: map['message']?.toString() ?? 'PK invite received',
          inviteAcceptedLocally: false,
          peerAcceptedInvite: false,
          hasReceivedWaitTick: false,
          totalMyPkGiftValue: 0,
        );
      });
    };
    socket.on(ApiConfig.pkInviteEvent, _pkInviteListener!);

    /// Host/viewers: opponent accepted — unlock battle-length display after lobby phase.
    /// Some backends broadcast `pk:accept`, others `pk:accept_live`.
    _pkAcceptBroadcastListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:accept|pk:accept_live broadcast raw (flattened): $map');
      if (!_eventTargetsThisSession(map)) {
        _logLivePk(
          'pk accept broadcast SKIPPED (session): ${_pkSessionHint(map)}',
        );
        return;
      }
      _queueSocketStateUpdate((s) {
        if (s.status != LivePkStatus.invited &&
            s.status != LivePkStatus.waiting) {
          _logLivePk(
            'pk accept broadcast ignored (status=${s.status.name} not invited/waiting)',
          );
          return s;
        }
        _logLivePk('pk accept broadcast → peerAcceptedInvite=true');
        return s.copyWith(peerAcceptedInvite: true);
      });
    };
    socket.on(ApiConfig.pkAcceptEvent, _pkAcceptBroadcastListener!);
    socket.on(ApiConfig.pkAcceptLiveEvent, _pkAcceptBroadcastListener!);
    socket.on(ApiConfig.pkAcceptedEvent, _pkAcceptBroadcastListener!);

    _pkWaitTickListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:wait_tick raw (flattened): $map');
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:wait_tick SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      _queueSocketStateUpdate((s) {
        final seconds = _toInt(map['seconds_left']) ?? s.secondsLeft;
        if (s.status == LivePkStatus.started ||
            s.status == LivePkStatus.ended) {
          _logLivePk(
            'pk:wait_tick branch=battle_or_end status=${s.status.name} seconds=$seconds',
          );
          return s.copyWith(secondsLeft: seconds);
        }
        final acceptedWaiting = s.inviteAcceptedLocally || s.peerAcceptedInvite;
        // After accept, lobby ticks must not overwrite [secondsLeft] — UI uses [battleDurationSeconds] until pk:start.
        if (acceptedWaiting &&
            (s.status == LivePkStatus.invited ||
                s.status == LivePkStatus.waiting)) {
          _logLivePk(
            'pk:wait_tick branch=post_accept_no_lobby_overwrite '
            'inviteLocal=${s.inviteAcceptedLocally} peer=${s.peerAcceptedInvite} '
            'battleSec=${s.battleDurationSeconds}',
          );
          return s.copyWith(
            status: LivePkStatus.waiting,
            hasReceivedWaitTick: true,
          );
        }
        _logLivePk(
          'pk:wait_tick branch=lobby_countdown seconds=$seconds '
          'prevSecondsLeft=${s.secondsLeft}',
        );
        return s.copyWith(
          status: LivePkStatus.waiting,
          secondsLeft: seconds,
          hasReceivedWaitTick: true,
        );
      });
    };
    socket.on(ApiConfig.pkWaitTickEvent, _pkWaitTickListener!);

    _pkStartListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:start raw (flattened): $map');
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:start SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      final userA = _readUserA(map);
      final userB = _readUserB(map);
      final battleSec = _battleSecondsFromPayload(map);
      _logLivePk(
        'pk:start apply battleSecondsFromPayload=$battleSec users A=$userA B=$userB',
      );
      _queueSocketStateUpdate(
        (s) => s.copyWith(
          status: LivePkStatus.started,
          pkUid: map['pk_uid']?.toString() ?? s.pkUid,
          userA: userA ?? s.userA,
          userB: userB ?? s.userB,
          scoreA: 0,
          scoreB: 0,
          battleDurationSeconds: battleSec ?? s.battleDurationSeconds,
          secondsLeft: battleSec ?? s.secondsLeft,
          clearMessage: true,
          clearWinner: true,
          inviteAcceptedLocally: true,
        ),
      );
    };
    socket.on(ApiConfig.pkStartEvent, _pkStartListener!);

    _pkRunningTickListener = (data) {
      final map = _flattenPkEventMap(data);
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:running_tick SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      final sec = _toInt(map['seconds_left']);
      _logLivePk('pk:running_tick matched seconds_left=$sec raw=$map');
      _queueSocketStateUpdate((s) {
        final next = sec ?? s.secondsLeft;
        _logLivePk(
          'pk:running_tick applied nextSecondsLeft=$next (was ${s.secondsLeft})',
        );
        return s.copyWith(status: LivePkStatus.started, secondsLeft: next);
      }, logSnapshot: false);
    };
    socket.on(ApiConfig.pkRunningTickEvent, _pkRunningTickListener!);

    _pkScoreUpdateListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:score_update (or pk:score) raw (flattened): $map');
      if (!_eventTargetsThisSession(map)) {
        final flat = _flattenPkEventMap(map);
        _logLivePk('pk:score SKIPPED (session): ${_pkSessionHint(flat)}');
        return;
      }
      final s = state;
      if (!s.isActive) {
        _logLivePk('pk:score SKIPPED (not active) status=${s.status.name}');
        return;
      }
      final pair = _scoresFromPkPayload(
        map,
        previousA: s.scoreA,
        previousB: s.scoreB,
        userAId: s.userA,
        userBId: s.userB,
      );
      final dA = pair.$1 - s.scoreA;
      final dB = pair.$2 - s.scoreB;
      String? scoreDeltaTeam;
      if (dA > 0 && dB <= 0) {
        scoreDeltaTeam = 'A';
      } else if (dB > 0 && dA <= 0) {
        scoreDeltaTeam = 'B';
      }
      int? giftValue = _parsePkGiftValueFromMap(map);
      giftValue ??= _inferPkGiftValueFromOneSidedDelta(dA, dB);
      final senderId = _parsePkSenderId(map);
      final int? giftCatalogId = _parsePkGiftCatalogIdFromMap(map);
      if (giftValue != null && giftValue > 0) {
        _logLivePk(
          'pk gift vfx: value=$giftValue (parsed or inferred) sender=$senderId '
          'deltaTeam=$scoreDeltaTeam dA=$dA dB=$dB',
        );
      }
      _queueSocketStateUpdate((prev) {
        _logLivePk(
          'pk:score applied: prev ${prev.scoreA}-${prev.scoreB} → new ${pair.$1}-${pair.$2} '
          '(${_describeScoreSource(map)})',
        );
        return prev.copyWith(scoreA: pair.$1, scoreB: pair.$2);
      });
      if (giftValue == null || giftValue <= 0) {
        return;
      }
      final int gVal = giftValue;
      Future.microtask(() {
        if (!mounted || !_sessionActive) return;
        if (_shouldSuppressRemotePkGiftVfx(
          gVal,
          senderId,
          scoreDeltaTeam: scoreDeltaTeam,
        )) {
          return;
        }
        _onRemotePkGiftVfx?.call(gVal, senderId, giftCatalogId: giftCatalogId);
      });
    };
    _pkScoreListener = _pkScoreUpdateListener;
    socket.on(ApiConfig.pkScoreUpdateEvent, _pkScoreUpdateListener!);
    socket.on(ApiConfig.pkScoreEvent, _pkScoreListener!);

    _pkEndListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk(
        'pk:end raw (flattened): $map  (${_describeScoreSource(map)})',
      );
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:end SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      _queueSocketStateUpdate((s) {
        final ua = livePkNormalizeUserId(_readUserA(map) ?? s.userA);
        final ub = livePkNormalizeUserId(_readUserB(map) ?? s.userB);
        final pair = _scoresFromPkPayload(
          map,
          previousA: s.scoreA,
          previousB: s.scoreB,
          userAId: ua,
          userBId: ub,
        );
        final scoreA = pair.$1;
        final scoreB = pair.$2;
        _logLivePk(
          'pk:end resolved: $scoreA-$scoreB (prev in state ${s.scoreA}-${s.scoreB})',
        );
        return s.copyWith(
          status: LivePkStatus.ended,
          userA: ua,
          userB: ub,
          scoreA: scoreA,
          scoreB: scoreB,
          message: map['message']?.toString() ?? 'PK ended',
          winnerUserId: _resolveWinnerUserId(
            payload: map,
            userAId: ua,
            userBId: ub,
            scoreA: scoreA,
            scoreB: scoreB,
          ),
          inviteAcceptedLocally: false,
        );
      });
    };
    socket.on(ApiConfig.pkEndEvent, _pkEndListener!);

    _pkRejectedListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:rejected raw (flattened): $map');
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:rejected SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      _logLivePk('pk:rejected → clear PK state');
      _queueSocketStateUpdate(
        (s) => s.copyWith(
          status: LivePkStatus.idle,
          message: map['message']?.toString() ?? 'PK request rejected',
          clearPkIdentity: true,
          secondsLeft: null,
          clearWinner: true,
          inviteAcceptedLocally: false,
        ),
      );
    };
    socket.on(ApiConfig.pkRejectedEvent, _pkRejectedListener!);

    _pkTimeoutListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk(
        'pk:timeout raw (flattened): $map  (${_describeScoreSource(map)}). '
        'If no scores in payload, final totals = last pk:score or 0-0. '
        'Backend should add scores here or emit pk:score during battle.',
      );
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:timeout SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      _queueSocketStateUpdate((s) {
        // pk:timeout: (1) invite wait, or (2) battle timer "PK expired".
        // If pk:start is missed, we can stay in [waiting] with scores/accept while battle runs — still show result.
        if (_shouldEndLivePkOnTimeout(s, map)) {
          final ua = livePkNormalizeUserId(_readUserA(map) ?? s.userA);
          final ub = livePkNormalizeUserId(_readUserB(map) ?? s.userB);
          final pair = _scoresFromPkPayload(
            map,
            previousA: s.scoreA,
            previousB: s.scoreB,
            userAId: ua,
            userBId: ub,
          );
          final scoreA = pair.$1;
          final scoreB = pair.$2;
          if (scoreA == 0 && scoreB == 0) {
            _logLivePk(
              'pk:timeout → ended 0-0. Check logs above: if no pk:score lines, backend is not sending live PK score updates.',
            );
          } else {
            _logLivePk(
              'pk:timeout → ended with totals $scoreA-$scoreB (from payload or last pk:score)',
            );
          }
          return s.copyWith(
            status: LivePkStatus.ended,
            userA: ua,
            userB: ub,
            scoreA: scoreA,
            scoreB: scoreB,
            message: map['message']?.toString() ?? 'PK time ended',
            winnerUserId: _resolveWinnerUserId(
              payload: map,
              userAId: ua,
              userBId: ub,
              scoreA: scoreA,
              scoreB: scoreB,
            ),
            secondsLeft: null,
            inviteAcceptedLocally: false,
          );
        }
        return s.copyWith(
          status: LivePkStatus.idle,
          message: map['message']?.toString() ?? 'PK request timed out',
          clearPkIdentity: true,
          secondsLeft: null,
          clearWinner: true,
          inviteAcceptedLocally: false,
        );
      });
    };
    socket.on(ApiConfig.pkTimeoutEvent, _pkTimeoutListener!);

    _pkCancelledListener = (data) {
      final map = _flattenPkEventMap(data);
      _logLivePk('pk:cancelled raw (flattened): $map');
      if (!_eventTargetsThisSession(map)) {
        _logLivePk('pk:cancelled SKIPPED (session): ${_pkSessionHint(map)}');
        return;
      }
      _logLivePk('pk:cancelled → idle');
      _queueSocketStateUpdate(
        (s) => s.copyWith(
          status: LivePkStatus.idle,
          message: map['message']?.toString() ?? 'PK cancelled',
          clearPkIdentity: true,
          secondsLeft: null,
          clearWinner: true,
          inviteAcceptedLocally: false,
        ),
      );
    };
    socket.on(ApiConfig.pkCancelledEvent, _pkCancelledListener!);

    _listenersAttached = true;
    _logLivePk(
      'PK socket listeners attached: '
      '${ApiConfig.pkJoinInviteEvent}, ${ApiConfig.pkInviteEvent}, ${ApiConfig.pkWaitTickEvent}, '
      '${ApiConfig.pkStartEvent}, ${ApiConfig.pkRunningTickEvent}, '
      '${ApiConfig.pkScoreUpdateEvent}, ${ApiConfig.pkEndEvent}, …',
    );
  }

  void _queueSocketStateUpdate(
    LivePkState Function(LivePkState current) transformer, {
    bool logSnapshot = true,
  }) {
    if (!mounted || !_sessionActive) return;
    Future.microtask(() {
      if (!mounted || !_sessionActive) return;
      state = transformer(state);
      if (logSnapshot) {
        _logPkSnapshot('after_socket_event', state);
      }
    });
  }

  // 🔥 NEW: Method to handle manual PK Invite from another host (via Socket)
  // void handleIncomingInvite(Map<String, dynamic> data) {
  //   _logLivePk('📩 handleIncomingInvite: $data');
  //   _applyPkJoinInviteFromMap(_flattenPkEventMap(data));
  // }
  // void handleIncomingInvite(Map<String, dynamic> data) {
  //   final map = _flattenPkEventMap(data);
  //   _logLivePk('📩 handleIncomingInvite (Manual/UI Trigger): $map');
  //
  //   // PK status ko 'invited' par set karna hi UI dikhane ka rasta hai
  //   state = state.copyWith(
  //     status: LivePkStatus.invited,
  //     pkUid:
  //         map['pk_uid']?.toString() ??
  //         map['pkId']?.toString() ??
  //         "PK_${DateTime.now().millisecondsSinceEpoch}",
  //     userA: map['userA']?.toString() ?? map['inviterId']?.toString(),
  //     userB:
  //         map['userB']?.toString() ?? state.currentUserId, // Identity match fix
  //     liveId:
  //         map['liveId']?.toString() ??
  //         map['live_id']?.toString() ??
  //         state.liveId,
  //     message: map['message']?.toString() ?? 'PK Invitation Received',
  //     secondsLeft: 120,
  //     scoreA: 0,
  //     scoreB: 0,
  //   );
  // }

  // requestPk method ko update karo taaki naya emit call ho

  /// Same order as voice-party: create PK (`pk:request_live`) → invite with `pk_uid` → accept (`pk:accept`).
  Future<bool> requestPk({
    required String targetUserId,
    int? targetLiveId,
    int durationSeconds = 300,
  }) async {
    _logLivePk(
      'requestPk live=${state.liveId} userA=${state.currentUserId} '
      'targetUserB=$targetUserId targetLiveId=$targetLiveId durationSec=$durationSeconds',
    );
    if (!state.isHost) {
      state = state.copyWith(message: 'Only host can request PK');
      return false;
    }
    if (state.currentUserId == null || state.liveId == null) {
      state = state.copyWith(message: 'PK setup not ready');
      return false;
    }
    if (state.isActive) {
      state = state.copyWith(message: 'A PK is already active');
      return false;
    }

    final myLiveId = state.liveId!;
    final userA = livePkNormalizeUserId(state.currentUserId)!;
    final userB = livePkNormalizeUserId(targetUserId)!;

    try {
      final res = await _apiClient.emitPkRequestLive(
        liveId: myLiveId,
        userA: userA,
        userB: userB,
        duration: durationSeconds,
      );
      final ok = _pkEmitAckOk(res);
      _logLivePk('requestPk ${ApiConfig.pkRequestLiveEvent} ack=$res ok=$ok');
      if (!ok || res == null) {
        state = state.copyWith(
          message: res?['message']?.toString() ?? 'PK request failed',
        );
        return false;
      }

      final r = _flattenPkEventMap(res);
      final pkUid = _readPkUidFromMap(r);
      if (pkUid == null || pkUid.isEmpty) {
        _logLivePk('requestPk failed: ack had no pk_uid');
        state = state.copyWith(message: 'PK request failed (no pk_uid)');
        return false;
      }

      state = state.copyWith(
        status: LivePkStatus.waiting,
        pkUid: pkUid,
        userA: userA,
        userB: userB,
        inviteeLiveId: targetLiveId?.toString(),
        scoreA: 0,
        scoreB: 0,
        battleDurationSeconds: durationSeconds,
        secondsLeft: null,
        message: r['message']?.toString() ?? 'PK request sent',
        inviteAcceptedLocally: false,
        peerAcceptedInvite: false,
        hasReceivedWaitTick: false,
        totalMyPkGiftValue: 0,
      );

      _apiClient.inviteUserToCrossRoomPk(
        liveId: myLiveId,
        invitedUserId: userB,
        inviterId: userA,
        userA: userA,
        userB: userB,
        pkUid: pkUid,
        durationSeconds: durationSeconds,
      );
      _logLivePk(
        'requestPk ${ApiConfig.inviteJoinPkEvent} emitted with pk_uid=$pkUid',
      );
      _logPkSnapshot('after_requestPk_ok', state);
      return true;
    } catch (e, st) {
      _logLivePk('requestPk exception: $e\n$st');
      state = state.copyWith(message: 'PK request failed');
      return false;
    }
  }

  // Future<bool> requestPk({required String targetUserId}) async {
  //   final myLiveId = state.liveId ?? "";
  //   if (myLiveId.isEmpty) return false;
  //
  //   try {
  //     // 🔥 Rohit Sir Logic: Bahar wala emit call karo
  //     _apiClient.socketService.emitCrossRoomPkInvite(
  //       liveId: myLiveId,
  //       invitedUserId: targetUserId,
  //     );
  //
  //     state = state.copyWith(status: LivePkStatus.waiting);
  //     return true;
  //   } catch (e) {
  //     return false;
  //   }
  // }

  /// Cross-room invite from [listenToCrossRoomPk] / UI — same path as socket listener.
  void handleIncomingInvite(Map<String, dynamic> data) {
    _logLivePk('handleIncomingInvite: $data');
    _applyPkJoinInviteFromMap(_flattenPkEventMap(data));
  }

  // Future<bool> requestPk({
  //   required String targetUserId,
  //   int durationSeconds = 300,
  // }) async {
  //   _logLivePk(
  //     'requestPk live=${state.liveId} userA=${state.currentUserId} '
  //     'targetUserB=$targetUserId durationSec=$durationSeconds',
  //   );
  //   if (!state.isHost) {
  //     state = state.copyWith(message: 'Only host can request PK');
  //     return false;
  //   }
  //   if (state.currentUserId == null || state.liveId == null) {
  //     state = state.copyWith(message: 'PK setup not ready');
  //     return false;
  //   }
  //   if (state.isActive) {
  //     state = state.copyWith(message: 'A PK is already active');
  //     return false;
  //   }
  //
  //   final res = await _apiClient.emitPkRequestLive(
  //     liveId: state.liveId!,
  //     userA: state.currentUserId!,
  //     userB: targetUserId,
  //     duration: durationSeconds,
  //   );
  //   final ok = _pkEmitAckOk(res);
  //   _logLivePk('requestPk pk:request_live ack=$res ok=$ok');
  //   if (!ok || res == null) {
  //     state = state.copyWith(
  //       message: res?['message']?.toString() ?? 'PK request failed',
  //     );
  //     return false;
  //   }
  //
  //   final r = _flattenPkEventMap(res);
  //   final pkUid = r['pk_uid']?.toString();
  //   state = state.copyWith(
  //     status: LivePkStatus.waiting,
  //     pkUid: pkUid ?? state.pkUid,
  //     userA: livePkNormalizeUserId(state.currentUserId),
  //     userB: livePkNormalizeUserId(targetUserId),
  //     scoreA: 0,
  //     scoreB: 0,
  //     battleDurationSeconds: durationSeconds,
  //     secondsLeft: null,
  //     message: r['message']?.toString() ?? 'PK request sent',
  //     inviteAcceptedLocally: false,
  //     peerAcceptedInvite: false,
  //     hasReceivedWaitTick: false,
  //     totalMyPkGiftValue: 0,
  //   );
  //
  //   final socket = _apiClient.socketService.rawSocket;
  //   if (socket != null && socket.connected) {
  //     final invitePayload = {
  //       'liveId': state.liveId,
  //       'invitedUserId': targetUserId,
  //       'inviterId': state.currentUserId,
  //       'userA': state.currentUserId,
  //       'userB': targetUserId,
  //       if (pkUid != null && pkUid.isNotEmpty) 'pk_uid': pkUid,
  //       'duration_seconds': durationSeconds,
  //       'message': 'You have received a PK join invitation',
  //     };
  //     socket.emit(ApiConfig.inviteJoinPkEvent, invitePayload);
  //     _logLivePk('invite_join_pk emitted: $invitePayload');
  //   }
  //
  //   _logPkSnapshot('after_requestPk_ok', state);
  //   return true;
  // }

  // Future<bool> requestPk({
  //   required String targetUserId,
  //   int durationSeconds = 300,
  // }) async {
  //   _logLivePk('🎮 requestPk logic start for: $targetUserId');
  //
  //   // 1. Check socket connection
  //   final socket = _apiClient.socketService.rawSocket;
  //   if (socket == null || !socket.connected) {
  //     _logLivePk('❌ Socket not connected, cannot emit!');
  //     return false;
  //   }
  //
  //   // 2. 🔥 Rohit Sir wala Correct EMIT (Isi se backend trigger hoga)
  //   final data = {
  //     "liveId": state.liveId,
  //     "invitedUserId": targetUserId,
  //     "message": "You have received a PK join invitation",
  //   };
  //
  //   _logLivePk('📡 EMITTING [invite_join_pk] with: $data');
  //   socket.emit("invite_join_pk", data);
  //
  //   // 3. UI state update (Sender side)
  //   state = state.copyWith(
  //     status: LivePkStatus.waiting,
  //     userA: state.currentUserId,
  //     userB: targetUserId,
  //     battleDurationSeconds: durationSeconds,
  //     secondsLeft: 120,
  //   );
  //
  //   return true;
  // }
  // Future<bool> requestPk({
  //   required String targetUserId,
  //   int durationSeconds = 300,
  // }) async {
  //   _logLivePk(
  //     'requestPk call live=${state.liveId} userA=${state.currentUserId} '
  //     'targetUserB=$targetUserId durationSec=$durationSeconds',
  //   );
  //   if (!state.isHost) {
  //     _logLivePk('requestPk blocked: not host');
  //     state = state.copyWith(message: 'Only host can request PK');
  //     return false;
  //   }
  //   if (state.currentUserId == null || state.liveId == null) {
  //     _logLivePk('requestPk blocked: PK setup not ready');
  //     state = state.copyWith(message: 'PK setup not ready');
  //     return false;
  //   }
  //   if (state.isActive) {
  //     _logLivePk(
  //       'requestPk blocked: PK already active status=${state.status.name}',
  //     );
  //     state = state.copyWith(message: 'A PK is already active');
  //     return false;
  //   }
  //
  //   final res = await _apiClient.emitPkRequestLive(
  //     liveId: state.liveId!,
  //     userA: state.currentUserId!,
  //     userB: targetUserId,
  //     duration: durationSeconds,
  //   );
  //
  //   final ok = _pkEmitAckOk(res);
  //   _logLivePk('requestPk ack raw=$res parsed_ok=$ok');
  //   if (ok && res != null) {
  //     final r = Map<String, dynamic>.from(res);
  //     state = state.copyWith(
  //       status: LivePkStatus.waiting,
  //       pkUid: r['pk_uid']?.toString() ?? state.pkUid,
  //       userA: livePkNormalizeUserId(state.currentUserId),
  //       userB: livePkNormalizeUserId(targetUserId),
  //       scoreA: 0,
  //       scoreB: 0,
  //       battleDurationSeconds: durationSeconds,
  //       // Lobby timer comes from `pk:wait_tick` (~120s), not battle length.
  //       secondsLeft: null,
  //       message: r['message']?.toString() ?? 'PK request sent',
  //       inviteAcceptedLocally: false,
  //       peerAcceptedInvite: false,
  //       hasReceivedWaitTick: false,
  //       totalMyPkGiftValue: 0,
  //     );
  //     _logPkSnapshot('after_requestPk_ok', state);
  //   } else {
  //     state = state.copyWith(
  //       message: res?['message']?.toString() ?? 'PK request failed',
  //     );
  //     _logLivePk('requestPk failed msg=${state.message}');
  //     _logPkSnapshot('after_requestPk_fail', state);
  //   }
  //   return ok;
  // }

  Future<bool> acceptPk() async {
    var pkUid = state.pkUid;
    final me = state.currentUserId;
    final lid = state.liveId;
    final inviterLive = state.inviterLiveId;
    _logLivePk(
      'acceptPk start me=$me liveId=$lid inviterLive=$inviterLive pkUid=$pkUid '
      'status=${state.status} isUserB=${state.isCurrentUserB} '
      'inviteAccepted=${state.inviteAcceptedLocally}',
    );
    pkUid = await _resolvePkUidForAccept(pkUid);
    if (pkUid == null || pkUid.isEmpty) {
      _logLivePk('acceptPk aborted: missing pk_uid');
      state = state.copyWith(
        message:
            'No PK invite to accept (missing pk_uid — server should send it in pk_join_invite or pk:invite)',
      );
      return false;
    }
    Map<String, dynamic>? res;
    try {
      res = await _apiClient
          .emitPkAcceptLive(pkUid: pkUid)
          .timeout(
            const Duration(seconds: 25),
            onTimeout: () {
              _logLivePk(
                'acceptPk TIMEOUT (>25s) — socket ack not received for ${ApiConfig.pkAcceptLiveEvent}',
              );
              return null;
            },
          );
    } catch (e, st) {
      _logLivePk('acceptPk exception: $e\n$st');
      state = state.copyWith(message: 'PK accept error');
      return false;
    }
    _logLivePk('acceptPk ack: $res');
    final ok = _pkAcceptAckLooksSuccessful(res) || _pkEmitAckOk(res);
    if (ok) {
      final ack = _flattenPkEventMap(res);
      final nested = ack['data'];
      final fromData = nested is Map
          ? _flattenPkEventMap(nested)
          : ack;
      final bd = _scheduledBattleSecondsFromMap(fromData) ??
          _scheduledBattleSecondsFromMap(ack);
      final ackPkUid = _readPkUidFromMap(fromData) ?? _readPkUidFromMap(ack);
      state = state.copyWith(
        pkUid: ackPkUid ?? pkUid,
        userA: _readUserA(fromData) ?? _readUserA(ack) ?? state.userA,
        message:
            ack['message']?.toString() ?? 'PK accepted. Waiting for start...',
        inviteAcceptedLocally: true,
        battleDurationSeconds: bd ?? state.battleDurationSeconds,
      );
      _logLivePk(
        'acceptPk success inviteAcceptedLocally=true battleDurationSeconds=${state.battleDurationSeconds}',
      );
      _logPkSnapshot('after_acceptPk_ok', state);
    } else {
      final msg = res == null
          ? 'PK accept failed (no response — timeout or disconnect)'
          : (res['message']?.toString() ?? 'PK accept failed');
      _logLivePk('acceptPk failed parsed_ok=false message=$msg');
      state = state.copyWith(message: msg);
      _logPkSnapshot('after_acceptPk_fail', state);
    }
    return ok;
  }

  /// True when emit-with-ack succeeded or returned a usable `pk_uid` without error.
  static bool _pkEmitAckOk(Map<String, dynamic>? res) {
    if (res == null) return false;
    if (_pkAcceptAckLooksSuccessful(res)) return true;
    final m = _flattenPkEventMap(res);
    final pk = m['pk_uid']?.toString();
    return pk != null &&
        pk.isNotEmpty &&
        m['error'] == null &&
        m['status'] != false &&
        m['success'] != false;
  }

  /// Socket ack for `pk:accept` / `pk:reject` — e.g. `{ status: true, data: result }`.
  static bool _pkAcceptAckLooksSuccessful(Map<String, dynamic>? res) {
    if (res == null) return false;
    final root = Map<String, dynamic>.from(res);
    final rootStatus = root['status'];
    if (rootStatus == true || rootStatus == 1 || rootStatus == 1.0) return true;
    if (rootStatus == false || rootStatus == 0 || rootStatus == 0.0) {
      return false;
    }
    Map<String, dynamic> map = root;
    final nested = map['data'];
    if (nested is Map &&
        map['success'] == null &&
        map['ok'] == null) {
      map = Map<String, dynamic>.from(nested);
    }
    if (map['error'] != null) return false;
    final msg = map['message']?.toString().toLowerCase();
    if (msg == 'error' || msg == 'failed') return false;
    final s = map['status'];
    final su = map['success'];
    if (s == true || s == 1 || s == 1.0) return true;
    if (s == false || s == 0 || s == 0.0) return false;
    if (su == true || su == 1 || su == 1.0) return true;
    if (su == false || su == 0 || su == 0.0) return false;
    if (map['ok'] == true) return true;
    final code = _toInt(map['code']);
    if (code != null && code >= 200 && code < 300) return true;
    return false;
  }

  /// If invite had no [pk_uid], resolve inviter then `pk:request_live` → `pk_uid`.
  Future<String?> _resolvePkUidForAccept(String? current) async {
    if (current != null && current.isNotEmpty) return current;
    final invLive = state.inviterLiveId ?? state.liveId;
    final me = state.currentUserId;
    if (invLive == null || invLive.isEmpty || me == null || me.isEmpty) {
      return current;
    }

    var userA = livePkNormalizeUserId(state.userA);
    if (userA == null || userA.isEmpty) {
      userA = await _fetchHostUserIdForLive(invLive, excludeUserId: me);
      if (userA != null && mounted) {
        state = state.copyWith(userA: userA);
        _logLivePk('acceptPk: inviter userA=$userA (from live $invLive users)');
      }
    }
    if (userA == null || userA.isEmpty || livePkUserIdsMatch(userA, me)) {
      _logLivePk(
        'acceptPk: cannot resolve inviter userA for live=$invLive (need backend inviterId in pk_join_invite)',
      );
      return current;
    }

    _logLivePk(
      'acceptPk: no pk_uid — trying ${ApiConfig.pkRequestLiveEvent} live=$invLive A=$userA B=$me',
    );
    final req = await _apiClient.emitPkRequestLive(
      liveId: invLive,
      userA: userA,
      userB: me,
    );
    final flat = _flattenPkEventMap(req);
    final uid = _readPkUidFromMap(flat);
    if (uid != null) {
      _logLivePk('acceptPk: resolved pk_uid=$uid from request_live ack');
      if (mounted) {
        state = state.copyWith(pkUid: uid);
      }
    } else {
      _logLivePk('acceptPk: request_live ack had no pk_uid: $flat');
    }
    return uid ?? current;
  }

  Future<bool> rejectPk() async {
    final pkUid = state.pkUid;
    _logLivePk('rejectPk pkUid=$pkUid');
    if (pkUid == null || pkUid.isEmpty) {
      _logLivePk('rejectPk: no pk_uid — clearing local invite only');
      clearPkState();
      return true;
    }
    final res = await _apiClient.socketService.emitPkRejectLive(pkUid: pkUid);
    final ok = _pkEmitAckOk(res);
    _logLivePk('rejectPk ack=$res parsed_ok=$ok');
    if (ok) {
      clearPkState();
    } else {
      state = state.copyWith(
        message: res?['message']?.toString() ?? 'PK reject failed',
      );
      _logPkSnapshot('after_rejectPk_fail', state);
    }
    return ok;
  }

  /// [pk:gift_live] only — not live `gift` / not chat. [team] is `A` or `B` (challenger vs opponent).
  /// [giftCatalogId] — room gift list id so peers show the same art, not the first item with that price.
  Future<bool> sendPkGiftToTeam({
    required String team,
    required int giftValue,
    int? giftCatalogId,
  }) async {
    if (!state.canSendPkGifts) return false;
    if (state.liveId == null) return false;
    if (giftValue <= 0) return false;
    final t = team.trim().toUpperCase();
    if (t != 'A' && t != 'B') return false;
    final current = livePkNormalizeUserId(state.currentUserId);
    final userA = livePkNormalizeUserId(state.userA);
    final userB = livePkNormalizeUserId(state.userB);
    final myTeam =
        current != null && userA != null && livePkUserIdsMatch(current, userA)
        ? 'A'
        : (current != null &&
                  userB != null &&
                  livePkUserIdsMatch(current, userB)
              ? 'B'
              : null);
    if (myTeam == null || myTeam != t) {
      _logLivePk(
        'pk:gift_live blocked team mismatch myTeam=$myTeam requested=$t',
      );
      return false;
    }
    // Mark before network so a fast [pk:score_update] on this device is deduped vs local sheet anim.
    _markLocalPkVfxForScoreEcho(giftValue, t);
    _logLivePk(
      'emit pk:gift_live: { live_id: ${state.liveId}, team: $t, gift_value: $giftValue }',
    );
    final int? senderId = int.tryParse(current ?? '');
    final int? receiverId = int.tryParse(
      t == 'A' ? (userA ?? '') : (userB ?? ''),
    );
    final res = await _apiClient.emitPkGiftLive(
      liveId: state.liveId!,
      team: t,
      giftValue: giftValue,
      senderId: senderId,
      receiverId: receiverId,
      giftId: giftCatalogId,
    );
    if (res == null || !_pkGiftAckLooksSuccessful(res)) {
      _logLivePk('pk:gift_live ack not ok: $res');
      _clearLocalPkVfxMark();
      return false;
    }
    _applyPkScoresFromGiftAck(res, team: t, addedValue: giftValue);
    // When server does not fan-out pk:score_update to the other client, this syncs the throw
    // for everyone in the same live via livechat:send (opponent + viewers).
    try {
      final u = state.currentUserId;
      final lid = state.liveId;
      if (u != null && u.isNotEmpty && lid != null && lid.isNotEmpty) {
        final msg = giftCatalogId != null
            ? '{"g":$giftValue,"t":"$t","i":$giftCatalogId}'
            : '{"g":$giftValue,"t":"$t"}';
        _apiClient.emitLiveChatSend(
          userId: u,
          liveId: lid,
          message: msg,
          type: 'pk_gift_vfx',
        );
      }
    } catch (e) {
      _logLivePk('pk_gift_vfx livechat sync skipped: $e');
    }
    state = state.copyWith(
      totalMyPkGiftValue: state.totalMyPkGiftValue + giftValue,
    );
    return true;
  }

  void _clearLocalPkVfxMark() {
    _localPkVfxAt = null;
    _localPkVfxValue = null;
    _localPkVfxTeam = null;
  }

  /// Stops a second throw when [pk:score_update] re-broadcasts the same send (echo to sender).
  void _markLocalPkVfxForScoreEcho(int giftValue, String team) {
    _localPkVfxValue = giftValue;
    _localPkVfxAt = DateTime.now();
    _localPkVfxTeam = team.toUpperCase();
  }

  /// When server only sends [red/blue] scores, use one-sided point gain as coin value (match catalog).
  static int? _inferPkGiftValueFromOneSidedDelta(int dA, int dB) {
    if (dA <= 0 && dB <= 0) {
      return null;
    }
    if (dA > 0 && dB > 0) {
      return null;
    }
    final v = dA > 0 ? dA : dB;
    if (v <= 0 || v > 1000000) {
      return null;
    }
    return v;
  }

  bool _shouldSuppressRemotePkGiftVfx(
    int giftValue,
    int? senderId, {
    String? scoreDeltaTeam,
  }) {
    final me = state.currentUserId;
    final int? meId = me == null || me.isEmpty ? null : int.tryParse(me);
    if (meId != null && senderId != null && senderId != meId) {
      return false;
    }
    if (_localPkVfxValue != giftValue || _localPkVfxAt == null) {
      return false;
    }
    if (DateTime.now().difference(_localPkVfxAt!) >=
        const Duration(milliseconds: 4000)) {
      return false;
    }
    if (scoreDeltaTeam != null &&
        _localPkVfxTeam != null &&
        scoreDeltaTeam != _localPkVfxTeam) {
      return false;
    }
    // Same [giftValue] in short window, same team delta (or server echo dA==dB==0) → skip duplicate.
    // Do not hard-suppress only by senderId; sender device may rely on this remote event for visible throw.
    return true;
  }

  static int? _parsePkGiftValueFromMap(Map<String, dynamic> map) {
    int? d(Map<String, dynamic> m) => _toInt(
      m['gift_value'] ??
          m['giftValue'] ??
          m['last_gift_value'] ??
          m['lastGiftValue'] ??
          m['last_gold'] ??
          m['amount'] ??
          m['value'],
    );
    int? v = d(map);
    v ??= map['data'] is Map
        ? d(Map<String, dynamic>.from(map['data']! as Map))
        : null;
    if (v == null && map['scores'] is Map) {
      v = d(Map<String, dynamic>.from(map['scores']! as Map));
    }
    if (v != null && v > 0) {
      return v;
    }
    return null;
  }

  static int? _parsePkSenderId(Map<String, dynamic> map) {
    int? one(Map<String, dynamic> m) => _toInt(
      m['sender_id'] ??
          m['senderId'] ??
          m['user_id'] ??
          m['userId'] ??
          m['from_user_id'] ??
          m['fromUserId'] ??
          m['gifter_id'] ??
          m['gifterId'],
    );
    return one(map) ??
        (map['data'] is Map
            ? one(Map<String, dynamic>.from(map['data']! as Map))
            : null);
  }

  static int? _parsePkGiftCatalogIdFromMap(Map<String, dynamic> map) {
    int? id(Map<String, dynamic> m) => _toInt(
      m['gift_id'] ??
          m['giftId'] ??
          m['catalog_id'] ??
          m['catalogId'] ??
          m['room_gift_id'] ??
          m['roomGiftId'],
    );
    int? v = id(map);
    v ??= map['data'] is Map
        ? id(Map<String, dynamic>.from(map['data']! as Map))
        : null;
    if (v != null && v > 0) {
      return v;
    }
    return null;
  }

  /// Int / bool / missing error — many backends use `status: 1`.
  static bool _pkGiftAckLooksSuccessful(Map<String, dynamic>? res) {
    if (res == null) return false;
    if (res['error'] != null) {
      return false;
    }
    final msg = res['message']?.toString().toLowerCase();
    if (msg == 'error' || msg == 'failed') return false;
    final s = res['status'];
    final su = res['success'];
    if (s == true || s == 1 || s == 1.0) return true;
    if (s == false || s == 0) return false;
    if (su == true || su == 1) return true;
    if (su == false || su == 0) return false;
    if (res['ok'] == true) return true;
    // If server returns scores only, treat as success
    if (res['scores'] is Map) return true;
    if (res['red'] != null || res['blue'] != null) return true;
    return true;
  }

  void _applyPkScoresFromGiftAck(
    Map<String, dynamic> res, {
    required String team,
    required int addedValue,
  }) {
    var newA = state.scoreA;
    var newB = state.scoreB;
    bool hasAuthoritativeScore = false;
    if (res['scores'] is Map) {
      final sc = Map<String, dynamic>.from(res['scores'] as Map);
      final a = _toInt(sc['red'] ?? sc['score_a'] ?? sc['scoreA']);
      final b = _toInt(sc['blue'] ?? sc['score_b'] ?? sc['scoreB']);
      if (a != null || b != null) hasAuthoritativeScore = true;
      if (a != null) {
        newA = a;
      }
      if (b != null) {
        newB = b;
      }
    }
    if (!hasAuthoritativeScore) {
      final a = _toInt(res['red'] ?? res['score_a'] ?? res['scoreA']);
      final b = _toInt(res['blue'] ?? res['score_b'] ?? res['scoreB']);
      if (a != null || b != null) hasAuthoritativeScore = true;
      if (a != null) {
        newA = a;
      }
      if (b != null) {
        newB = b;
      }
    }
    if (!hasAuthoritativeScore) {
      _logLivePk(
        'pk:gift_live ack had no score map; keeping local score ${state.scoreA}-${state.scoreB} '
        'and waiting for server pk:score_update for cross-device consistency',
      );
      return;
    }
    state = state.copyWith(scoreA: newA, scoreB: newB);
    _logLivePk(
      'pk scores after gift ack: $newA - $newB (authoritative server score)',
    );
  }

  Future<bool> sendPkGift({required int giftValue}) async {
    final t = _resolveTeamForCurrentUser();
    if (t == null) return false;
    return sendPkGiftToTeam(team: t, giftValue: giftValue);
  }

  void clearPkState() {
    _logLivePk('clearPkState()');
    _clearLocalPkVfxMark();
    state = state.copyWith(
      status: LivePkStatus.idle,
      scoreA: 0,
      scoreB: 0,
      secondsLeft: null,
      clearPkIdentity: true,
      clearWinner: true,
      clearMessage: true,
      inviteAcceptedLocally: false,
    );
    _logPkSnapshot('after_clearPkState', state);
  }

  String? _resolveTeamForCurrentUser() {
    if (state.currentUserId == null) {
      return null;
    }
    if (livePkUserIdsMatch(state.currentUserId, state.userA)) {
      return 'A';
    }
    if (livePkUserIdsMatch(state.currentUserId, state.userB)) {
      return 'B';
    }
    return null;
  }

  void clearMessage() {
    state = state.copyWith(clearMessage: true);
  }

  void reset({bool clearState = true}) {
    _logLivePk('reset(sessionActive=false clearState=$clearState)');
    _sessionActive = false;
    _clearLocalPkVfxMark();
    _detachListeners();
    if (clearState && mounted) {
      state = LivePkState.initial;
    }
  }

  void activateSession() {
    _sessionActive = true;
  }

  void _detachListeners() {
    _logLivePk('_detachListeners() — removing PK socket handlers');
    final socket = _apiClient.socketService.rawSocket;
    if (socket != null) {
      if (_pkJoinInviteListener != null) {
        socket.off(ApiConfig.pkJoinInviteEvent, _pkJoinInviteListener);
      }
      if (_pkInviteListener != null) {
        socket.off(ApiConfig.pkInviteEvent, _pkInviteListener);
      }
      if (_pkAcceptBroadcastListener != null) {
        socket.off(ApiConfig.pkAcceptEvent, _pkAcceptBroadcastListener);
        socket.off(ApiConfig.pkAcceptLiveEvent, _pkAcceptBroadcastListener);
        socket.off(ApiConfig.pkAcceptedEvent, _pkAcceptBroadcastListener);
      }
      if (_pkWaitTickListener != null) {
        socket.off(ApiConfig.pkWaitTickEvent, _pkWaitTickListener);
      }
      if (_pkStartListener != null) {
        socket.off(ApiConfig.pkStartEvent, _pkStartListener);
      }
      if (_pkRunningTickListener != null) {
        socket.off(ApiConfig.pkRunningTickEvent, _pkRunningTickListener);
      }
      if (_pkScoreUpdateListener != null) {
        socket.off(ApiConfig.pkScoreUpdateEvent, _pkScoreUpdateListener);
      }
      if (_pkScoreListener != null) {
        socket.off(ApiConfig.pkScoreEvent, _pkScoreListener);
      }
      if (_pkEndListener != null) {
        socket.off(ApiConfig.pkEndEvent, _pkEndListener);
      }
      if (_pkRejectedListener != null) {
        socket.off(ApiConfig.pkRejectedEvent, _pkRejectedListener);
      }
      if (_pkTimeoutListener != null) {
        socket.off(ApiConfig.pkTimeoutEvent, _pkTimeoutListener);
      }
      if (_pkCancelledListener != null) {
        socket.off(ApiConfig.pkCancelledEvent, _pkCancelledListener);
      }
      if (_pkGiftHistoryListener != null) {
        socket.off(ApiConfig.pkGiftHistoryEvent, _pkGiftHistoryListener);
      }
    }

    _pkInviteListener = null;
    _pkJoinInviteListener = null;
    _pkAcceptBroadcastListener = null;
    _pkWaitTickListener = null;
    _pkStartListener = null;
    _pkRunningTickListener = null;
    _pkScoreUpdateListener = null;
    _pkScoreListener = null;
    _pkEndListener = null;
    _pkRejectedListener = null;
    _pkTimeoutListener = null;
    _pkCancelledListener = null;
    _pkGiftHistoryListener = null;
    _listenersAttached = false;
  }

  bool _matchesLiveId(Map<String, dynamic> map) {
    final fromPayload = map['live_id']?.toString() ?? map['liveId']?.toString();
    if (fromPayload == null || fromPayload.isEmpty) return true;
    if (state.liveId != null && fromPayload == state.liveId) return true;
    if (state.inviterLiveId != null && fromPayload == state.inviterLiveId) {
      return true;
    }
    if (state.inviteeLiveId != null && fromPayload == state.inviteeLiveId) {
      return true;
    }
    return state.liveId == null &&
        state.inviterLiveId == null &&
        state.inviteeLiveId == null;
  }

  static String? _readPkUidFromMap(Map<String, dynamic> map) {
    final raw =
        map['pk_uid']?.toString() ??
        map['pkUid']?.toString() ??
        map['pk_id']?.toString() ??
        map['pkId']?.toString();
    final t = raw?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  bool _samePk(dynamic pkUid) {
    if (state.pkUid == null || state.pkUid!.isEmpty) return true;
    return pkUid?.toString() == state.pkUid;
  }

  /// Host often has [pk_uid] first; co-host can be one tick behind. Accept if pk_uid OR live_id matches.
  bool _eventTargetsThisSession(Map<String, dynamic> map) {
    return _samePk(map['pk_uid']) || _matchesLiveId(map);
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) {
      final raw = v.trim();
      if (raw.isEmpty) return null;
      final asInt = int.tryParse(raw);
      if (asInt != null) return asInt;
      final asDouble = double.tryParse(raw);
      if (asDouble != null) return asDouble.round();
    }
    return null;
  }

  static List<LivePkGiftHistoryEntry> _parseGiftHistory(
    Map<String, dynamic> map, {
    required String? userAId,
    required String? userBId,
  }) {
    final raw = map['history'];
    if (raw is! List) return const [];
    final ua = livePkNormalizeUserId(userAId);
    final ub = livePkNormalizeUserId(userBId);
    final out = <LivePkGiftHistoryEntry>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final senderId = _toInt(
        m['sender_id'] ?? m['senderId'] ?? m['user_id'] ?? m['userId'],
      );
      final receiverId = _toInt(
        m['receiver_id'] ?? m['receiverId'] ?? m['to_user_id'] ?? m['toUserId'],
      );
      final senderName =
          (m['sender_name'] ?? m['senderName'] ?? m['name'] ?? 'Unknown')
              .toString();
      final giftName = (m['gift_name'] ?? m['giftName'] ?? m['name'] ?? 'Gift')
          .toString();
      final giftValue =
          _toInt(m['gift_value'] ?? m['giftValue'] ?? m['value']) ?? 0;
      final senderImage = (m['sender_image'] ?? m['senderImage'])?.toString();
      final giftImage = (m['gift_image'] ?? m['giftImage'])?.toString();
      String? team = m['team']?.toString();
      team = team?.trim().toUpperCase();
      if (team != 'A' && team != 'B') {
        final senderNorm = livePkNormalizeUserId(senderId?.toString());
        final receiverNorm = livePkNormalizeUserId(receiverId?.toString());
        if (senderNorm != null &&
            ua != null &&
            livePkUserIdsMatch(senderNorm, ua)) {
          team = 'A';
        } else if (senderNorm != null &&
            ub != null &&
            livePkUserIdsMatch(senderNorm, ub)) {
          team = 'B';
        } else if (receiverNorm != null &&
            ua != null &&
            livePkUserIdsMatch(receiverNorm, ua)) {
          team = 'A';
        } else if (receiverNorm != null &&
            ub != null &&
            livePkUserIdsMatch(receiverNorm, ub)) {
          team = 'B';
        }
      }
      out.add(
        LivePkGiftHistoryEntry(
          id: _toInt(m['id']),
          senderId: senderId,
          receiverId: receiverId,
          team: team,
          senderImage: senderImage,
          giftImage: giftImage,
          senderName: senderName,
          giftName: giftName,
          giftValue: giftValue,
        ),
      );
    }
    return out;
  }

  /// Picks battle length from invite root vs nested `data` (some APIs put 120s wait on root and real PK length inside `data`).
  static int? _scheduledBattleSecondsFromInviteEvent(dynamic data) {
    final root = _toMap(data);
    Map<String, dynamic>? nestedData;
    final raw = root['data'];
    if (raw is Map) nestedData = Map<String, dynamic>.from(raw);
    final fromRoot = _scheduledBattleSecondsFromMap(root);
    final fromNested = nestedData != null
        ? _scheduledBattleSecondsFromMap(nestedData)
        : null;
    if (fromRoot != null && fromNested != null) {
      return fromRoot >= fromNested ? fromRoot : fromNested;
    }
    return fromRoot ?? fromNested;
  }

  /// Host-selected battle length from invite / accept ACK (seconds).
  static int? _scheduledBattleSecondsFromMap(Map<String, dynamic> map) {
    final ds = _toInt(
      map['duration_seconds'] ??
          map['durationSeconds'] ??
          map['battle_duration'] ??
          map['battleDuration'] ??
          map['pk_duration'] ??
          map['total_seconds'],
    );
    if (ds != null && ds > 0) return ds;
    final dm = _toInt(map['duration_minutes'] ?? map['durationMinutes']);
    if (dm != null && dm > 0) return dm * 60;
    final d = _toInt(map['duration']);
    if (d == null || d <= 0) return null;
    if (d >= 180) return d;
    if (d <= 60) return d * 60;
    return d;
  }

  /// [pk:invite] countdown (accept / wait). Do not read [duration] — backends often put battle length or 120s there.
  static int? _inviteCountdownSeconds(Map<String, dynamic> map, LivePkState s) {
    final w =
        _toInt(map['wait_seconds']) ??
        _toInt(map['waitSeconds']) ??
        _toInt(map['invite_timeout']) ??
        _toInt(map['invite_timeout_seconds']);
    if (w != null) return w;
    final tick = _toInt(map['seconds_left'] ?? map['secondsLeft']);
    if (tick != null) return tick;
    return s.secondsLeft;
  }

  /// [pk:start] battle timer: prefer explicit seconds; bare [duration] may be minutes (5–60) or seconds (61+).
  static int? _battleSecondsFromPayload(Map<String, dynamic> map) {
    final sl = _toInt(map['seconds_left'] ?? map['secondsLeft']);
    if (sl != null) return sl;
    final ds = _toInt(
      map['duration_seconds'] ??
          map['durationSeconds'] ??
          map['battle_duration'] ??
          map['battleDuration'],
    );
    if (ds != null) return ds;
    final d = _toInt(map['duration']);
    if (d == null) return null;
    // Typical PK picks are 5/10/15 min; servers often send minutes only. Sub‑minute battles use seconds (61+).
    if (d >= 180) return d;
    if (d <= 60) return d * 60;
    return d;
  }

  /// Like voice party [handlePkScoreUpdate]: prefer nested `scores`, else read red/blue (and
  /// user-id keys) from the event root — live `pk:end` / `pk:score` sometimes omit nesting.
  static int? _pickRedScore(Map<String, dynamic> c, String? userAId) {
    final keyCandidates = <int?>[
      _toInt(c['red']),
      _toInt(c['score_a']),
      _toInt(c['scoreA']),
      _toInt(c['A']),
      _toInt(c['a']),
      _toInt(c['team_a']),
      _toInt(c['teamA']),
    ].whereType<int>().toList();
    if (keyCandidates.isNotEmpty) {
      // Some payloads send both {red:0, A:3000}; use highest non-null.
      keyCandidates.sort();
      return keyCandidates.last;
    }
    if (userAId == null || userAId.isEmpty) return null;
    return _toInt(c[userAId]) ?? _toInt(c[userAId.toString()]);
  }

  static int? _pickBlueScore(Map<String, dynamic> c, String? userBId) {
    final keyCandidates = <int?>[
      _toInt(c['blue']),
      _toInt(c['score_b']),
      _toInt(c['scoreB']),
      _toInt(c['B']),
      _toInt(c['b']),
      _toInt(c['team_b']),
      _toInt(c['teamB']),
    ].whereType<int>().toList();
    if (keyCandidates.isNotEmpty) {
      // Some payloads send both {blue:0, B:3000}; use highest non-null.
      keyCandidates.sort();
      return keyCandidates.last;
    }
    if (userBId == null || userBId.isEmpty) return null;
    return _toInt(c[userBId]) ?? _toInt(c[userBId.toString()]);
  }

  static (int scoreA, int scoreB) _scoresFromPkPayload(
    Map<String, dynamic> map, {
    required int previousA,
    required int previousB,
    String? userAId,
    String? userBId,
  }) {
    final nested = map['scores'] is Map
        ? Map<String, dynamic>.from(map['scores'] as Map)
        : <String, dynamic>{};

    int? a = _pickRedScore(nested, userAId) ?? _pickRedScore(map, userAId);
    int? b = _pickBlueScore(nested, userBId) ?? _pickBlueScore(map, userBId);
    final histA = _sumGiftHistoryForTeam(map, 'A');
    final histB = _sumGiftHistoryForTeam(map, 'B');
    if (histA > (a ?? 0)) {
      a = histA;
    }
    if (histB > (b ?? 0)) {
      b = histB;
    }
    return (a ?? previousA, b ?? previousB);
  }

  static int _sumGiftHistoryForTeam(Map<String, dynamic> map, String team) {
    final raw = map['history'];
    if (raw is! List) return 0;
    final wanted = team.trim().toUpperCase();
    var total = 0;
    for (final item in raw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final t = m['team']?.toString().trim().toUpperCase();
      if (t != wanted) continue;
      total += _toInt(m['gift_value'] ?? m['giftValue'] ?? m['value']) ?? 0;
    }
    return total;
  }

  static Map<String, dynamic> _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  /// Many backends nest fields under `data` / `payload`. Merge nested maps so `duration`, `pk_uid`, etc. resolve.
  static Map<String, dynamic> _flattenPkEventMap(dynamic data) {
    final root = _toMap(data);
    final merged = Map<String, dynamic>.from(root);
    void pullIn(dynamic nested) {
      if (nested is! Map) return;
      final n = Map<String, dynamic>.from(nested);
      for (final e in n.entries) {
        if (!merged.containsKey(e.key) || merged[e.key] == null) {
          merged[e.key] = e.value;
        }
      }
    }

    pullIn(root['data']);
    pullIn(root['payload']);
    pullIn(root['body']);
    return merged;
  }

  static String? _readUserA(Map<String, dynamic> map) {
    final raw =
        map['userA']?.toString() ??
        map['user_a']?.toString() ??
        map['userAId']?.toString() ??
        map['user_a_id']?.toString();
    return livePkNormalizeUserId(raw);
  }

  static String? _readUserB(Map<String, dynamic> map) {
    final raw =
        map['userB']?.toString() ??
        map['user_b']?.toString() ??
        map['userBId']?.toString() ??
        map['user_b_id']?.toString();
    return livePkNormalizeUserId(raw);
  }

  /// Battle end on pk:timeout (e.g. "PK expired") — not only [LivePkStatus.started], in case [pk:start] was missed.
  static bool _shouldEndLivePkOnTimeout(
    LivePkState s,
    Map<String, dynamic> map,
  ) {
    if (s.status == LivePkStatus.started) return true;
    if (s.status == LivePkStatus.ended) return false;
    final msg = (map['message'] as String?)?.toLowerCase() ?? '';
    if (!msg.contains('expired')) return false;
    if (s.pkUid == null || s.userA == null || s.userB == null) return false;
    if (s.status == LivePkStatus.invited) return false;
    if (s.status == LivePkStatus.waiting) {
      return s.inviteAcceptedLocally || (s.scoreA + s.scoreB) > 0;
    }
    return false;
  }

  static String? _resolveWinnerUserId({
    required Map<String, dynamic> payload,
    required String? userAId,
    required String? userBId,
    required int scoreA,
    required int scoreB,
  }) {
    final aNorm = livePkNormalizeUserId(userAId);
    final bNorm = livePkNormalizeUserId(userBId);

    dynamic winnerRaw =
        payload['winner_id'] ??
        payload['winnerId'] ??
        payload['winning_user_id'] ??
        payload['winningUserId'] ??
        payload['winner'];

    if (winnerRaw is Map) {
      winnerRaw =
          winnerRaw['id'] ??
          winnerRaw['user_id'] ??
          winnerRaw['userId'] ??
          winnerRaw['winner_id'] ??
          winnerRaw['winnerId'];
    }

    final winner = winnerRaw?.toString().trim();
    if (winner != null && winner.isNotEmpty) {
      final normalized = winner.toLowerCase();
      if (normalized == 'red' || normalized == 'a' || normalized == 'team_a') {
        return aNorm;
      }
      if (normalized == 'blue' || normalized == 'b' || normalized == 'team_b') {
        return bNorm;
      }
      if (aNorm != null && livePkUserIdsMatch(winner, aNorm)) {
        return aNorm;
      }
      if (bNorm != null && livePkUserIdsMatch(winner, bNorm)) {
        return bNorm;
      }
      return livePkNormalizeUserId(winner);
    }

    if (scoreA > scoreB) {
      return aNorm;
    }
    if (scoreB > scoreA) {
      return bNorm;
    }
    return null;
  }

  @override
  void dispose() {
    _sessionActive = false;
    _detachListeners();
    super.dispose();
  }
}
