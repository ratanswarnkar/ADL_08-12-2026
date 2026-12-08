import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:logger/logger.dart';
import 'package:state_notifier/state_notifier.dart';
import '../../../core/connectivity/connectivity_service.dart';
import '../../../core/connectivity/connectivity_provider.dart';
import '../models/live_room.dart';
import '../repository/live_room_repository.dart';

// Provider for LiveRoomRepository
final liveRoomRepositoryProvider = Provider<LiveRoomRepository>((ref) {
  return LiveRoomRepository();
});

// State class for live rooms
class LiveRoomsState {
  const LiveRoomsState({
    required this.rooms,
    required this.isLoading,
    required this.error,
    required this.lastUpdated,
    required this.isRefreshing,
  });

  final List<LiveRoom> rooms;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;
  final bool isRefreshing;

  LiveRoomsState copyWith({
    List<LiveRoom>? rooms,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
    bool? isRefreshing,
  }) {
    return LiveRoomsState(
      rooms: rooms ?? this.rooms,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  // Initial empty state
  factory LiveRoomsState.initial() {
    return const LiveRoomsState(
      rooms: [],
      isLoading: false,
      error: null,
      lastUpdated: null,
      isRefreshing: false,
    );
  }
}

// Notifier for managing live rooms
class LiveRoomsNotifier extends StateNotifier<LiveRoomsState> {
  LiveRoomsNotifier(this._repository, {required this.connectivityService})
    : _logger = Logger(),
      super(LiveRoomsState.initial()) {
    _loadInitialData();
  }

  final LiveRoomRepository _repository;
  final ConnectivityService connectivityService;
  final Logger _logger;

  // Load initial cached data
  Future<void> _loadInitialData() async {
    try {
      final cachedRooms = await _repository.getCachedLiveRooms(limit: 50);

      state = state.copyWith(rooms: cachedRooms, lastUpdated: DateTime.now());

      // Try to refresh from API if online and no cached data or stale
      // This ensures we get fresh data but don't spam the server unnecessarily
      if (cachedRooms.isEmpty ||
          (state.lastUpdated != null &&
              DateTime.now().difference(state.lastUpdated!).inMinutes > 5)) {
        await refresh();
      }
    } catch (e) {
      state = state.copyWith(error: e.toString(), rooms: []);
    }
  }

  // Refresh rooms from socket
  Future<void> refresh() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null, isRefreshing: true);

    try {
      await _loadInitialData();
      final response = await _repository.fetchLiveRooms();

      if (response.isSuccess && response.data != null) {
        final rooms = response.requiredData;

        state = state.copyWith(
          rooms: rooms,
          isLoading: false,
          error: null,
          lastUpdated: DateTime.now(),
          isRefreshing: false,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.error?.message ?? 'Failed to refresh rooms',
          isRefreshing: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isRefreshing: false,
      );
    }
  }

  // Reload rooms from database (single source of truth)
  Future<void> reloadFromDatabase() async {
    final startTime = DateTime.now().millisecondsSinceEpoch;
    try {
      final rooms = await _repository.getCachedLiveRooms(limit: 50);
      final loadTime = DateTime.now().millisecondsSinceEpoch - startTime;
      _logger.i(
        '[LiveRoomsNotifier] Reloaded from database: ${rooms.length} rooms (${loadTime}ms)',
      );

      // Log lock status changes for debugging
      final lockedRooms = rooms.where((r) => r.isLocked).toList();
      if (lockedRooms.isNotEmpty) {
        _logger.i(
          '[LiveRoomsNotifier] 🔒 Found ${lockedRooms.length} locked rooms: ${lockedRooms.map((r) => '${r.title}(${r.roomCode})').join(', ')}',
        );
      }

      state = state.copyWith(
        rooms: rooms,
        lastUpdated: DateTime.now(),
        error: null,
      );
    } catch (e) {
      _logger.e('[LiveRoomsNotifier] Error reloading from database: $e');
      state = state.copyWith(error: e.toString());
    }
  }

  // Update rooms list (called by socket events for instant UI feedback)
  void updateRooms(List<LiveRoom> rooms) {
    _logger.i('[LiveRoomsNotifier] Updating rooms: ${rooms.length} rooms');
    state = state.copyWith(rooms: rooms, lastUpdated: DateTime.now());
  }

  // Add or update a single room (called by socket events for instant UI feedback)
  void updateRoom(LiveRoom room) {
    final existingIndex = state.rooms.indexWhere((r) => r.id == room.id);

    if (existingIndex >= 0) {
      // Update existing room
      final updatedRooms = List<LiveRoom>.from(state.rooms);
      updatedRooms[existingIndex] = room;
      state = state.copyWith(rooms: updatedRooms);
      _logger.i('[LiveRoomsNotifier] Updated existing room: ${room.title}');
    } else {
      // Add new room at the top
      final updatedRooms = [room, ...state.rooms];
      state = state.copyWith(rooms: updatedRooms);
      _logger.i('[LiveRoomsNotifier] Added new room at top: ${room.title}');
    }
  }

  // Handle room updates/deletions by reloading from database (fallback)
  // This ensures UI always reflects database state (single source of truth)
  Future<void> handleRoomChange() async {
    await reloadFromDatabase();
  }

  // Remove a room
  void removeRoom(int roomId) {
    final updatedRooms = state.rooms
        .where((room) => room.id != roomId)
        .toList();
    state = state.copyWith(rooms: updatedRooms);
  }

  // Get room by ID
  LiveRoom? getRoomById(int roomId) {
    return state.rooms.cast<LiveRoom?>().firstWhere(
      (room) => room?.id == roomId,
      orElse: () => null,
    );
  }

  // Clear all rooms
  void clearRooms() {
    state = state.copyWith(rooms: [], lastUpdated: DateTime.now());
  }

  // Get current room count
  int get roomCount => state.rooms.length;
}

// Provider for live rooms state

final liveRoomsProvider =
    StateNotifierProvider<LiveRoomsNotifier, LiveRoomsState>((ref) {
      final repository = ref.watch(liveRoomRepositoryProvider);
      final connectivityService = ref.watch(connectivityServiceProvider);
      return LiveRoomsNotifier(
        repository,
        connectivityService: connectivityService,
      );
    });

// Provider for live rooms list only
final liveRoomsListProvider = Provider<List<LiveRoom>>((ref) {
  return ref.watch(liveRoomsProvider).rooms;
});

// Provider for live rooms loading state
final liveRoomsLoadingProvider = Provider<bool>((ref) {
  return ref.watch(liveRoomsProvider).isLoading;
});

// Provider for live rooms error state
final liveRoomsErrorProvider = Provider<String?>((ref) {
  return ref.watch(liveRoomsProvider).error;
});
