import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:logger/logger.dart';
import 'package:state_notifier/state_notifier.dart';
import '../../../core/api/services/subscription_manager.dart';
import '../../../core/connectivity/connectivity_service.dart';
import '../../../core/connectivity/connectivity_provider.dart';
import '../../../features/profile/providers/local_user_provider.dart';
import '../models/user_rooms_response.dart';
import '../providers/party_provider.dart';
import '../repository/party_repository.dart';

// State class for user rooms
class UserRoomsState {
  const UserRoomsState({
    required this.response,
    required this.isLoading,
    required this.error,
    required this.lastUpdated,
    required this.isRefreshing,
  });

  final UserRoomsResponse? response;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;
  final bool isRefreshing;

  UserRoomsState copyWith({
    UserRoomsResponse? response,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
    bool? isRefreshing,
  }) {
    return UserRoomsState(
      response: response ?? this.response,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  // Initial empty state
  factory UserRoomsState.initial() {
    return const UserRoomsState(
      response: null,
      isLoading: false,
      error: null,
      lastUpdated: null,
      isRefreshing: false,
    );
  }

  // Loading state
  factory UserRoomsState.loading() {
    return const UserRoomsState(
      response: null,
      isLoading: true,
      error: null,
      lastUpdated: null,
      isRefreshing: false,
    );
  }

  // Helper getters
  List<UserRoom> get followingRooms => response?.followUs ?? [];
  List<UserRoom> get recentlyRooms => response?.recently ?? [];
  UserRoom? get managedRoom => response?.manageRoom;
}

// Notifier for managing user rooms
class UserRoomsNotifier extends StateNotifier<UserRoomsState> with LocatorMixin {
  UserRoomsNotifier(
    this._repository, {
    required this.connectivityService,
    required this.ref,
  })  : _logger = Logger(),
        super(UserRoomsState.initial()) {
    _loadInitialData();
  }

  final PartyRepository _repository;
  final ConnectivityService connectivityService;
  final Ref ref;
  final Logger _logger;

  Timer? _refreshTimer;

  // Load initial data
  Future<void> _loadInitialData() async {
    try {
      final currentUser = await ref.read(localUserProvider.future);
      if (currentUser == null) {
        state = state.copyWith(error: 'No user logged in');
        return;
      }

      // Try to load fresh data
      await refresh();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // Refresh data from API
  Future<void> refresh() async {
    if (state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      error: null,
      isRefreshing: true,
    );

    try {
      final currentUser = await ref.read(localUserProvider.future);
      if (currentUser == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'No user logged in',
          isRefreshing: false,
        );
        return;
      }

      final response = await _repository.getUserRooms(userId: currentUser.id);

      if (response.isSuccess && response.data != null) {
        final userRoomsResponse = response.requiredData;

        // Sync room subscriptions with fetched data
        try {
          final roomIds = userRoomsResponse.followUs.map((room) => room.id).toList();
          await SubscriptionManager.instance.syncRoomSubscriptions(roomIds);
          _logger.i('[UserRoomsNotifier] Synced ${roomIds.length} room subscriptions');
        } catch (e) {
          _logger.w('[UserRoomsNotifier] Failed to sync room subscriptions: $e');
        }

        state = state.copyWith(
          response: userRoomsResponse,
          isLoading: false,
          error: null,
          lastUpdated: DateTime.now(),
          isRefreshing: false,
        );

        _logger.i('[UserRoomsNotifier] Successfully refreshed user rooms');
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.error?.message ?? 'Failed to refresh rooms',
          isRefreshing: false,
        );
        _logger.e('[UserRoomsNotifier] Failed to refresh user rooms: ${response.error?.message ?? "Unknown error"}');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isRefreshing: false,
      );
      _logger.e('[UserRoomsNotifier] Error refreshing user rooms: $e');
    }
  }

  // Refresh in background (for app lifecycle changes)
  Future<void> _refreshInBackground() async {
    try {
      await refresh();
    } catch (e) {
      // Background refresh failed, but don't show error if we already have cached data
      if (state.response == null) {
        state = state.copyWith(error: e.toString());
      }
    }
  }

  // Load data with cache-first approach and background refresh
  Future<void> loadData() async {
    await _loadInitialData();
  }

  // Setup background refresh timer (called when app comes to foreground)
  void setupBackgroundRefresh() {
    // Cancel existing timer
    _refreshTimer?.cancel();

    // Setup timer to refresh every 5 minutes when app is in foreground
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!state.isLoading && !state.isRefreshing) {
        _refreshInBackground();
      }
    });
  }

  // Cancel background refresh timer (called when app goes to background)
  void cancelBackgroundRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}

// Provider for user rooms
final userRoomsProvider = StateNotifierProvider<UserRoomsNotifier, UserRoomsState>((ref) {
  final repository = ref.watch(partyRepositoryProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);

  final notifier = UserRoomsNotifier(
    repository,
    connectivityService: connectivityService,
    ref: ref,
  );

  // Setup background refresh when provider is created
  ref.onDispose(() {
    notifier.cancelBackgroundRefresh();
  });

  return notifier;
});
