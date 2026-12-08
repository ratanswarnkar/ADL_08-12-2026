import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' as legacy;
import 'package:state_notifier/state_notifier.dart';

import '../../auth/data_source/auth_local_data_source.dart';
import '../data_source/avatar_history_local_data_source.dart';
import '../models/avatar_history.dart';
import '../providers/local_user_provider.dart';
import '../repository/profile_repository.dart';

class AvatarHistoryState {
  const AvatarHistoryState({
    this.avatarHistory = const [],
    this.isLoading = false,
    this.errorMessage,
    this.isSwitchingAvatar = false,
  });

  final List<AvatarHistory> avatarHistory;
  final bool isLoading;
  final String? errorMessage;
  final bool isSwitchingAvatar;

  AvatarHistoryState copyWith({
    List<AvatarHistory>? avatarHistory,
    bool? isLoading,
    String? errorMessage,
    bool? isSwitchingAvatar,
  }) {
    return AvatarHistoryState(
      avatarHistory: avatarHistory ?? this.avatarHistory,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      isSwitchingAvatar: isSwitchingAvatar ?? this.isSwitchingAvatar,
    );
  }

  AvatarHistory? get currentAvatar =>
      avatarHistory.where((avatar) => avatar.isActive).firstOrNull;
}

class AvatarHistoryController extends StateNotifier<AvatarHistoryState> {
  AvatarHistoryController(this.ref) : super(const AvatarHistoryState()) {
    _loadAvatarHistory();
  }

  final Ref ref;
  final ProfileRepository _repository = ProfileRepository();
  final AvatarHistoryLocalDataSource _avatarHistoryDataSource = AvatarHistoryLocalDataSource();

  Future<void> _loadAvatarHistory() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final authDataSource = AuthLocalDataSource();
      final currentUser = await authDataSource.getCurrentUser();

      if (currentUser == null) {
        throw Exception('No user found locally');
      }

      final history = await _avatarHistoryDataSource.getAvatarHistory(currentUser.id);

      // If no history exists but user has an avatar, create an entry for it
      if (history.isEmpty && currentUser.avatarUrl != null && currentUser.avatarUrl!.isNotEmpty) {
        final avatarType = _determineAvatarType(currentUser.avatarUrl!);
        final avatarHistory = AvatarHistory(
          id: 0,
          userId: currentUser.id,
          avatarUrl: currentUser.avatarUrl!,
          avatarType: avatarType,
          createdAt: DateTime.now(),
          isActive: true,
        );

        await _avatarHistoryDataSource.addAvatarHistory(avatarHistory);

        // Reload history
        final updatedHistory = await _avatarHistoryDataSource.getAvatarHistory(currentUser.id);
        state = state.copyWith(avatarHistory: updatedHistory, isLoading: false);
      } else {
        state = state.copyWith(avatarHistory: history, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load avatar history: ${e.toString()}',
      );
    }
  }

  AvatarType _determineAvatarType(String avatarUrl) {
    // Simple heuristic to determine avatar type
    if (avatarUrl.contains('.gif')) {
      return AvatarType.gif;
    } else if (avatarUrl.startsWith('http') || avatarUrl.startsWith('https')) {
      // Assume preset avatars are from URLs, uploaded are local paths
      return AvatarType.preset;
    } else {
      return AvatarType.uploaded;
    }
  }

  Future<bool> switchToAvatar(String avatarUrl) async {
    if (state.isSwitchingAvatar) return false;

    state = state.copyWith(isSwitchingAvatar: true, errorMessage: null);

    try {
      final authDataSource = AuthLocalDataSource();
      final currentUser = await authDataSource.getCurrentUser();

      if (currentUser == null) {
        throw Exception('No user found locally');
      }

      // Update profile with new avatar
      final updatedUser = await _repository.updateAvatar(avatarUrl);

      // Update local avatar history to mark this as active
      await _avatarHistoryDataSource.setActiveAvatar(currentUser.id, avatarUrl);

      // Reload avatar history to reflect changes
      await _loadAvatarHistory();

      // Invalidate local user provider to refresh UI
      ref.invalidate(localUserProvider);

      state = state.copyWith(isSwitchingAvatar: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSwitchingAvatar: false,
        errorMessage: 'Failed to switch avatar: ${e.toString()}',
      );
      return false;
    }
  }

  Future<void> refresh() async {
    await _loadAvatarHistory();
  }

  Future<bool> addPresetAvatar(String avatarUrl) async {
    try {
      final authDataSource = AuthLocalDataSource();
      final currentUser = await authDataSource.getCurrentUser();

      if (currentUser == null) {
        throw Exception('No user found locally');
      }

      // First update the profile via API
      final updatedUser = await _repository.updateAvatar(avatarUrl);

      // Then save to avatar history locally
      final avatarHistory = AvatarHistory(
        id: 0,
        userId: currentUser.id,
        avatarUrl: avatarUrl,
        avatarType: AvatarType.preset,
        createdAt: DateTime.now(),
        isActive: true, // Will be set as active by the data source
      );

      await _avatarHistoryDataSource.addAvatarHistory(avatarHistory);
      await _loadAvatarHistory();

      // Invalidate local user provider to refresh UI
      ref.invalidate(localUserProvider);

      return true;
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Failed to update avatar: ${e.toString()}',
      );
      return false;
    }
  }
}

final avatarHistoryControllerProvider =
    legacy.StateNotifierProvider.autoDispose<AvatarHistoryController, AvatarHistoryState>(
  (ref) => AvatarHistoryController(ref),
);
