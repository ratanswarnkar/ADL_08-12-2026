import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:logger/logger.dart';
import 'package:state_notifier/state_notifier.dart';
import '../../../core/connectivity/connectivity_service.dart';
import '../../../core/connectivity/connectivity_provider.dart';
import '../../../features/auth/data_source/auth_local_data_source.dart';
import '../models/voice_match_user.dart';
import '../repository/voice_match_repository.dart';

// Provider for VoiceMatchRepository
final voiceMatchRepositoryProvider = Provider<VoiceMatchRepository>((ref) {
  return VoiceMatchRepository();
});

// State class for voice match
class VoiceMatchState {
  const VoiceMatchState({
    required this.users,
    required this.isLoading,
    required this.error,
    required this.lastUpdated,
    required this.isRefreshing,
    required this.swipedUsers,
  });

  final List<VoiceMatchUser> users;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;
  final bool isRefreshing;
  final Set<int> swipedUsers;

  VoiceMatchState copyWith({
    List<VoiceMatchUser>? users,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
    bool? isRefreshing,
    Set<int>? swipedUsers,
  }) {
    return VoiceMatchState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      swipedUsers: swipedUsers ?? this.swipedUsers,
    );
  }

  // Initial empty state
  factory VoiceMatchState.initial() {
    return const VoiceMatchState(
      users: [],
      isLoading: false,
      error: null,
      lastUpdated: null,
      isRefreshing: false,
      swipedUsers: {},
    );
  }

  // Get available users (not swiped yet)
  List<VoiceMatchUser> get availableUsers {
    return users.where((user) => !swipedUsers.contains(user.id)).toList();
  }

  // Get current user being shown (first available user)
  VoiceMatchUser? get currentUser {
    final available = availableUsers;
    return available.isNotEmpty ? available.first : null;
  }

  // Check if there are more users to show
  bool get hasMoreUsers => availableUsers.isNotEmpty;
}

// Notifier for managing voice match
class VoiceMatchNotifier extends StateNotifier<VoiceMatchState> {
  VoiceMatchNotifier(
    this._repository, {
    required this.connectivityService,
    required this.authLocalDataSource,
  })  : _logger = Logger(),
        super(VoiceMatchState.initial()) {
    _loadInitialData();
  }

  final VoiceMatchRepository _repository;
  final ConnectivityService connectivityService;
  final AuthLocalDataSource authLocalDataSource;
  final Logger _logger;

  // Load initial cached data
  Future<void> _loadInitialData() async {
    // try {
      _logger.i('[VoiceMatchNotifier] Loading initial cached data');
      final cachedUsers = await _repository.getCachedMatchUsers(limit: 50);

      // Show cached data immediately if available
      if (cachedUsers.isNotEmpty) {
        state = state.copyWith(
          users: cachedUsers,
          lastUpdated: DateTime.now(),
        );
        _logger.i('[VoiceMatchNotifier] Loaded ${cachedUsers.length} cached users');
      } else {
        _logger.i('[VoiceMatchNotifier] No cached users found');
      }

      // Always refresh from API in background (don't await to avoid blocking UI)
      _refreshInBackground();
    // } catch (e) {
    //   _logger.e('[VoiceMatchNotifier] Error loading cached data: $e');
    //   state = state.copyWith(error: e.toString());
    //   // Even if cached data loading fails, try to refresh from API
    //   _refreshInBackground();
    // }
  }

  // Refresh data in background without blocking UI
  Future<void> _refreshInBackground() async {
    // try {
      await refresh();
    // } catch (e) {
    //   // Background refresh failed, but don't show error if we already have cached data
    //   if (state.users.isEmpty) {
    //     state = state.copyWith(error: e.toString());
    //   }
    // }
  }

  // Load data with cache-first approach and background refresh
  Future<void> loadData() async {
    await _loadInitialData();
  }

  // Refresh users from API
  Future<void> refresh() async {
    if (state.isLoading) return;

    // Get current user
    final currentUser = await authLocalDataSource.getCurrentUser();
    if (currentUser == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'No user logged in',
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      isRefreshing: true,
    );

    try {
      final response = await _repository.fetchMatchList(currentUser.id);

      if (response.isSuccess && response.data != null) {
        final users = response.data!;

        state = state.copyWith(
          users: users,
          isLoading: false,
          error: null,
          lastUpdated: DateTime.now(),
          isRefreshing: false,
          // Reset swiped users when refreshing
          swipedUsers: {},
        );

        _logger.i('[VoiceMatchNotifier] Successfully refreshed ${users.length} users from API');
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.error?.message ?? 'Failed to refresh users',
          isRefreshing: false,
        );
        _logger.e('[VoiceMatchNotifier] Failed to refresh users: ${response.error?.message ?? "Unknown error"}');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isRefreshing: false,
      );
      _logger.e('[VoiceMatchNotifier] Error refreshing users: $e');
    }
  }

  // Swipe to next user
  Future<void> swipeUser(int userId, String direction) async {
    // Mark user as swiped
    final newSwipedUsers = Set<int>.from(state.swipedUsers)..add(userId);

    state = state.copyWith(
      swipedUsers: newSwipedUsers,
    );

    // Persist the swipe action locally
    await _repository.markUserAsSwiped(userId);

    // Store the match action on the server
    await _storeVoiceMatch(userId, direction);

    _logger.i('[VoiceMatchNotifier] User $userId swiped $direction');
  }

  Future<void> _storeVoiceMatch(int matchUserId, String direction) async {
    try {
      // Get current user
      final currentUser = await authLocalDataSource.getCurrentUser();
      if (currentUser == null) {
        _logger.w('[VoiceMatchNotifier] Cannot store voice match: no current user');
        return;
      }

      // Convert direction to status (1 for match/right, 0 for decline/left)
      final status = (direction == 'right' || direction == 'super') ? 1 : 0;

      final response = await _repository.storeVoiceMatch(
        userId: currentUser.id,
        matchUserId: matchUserId,
        status: status,
      );

      if (response.isSuccess) {
        _logger.i('[VoiceMatchNotifier] Voice match stored successfully: ${currentUser.id} -> $matchUserId (status: $status)');
      } else {
        _logger.e('[VoiceMatchNotifier] Failed to store voice match: ${response.error?.message}');
        // Note: We don't show error to user since the local swipe still works
      }
    } catch (e) {
      _logger.e('[VoiceMatchNotifier] Error storing voice match: $e');
    }
  }

  // Reset swiped users (for testing/debugging)
  void resetSwipedUsers() {
    state = state.copyWith(
      swipedUsers: {},
    );
  }

  // Get current user
  VoiceMatchUser? getCurrentUser() => state.currentUser;

  // Check if can swipe
  bool canSwipe() => state.hasMoreUsers && !state.isLoading;

  // Get remaining users count
  int get remainingUsersCount => state.availableUsers.length;
}

// Provider for voice match state
final voiceMatchProvider = StateNotifierProvider<VoiceMatchNotifier, VoiceMatchState>((ref) {
  final repository = ref.watch(voiceMatchRepositoryProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  final authLocalDataSource = AuthLocalDataSource();

  return VoiceMatchNotifier(
    repository,
    connectivityService: connectivityService,
    authLocalDataSource: authLocalDataSource,
  );
});

// Provider for voice match users list only
final voiceMatchUsersProvider = Provider<List<VoiceMatchUser>>((ref) {
  return ref.watch(voiceMatchProvider).availableUsers;
});

// Provider for voice match loading state
final voiceMatchLoadingProvider = Provider<bool>((ref) {
  return ref.watch(voiceMatchProvider).isLoading;
});

// Provider for voice match error state
final voiceMatchErrorProvider = Provider<String?>((ref) {
  return ref.watch(voiceMatchProvider).error;
});

// Provider for current user being shown
final currentVoiceMatchUserProvider = Provider<VoiceMatchUser?>((ref) {
  return ref.watch(voiceMatchProvider).currentUser;
});
