import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:logger/logger.dart';
import 'package:state_notifier/state_notifier.dart';

import '../../../core/api/api_client.dart';
import '../../../features/home/models/home_feed_models.dart';
import '../models/live_room.dart';
import '../models/live_users.dart';
import '../providers/live_room_provider.dart';
import '../repository/live_room_repository.dart';
import 'live_stream_provider.dart';

final liveRoomSocketControllerProvider =
    StateNotifierProvider<LiveRoomSocketController, LiveRoomSocketState>((ref) {
      final apiClient = ApiClient.instance;
      final liveRoomRepository = ref.watch(liveRoomRepositoryProvider);
      final liveRoomsNotifier = ref.watch(liveRoomsProvider.notifier);

      // ✅ ADD THIS
      final liveStreamNotifier = ref.read(liveStreamProvider.notifier);
      final controller = LiveRoomSocketController(
        apiClient: apiClient,
        liveRoomRepository: liveRoomRepository,
        liveRoomsNotifier: liveRoomsNotifier,
        liveStreamNotifier: liveStreamNotifier, // ✅ PASS
      );

      ref.keepAlive();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.refreshRooms();
      });

      return controller;
    });

class LiveRoomSocketState {
  const LiveRoomSocketState({
    required this.isConnected,
    required this.isLoading,
    required this.lastError,
    required this.hasInitialData,
  });

  final bool isConnected;
  final bool isLoading;
  final String? lastError;
  final bool hasInitialData;

  LiveRoomSocketState copyWith({
    bool? isConnected,
    bool? isLoading,
    String? lastError,
    bool? hasInitialData,
  }) {
    return LiveRoomSocketState(
      isConnected: isConnected ?? this.isConnected,
      isLoading: isLoading ?? this.isLoading,
      lastError: lastError ?? this.lastError,
      hasInitialData: hasInitialData ?? this.hasInitialData,
    );
  }

  factory LiveRoomSocketState.initial() {
    return const LiveRoomSocketState(
      isConnected: false,
      isLoading: false,
      lastError: null,
      hasInitialData: false,
    );
  }
}

class LiveRoomSocketController extends StateNotifier<LiveRoomSocketState> {
  LiveRoomSocketController({
    required ApiClient apiClient,
    required LiveRoomRepository liveRoomRepository,
    required LiveRoomsNotifier liveRoomsNotifier,
    required LiveStreamNotifier liveStreamNotifier, // ✅ ADD
  }) : _apiClient = apiClient,
       _liveRoomRepository = liveRoomRepository,
       _liveRoomsNotifier = liveRoomsNotifier,
       _liveStreamNotifier = liveStreamNotifier, // ✅ ADD
       _logger = Logger(),
       super(LiveRoomSocketState.initial()) {
    _initialize();
  }

  final ApiClient _apiClient;
  final LiveRoomRepository _liveRoomRepository;
  final LiveRoomsNotifier _liveRoomsNotifier;
  final LiveStreamNotifier _liveStreamNotifier; // ✅ ADD
  final Logger _logger;

  bool _activeRoomsListenerAttached = false;
  bool _newRoomListenerAttached = false;
  bool _updateNewRoomListenerAttached = false;

  bool _liveStreamListListenerAttached = false;
  void Function(dynamic)? _liveStreamListHandler;

  Future<void>? _connectFuture;

  void Function(dynamic)? _activeRoomsHandler;
  void Function(dynamic)? _newRoomHandler;
  void Function(dynamic)? _updateNewRoomHandler;

  Timer? _reloadDebounceTimer;

  Future<void> _initialize() async {
    try {
      await _connectAndSubscribe();
      await _fetchInitialRooms();
    } catch (e, st) {
      _logger.w('LiveRoomSocket init failed (likely offline): $e');
      _logger.d('$st');
      state = state.copyWith(isLoading: false, lastError: e.toString());
    }
  }

  Future<void> _connectAndSubscribe() async {
    if (_connectFuture != null) {
      await _connectFuture;
      return;
    }

    state = state.copyWith(isLoading: true);

    _connectFuture = _apiClient
        .connectSocket()
        .then((_) {
          _attachActiveRoomsListener();
          _attachNewRoomListener();
          _attachUpdateNewRoomListener();
          _attachLiveStreamListListener(); // ✅ NEW

          state = state.copyWith(isConnected: true, isLoading: false);
        })
        .catchError((e) {
          state = state.copyWith(
            isLoading: false,
            isConnected: false,
            lastError: e.toString(),
          );
        })
        .whenComplete(() {
          _connectFuture = null;
        });

    await _connectFuture;
  }

  Future<void> _fetchInitialRooms() async {
    try {
      await _apiClient.emitRoomGetActiveRooms();
      getLiveStreams(); // ✅ NEW
    } catch (e) {
      _logger.w('Initial rooms fetch skipped: $e');
    }
  }

  // ================= ROOMS =================

  void _attachActiveRoomsListener() {
    if (_activeRoomsListenerAttached) return;

    _activeRoomsHandler = (payload) {
      if (payload is Map<String, dynamic>) {
        final response = LiveRoomsResponse.fromJson(payload);

        if (response.status) {
          _liveRoomRepository.replaceAllRooms(response.rooms).then((_) {
            _debouncedReloadFromDatabase();
          });
        }
      }
    };

    _apiClient.onRoomActiveRooms(_activeRoomsHandler!, replaceExisting: true);
    _activeRoomsListenerAttached = true;
  }

  void _attachNewRoomListener() {
    if (_newRoomListenerAttached) return;

    _newRoomHandler = (payload) {
      if (payload is Map<String, dynamic>) {
        final roomData = payload['rooms'];
        if (roomData != null) {
          final room = LiveRoom.fromJson(roomData);
          _liveRoomsNotifier.updateRoom(room);
        }
      }
    };

    _apiClient.onRoomNewRoom(_newRoomHandler!, replaceExisting: true);
    _newRoomListenerAttached = true;
  }

  void _attachUpdateNewRoomListener() {
    if (_updateNewRoomListenerAttached) return;

    _updateNewRoomHandler = (payload) {
      _logger.i("📥 room:update_new_room RECEIVED: $payload");

      if (payload is Map<String, dynamic>) {
        try {
          List<LiveRoom> roomsToUpdate = [];

          // 1. Check for "roomss" (Typo case from your log)
          if (payload.containsKey('roomss')) {
            final data = payload['roomss'];
            if (data is Map<String, dynamic>) {
              roomsToUpdate.add(LiveRoom.fromJson(data));
            } else if (data is List) {
              roomsToUpdate.addAll(
                data.map(
                  (e) => LiveRoom.fromJson(Map<String, dynamic>.from(e)),
                ),
              );
            }
          }
          // 2. Check for standard "rooms" key
          else if (payload.containsKey('rooms')) {
            final data = payload['rooms'];
            if (data is List) {
              roomsToUpdate.addAll(
                data.map(
                  (e) => LiveRoom.fromJson(Map<String, dynamic>.from(e)),
                ),
              );
            } else if (data is Map<String, dynamic>) {
              roomsToUpdate.add(LiveRoom.fromJson(data));
            }
          }
          // 3. Fallback: Agar LiveRoomsResponse class use karni ho
          else {
            final response = LiveRoomsResponse.fromJson(payload);
            roomsToUpdate = response.rooms;
          }

          // 🔥 Room sync karein
          for (final room in roomsToUpdate) {
            _logger.d("🔄 Updating Room ${room.id} - GameData: ${room}");
            _liveRoomsNotifier.updateRoom(room);
          }
        } catch (e) {
          _logger.e("❌ Error parsing room:update_new_room: $e");
        }
      }
    };

    _apiClient.onRoomUpdateNewRoom(
      _updateNewRoomHandler!,
      replaceExisting: true,
    );

    _updateNewRoomListenerAttached = true;
  }

  // void _attachUpdateNewRoomListener() {
  //   if (_updateNewRoomListenerAttached) return;
  //
  //   _updateNewRoomHandler = (payload) {
  //     if (payload is Map<String, dynamic>) {
  //       final response = LiveRoomsResponse.fromJson(payload);
  //
  //       for (final room in response.rooms) {
  //         _liveRoomsNotifier.updateRoom(room);
  //       }
  //     }
  //   };
  //
  //   _apiClient.onRoomUpdateNewRoom(
  //     _updateNewRoomHandler!,
  //     replaceExisting: true,
  //   );
  //
  //   _updateNewRoomListenerAttached = true;
  // }

  // ================= 🎥 LIVE STREAM =================

  void _attachLiveStreamListListener() {
    if (_liveStreamListListenerAttached) return;

    _liveStreamListHandler = (payload) {
      _logger.i("🎥 live_stream_list RECEIVED: $payload");

      try {
        List<dynamic> list = [];

        if (payload is List) {
          list = payload;
        } else if (payload is Map<String, dynamic>) {
          if (payload['data'] is List) {
            list = payload['data'];
          } else if (payload['streams'] is List) {
            list = payload['streams'];
          }
        }

        final streams = list
            .map((e) => LiveStream.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _liveStreamNotifier.updateStreams(streams);
      } catch (e) {
        _logger.e("LiveStream parse error: $e");
      }
    };

    // ✅ SAFE ATTACH
    _apiClient.onLiveStreamList(_liveStreamListHandler!);

    _liveStreamListListenerAttached = true;
  }

  void getLiveStreams() {
    _apiClient.emitGetLiveStreams();
  }

  // ================= COMMON =================

  void _debouncedReloadFromDatabase() {
    _reloadDebounceTimer?.cancel();
    _reloadDebounceTimer = Timer(const Duration(milliseconds: 100), () {
      _liveRoomsNotifier.reloadFromDatabase();
    });
  }

  Future<void> refreshRooms() async {
    state = state.copyWith(isConnected: false);
    await _connectAndSubscribe();
    await _fetchInitialRooms();
  }

  Future<void> disconnect() async {
    _apiClient.offRoomActiveRooms(_activeRoomsHandler);
    _apiClient.offRoomNewRoom(_newRoomHandler);
    _apiClient.offRoomUpdateNewRoom(_updateNewRoomHandler);
    _apiClient.offLiveStreamList(_liveStreamListHandler);

    _liveStreamListHandler = null;
    _liveStreamListListenerAttached = false;

    _apiClient.disconnectSocket();

    state = state.copyWith(isConnected: false);
  }

  @override
  void dispose() {
    _reloadDebounceTimer?.cancel();
    disconnect();
    super.dispose();
  }
}
