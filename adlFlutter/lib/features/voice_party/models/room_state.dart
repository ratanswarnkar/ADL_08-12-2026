import 'package:flutter/cupertino.dart';

import 'blocked_user.dart';
import 'room.dart';
import 'room_member.dart';

class RoomState {
  final Room? room;
  final List<RoomMember> members;
  final List<BlockedUser> blockedUsers;
  final bool isJoining;
  final bool isJoined;
  final String? errorMessage;
  final int? currentUserId;
  final int? currentUserPosition;
  final Map<int, bool> lockedPositions; // position -> locked status

  const RoomState({
    this.room,
    this.members = const [],
    this.blockedUsers = const [],
    this.isJoining = false,
    this.isJoined = false,
    this.errorMessage,
    this.currentUserId,
    this.currentUserPosition,
    this.lockedPositions = const {},
  });

  RoomState copyWith({
    Room? room,
    List<RoomMember>? members,
    List<BlockedUser>? blockedUsers,
    bool? isJoining,
    bool? isJoined,
    Object? errorMessage = _kNoValue,
    int? currentUserId,
    int? currentUserPosition,
    Map<int, bool>? lockedPositions,
  }) {
    return RoomState(
      room: room ?? this.room,
      members: members ?? this.members,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      isJoining: isJoining ?? this.isJoining,
      isJoined: isJoined ?? this.isJoined,
      errorMessage: identical(errorMessage, _kNoValue)
          ? this.errorMessage
          : errorMessage as String?,
      currentUserId: currentUserId ?? this.currentUserId,
      currentUserPosition: currentUserPosition ?? this.currentUserPosition,
      lockedPositions: lockedPositions ?? this.lockedPositions,
    );
  }

  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;

  RoomMember? getCurrentUserMember() {
    if (currentUserId == null) return null;
    try {
      return members.firstWhere(
        (member) => member.userId == currentUserId && member.leftAt == null,
      );
    } catch (e) {
      // User not found in members list (might be joining or not yet added)
      return null;
    }
  }

  bool isCurrentUserHost() {
    return room?.hostId == currentUserId;
  }

  bool isCurrentUserAdmin() {
    final member = getCurrentUserMember();
    return member != null && member.role.toLowerCase() == 'admin';
  }

  bool isCurrentUserOwner() {
    final member = getCurrentUserMember();
    return member != null && member.role.toLowerCase() == 'owner';
  }

  /// Check if a given member is host (either by hostId or role)
  bool isMemberHost(RoomMember member) {
    return (room?.hostId == member.userId) || member.role.toLowerCase() == 'host';
  }

  /// Check if a given member is admin (role-based, excluding hosts)
  bool isMemberAdmin(RoomMember member) {
    return member.role.toLowerCase() == 'admin' && !isMemberHost(member);
  }

  /// Check if a given member is owner (role-based)
  bool isMemberOwner(RoomMember member) {
    return member.role.toLowerCase() == 'owner';
  }

  /// True if current user is host or has admin role (for host-level actions).
  bool isCurrentUserHostOrAdmin() {
    if (room?.hostId == currentUserId) return true;
    return isCurrentUserAdmin();
  }

  /// Privilege rank for moderation. Higher can act on lower only.
  /// host (3) > owner (2) > admin (1) > listener (0)
  int memberPrivilegeRank(RoomMember member) {
    if (isMemberHost(member)) return 3;
    final role = member.role.toLowerCase();
    if (role == 'owner') return 2;
    if (role == 'admin') return 1;
    return 0;
  }

  int currentUserPrivilegeRank() {
    if (isCurrentUserHost()) return 3;
    final member = getCurrentUserMember();
    if (member == null) return 0;
    return memberPrivilegeRank(member);
  }

  RoomMember? memberByUserId(int userId) {
    try {
      return members.firstWhere(
        (member) => member.userId == userId && member.leftAt == null,
      );
    } catch (_) {
      return null;
    }
  }

  bool isUserBlocked(int userId) {
    return blockedUsers.any((blocked) => blocked.userId == userId);
  }

  /// Host/admin can block a strictly lower-ranked member. Same or higher rank is not allowed.
  bool canCurrentUserBlock(int targetUserId) {
    if (currentUserId == null || currentUserId == targetUserId) return false;
    if (!isCurrentUserHostOrAdmin()) return false;
    if (isUserBlocked(targetUserId)) return false;
    final target = memberByUserId(targetUserId);
    if (target == null) return false;
    return currentUserPrivilegeRank() > memberPrivilegeRank(target);
  }

  bool canCurrentUserUnblock() {
    return isCurrentUserHostOrAdmin();
  }

  /// True if current user can control room media (music/video playback).
  /// Matches privileged roles in the participant list: room owner, host, owner, or admin.
  bool canCurrentUserControlMedia() {
    if (room?.hostId == currentUserId) return true;
    final member = getCurrentUserMember();
    if (member == null) return false;
    return isMemberHost(member) ||
        isMemberOwner(member) ||
        isMemberAdmin(member);
  }

  bool isCurrentUserOnMic() {
    final member = getCurrentUserMember();
    return member?.isOnMic ?? false;
  }

  /// Get members who are currently on mic (unmuted)
  List<RoomMember> getMembersOnMic() {
    return members
        .where((member) => member.isOnMic && member.leftAt == null)
        .toList()
      ..sort((a, b) => (a.micPosition ?? 999).compareTo(b.micPosition ?? 999));
  }

  /// Get members who are sitting on seats (have a mic_position)
  /// This includes both muted and unmuted users
  List<RoomMember> getMembersOnSeats() {
    return members
        .where((member) => member.micPosition != null && member.leftAt == null)
        .toList()
      ..sort((a, b) => (a.micPosition ?? 999).compareTo(b.micPosition ?? 999));
  }

  List<RoomMember> getListeners() {
    // Listeners are users who don't have a mic_position (not on any seat)
    return members
        .where((member) => member.micPosition == null && member.leftAt == null)
        .toList();
  }

  /// Get members who are in the queue (mic_position is null and isQueued is true)
  List<RoomMember> getQueuedMembers() {
    debugPrint("updateing getQueuedMembers");
    return members
        .where((member) =>
            member.micPosition == null &&
            member.leftAt == null &&
            member.isQueued)
        .toList();
  }

  int? getNextAvailablePosition() {
    // Check positions occupied by members on seats (not just on mic)
    final occupiedPositions = getMembersOnSeats()
        .map((m) => m.micPosition)
        .whereType<int>()
        .toSet();
    for (int i = 1; i <= (room?.maxUsers ?? 10); i++) {
      // Skip if position is occupied or locked
      if (!occupiedPositions.contains(i) && !isPositionLocked(i)) {
        return i;
      }
    }
    return null;
  }

  /// Check if a position is locked
  bool isPositionLocked(int position) {
    return lockedPositions[position] == true;
  }

  /// Check if a position is available (not occupied and not locked)
  bool isPositionAvailable(int position) {
    if (isPositionLocked(position)) return false;
    final occupiedPositions = getMembersOnSeats()
        .map((m) => m.micPosition)
        .whereType<int>()
        .toSet();
    return !occupiedPositions.contains(position);
  }
}

const _kNoValue = Object();

