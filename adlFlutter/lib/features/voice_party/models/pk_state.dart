import '../models/gift_received.dart';

/// Current PK (1v1/4v4) state for the room.
enum PkStatus { none, invited, started, ended }

class PkState {
  final PkStatus status;
  final String? pkUid;
  final int? userAId;
  final String? userAName;
  final String? userAAvatar;
  final int? userBId;
  final String? userBName;
  final String? userBAvatar;
  final int scoreA;
  final int scoreB;
  final int? durationMinutes;

  /// Seconds left on invite wait (pk:wait_tick or initial from invite wait_seconds).
  final int? secondsLeft;

  /// User id who initiated the PK (from pk:invite "from"). When currentUser == from and is userA/userB, auto-accept, no buttons.
  final int? fromUserId;

  /// Last 3 gift senders for userA (for displaying avatars).
  final List<GiftSenderData> recentGiftSendersA;

  /// Last 3 gift senders for userB (for displaying avatars).
  final List<GiftSenderData> recentGiftSendersB;

  /// Winner user id from pk:end (null if draw or not yet ended).
  final int? winnerId;

  const PkState({
    this.status = PkStatus.none,
    this.pkUid,
    this.fromUserId,
    this.userAId,
    this.userAName,
    this.userAAvatar,
    this.userBId,
    this.userBName,
    this.userBAvatar,
    this.scoreA = 0,
    this.scoreB = 0,
    this.durationMinutes,
    this.secondsLeft,
    this.recentGiftSendersA = const [],
    this.recentGiftSendersB = const [],
    this.winnerId,
  });

  static const PkState initial = PkState();

  PkState copyWith({
    PkStatus? status,
    String? pkUid,
    int? fromUserId,
    int? userAId,
    String? userAName,
    String? userAAvatar,
    int? userBId,
    String? userBName,
    String? userBAvatar,
    int? scoreA,
    int? scoreB,
    int? durationMinutes,
    int? secondsLeft,
    List<GiftSenderData>? recentGiftSendersA,
    List<GiftSenderData>? recentGiftSendersB,
    int? winnerId,
  }) {
    return PkState(
      status: status ?? this.status,
      pkUid: pkUid ?? this.pkUid,
      fromUserId: fromUserId ?? this.fromUserId,
      userAId: userAId ?? this.userAId,
      userAName: userAName ?? this.userAName,
      userAAvatar: userAAvatar ?? this.userAAvatar,
      userBId: userBId ?? this.userBId,
      userBName: userBName ?? this.userBName,
      userBAvatar: userBAvatar ?? this.userBAvatar,
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      recentGiftSendersA: recentGiftSendersA ?? this.recentGiftSendersA,
      recentGiftSendersB: recentGiftSendersB ?? this.recentGiftSendersB,
      winnerId: winnerId ?? this.winnerId,
    );
  }

  bool get isActive => status == PkStatus.invited || status == PkStatus.started;
  bool get showInviteDialog => status == PkStatus.invited;
  bool get showPkBattle => status == PkStatus.started;
}
