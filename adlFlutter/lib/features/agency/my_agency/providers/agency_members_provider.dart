import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../profile/providers/local_user_provider.dart';
import '../models/agency_member.dart';
import '../repository/agency_repository.dart';
import 'agency_dashboard_provider.dart';

class AgencyMembersState {
  final int? agencyId;
  final List<AgencyMember> members;
  final bool isLoading;
  final bool isActing;
  final String? error;
  final String? actionMessage;

  const AgencyMembersState({
    this.agencyId,
    this.members = const [],
    this.isLoading = false,
    this.isActing = false,
    this.error,
    this.actionMessage,
  });

  List<AgencyMember> get owners =>
      members.where((m) => m.isOwner && m.isApproved).toList();

  List<AgencyMember> get admins =>
      members.where((m) => m.isAdmin && m.isApproved).toList();

  List<AgencyMember> get hosts =>
      members.where((m) => m.isHost && m.isApproved).toList();

  List<AgencyMember> get pending =>
      members.where((m) => m.isPending).toList();

  List<AgencyMember> get left =>
      members.where((m) => m.isLeft).toList();

  List<AgencyMember> get previewHosts => hosts.take(3).toList();

  bool isCurrentUserOwner(int? currentUserId) {
    if (currentUserId == null) return false;
    return members.any(
      (m) => m.isOwner && m.isApproved && m.userId == currentUserId,
    );
  }

  bool isCurrentUserAdmin(int? currentUserId) {
    if (currentUserId == null) return false;
    return members.any(
      (m) => m.isAdmin && m.isApproved && m.userId == currentUserId,
    );
  }

  /// Owner or admin can view wallet / agency income / withdrawals.
  bool canViewAdminFinancials(int? currentUserId) {
    return isCurrentUserOwner(currentUserId) ||
        isCurrentUserAdmin(currentUserId);
  }

  AgencyMembersState copyWith({
    int? agencyId,
    List<AgencyMember>? members,
    bool? isLoading,
    bool? isActing,
    String? error,
    String? actionMessage,
    bool clearError = false,
    bool clearMessage = false,
  }) {
    return AgencyMembersState(
      agencyId: agencyId ?? this.agencyId,
      members: members ?? this.members,
      isLoading: isLoading ?? this.isLoading,
      isActing: isActing ?? this.isActing,
      error: clearError ? null : (error ?? this.error),
      actionMessage: clearMessage ? null : (actionMessage ?? this.actionMessage),
    );
  }
}

final agencyMembersProvider =
    StateNotifierProvider<AgencyMembersNotifier, AgencyMembersState>((ref) {
      return AgencyMembersNotifier(ref);
    });

class AgencyMembersNotifier extends StateNotifier<AgencyMembersState> {
  final Ref ref;
  final AgencyRepository _repository = AgencyRepository();

  AgencyMembersNotifier(this.ref) : super(const AgencyMembersState());

  Future<void> loadMembers(int agencyId, {bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(
        agencyId: agencyId,
        isLoading: true,
        clearError: true,
        clearMessage: true,
      );
    } else {
      state = state.copyWith(agencyId: agencyId, clearError: true);
    }

    try {
      final response = await _repository.fetchAgencyMembers(agencyId);
      if (response.isSuccess && response.data != null) {
        state = state.copyWith(
          agencyId: agencyId,
          members: response.data!,
          isLoading: false,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.error?.message ?? 'Failed to load agency members',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load agency members',
      );
    }
  }

  Future<void> refresh() async {
    final agencyId = state.agencyId ??
        ref.read(localUserProvider).asData?.value?.agencyId ??
        ref.read(localUserProvider).asData?.value?.myAgency?.id;
    if (agencyId == null || agencyId <= 0) return;
    await loadMembers(agencyId, silent: state.members.isNotEmpty);
  }

  Future<bool> approveJoin({
    required int agencyId,
    required int targetUserId,
  }) async {
    state = state.copyWith(
      isActing: true,
      clearError: true,
      clearMessage: true,
    );
    try {
      final response = await _repository.approveJoinRequest(
        agencyId: agencyId,
        targetUserId: targetUserId,
      );
      final body = response.data;
      final ok = response.isSuccess &&
          (body is! Map<String, dynamic> || body['success'] != false);
      final message = body is Map<String, dynamic>
          ? body['message']?.toString()
          : null;

      if (ok) {
        await loadMembers(agencyId, silent: true);
        ref.read(agencyDashboardProvider.notifier).refresh();
        state = state.copyWith(
          isActing: false,
          actionMessage: message ?? 'Join request approved',
          clearError: true,
        );
        return true;
      }

      state = state.copyWith(
        isActing: false,
        error: message ??
            response.error?.message ??
            'Failed to approve join request',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isActing: false,
        error: 'Failed to approve join request',
      );
      return false;
    }
  }

  Future<bool> removeMember({
    required int agencyId,
    required int targetUserId,
  }) async {
    state = state.copyWith(
      isActing: true,
      clearError: true,
      clearMessage: true,
    );
    try {
      final response = await _repository.removeAgencyMember(
        agencyId: agencyId,
        targetUserId: targetUserId,
      );
      final body = response.data;
      final ok = response.isSuccess &&
          (body is! Map<String, dynamic> || body['success'] != false);
      final message = body is Map<String, dynamic>
          ? body['message']?.toString()
          : null;

      if (ok) {
        await loadMembers(agencyId, silent: true);
        ref.read(agencyDashboardProvider.notifier).refresh();
        state = state.copyWith(
          isActing: false,
          actionMessage: message ?? 'Member removed',
          clearError: true,
        );
        return true;
      }

      state = state.copyWith(
        isActing: false,
        error:
            message ?? response.error?.message ?? 'Failed to remove member',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isActing: false,
        error: 'Failed to remove member',
      );
      return false;
    }
  }
}
