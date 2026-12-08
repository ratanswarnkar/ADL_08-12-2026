import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_config.dart';
import '../../../../core/api/services/socket_service.dart';

final liveGameSocketServiceProvider = Provider<LiveGameSocketService>((ref) {
  return LiveGameSocketService();
});

/// Socket Client Service dedicated to live games (Teen Patti Lucky 3 & Greedy Roulette)
class LiveGameSocketService {
  final SocketService _socketService = SocketService();

  // ==========================================
  // CARD GAME (Teen Patti Lucky 3)
  // ==========================================

  /// Join Card Game room to receive live updates & timer ticks
  void joinCardGame() {
    final raw = _socketService.rawSocket;
    if (raw == null || !raw.connected) {
      debugPrint('⚠️ [LiveGameSocketService] Cannot join card game: Socket not connected');
      _socketService.connect().then((_) {
        _socketService.rawSocket?.emit(ApiConfig.cardGameJoinEvent);
      });
      return;
    }
    raw.emit(ApiConfig.cardGameJoinEvent);
    debugPrint('🃏 [LiveGameSocketService] Emitted ${ApiConfig.cardGameJoinEvent}');
  }

  /// Leave Card Game room
  void leaveCardGame() {
    _socketService.rawSocket?.emit(ApiConfig.cardGameLeaveEvent);
    debugPrint('🃏 [LiveGameSocketService] Emitted ${ApiConfig.cardGameLeaveEvent}');
  }

  /// Place a bet on Seat A, B, or C
  void applyCardGameSeat({
    required int userId,
    required String seat, // 'A' | 'B' | 'C'
    required int coins,
    String? gameSrNumber,
    String? name,
    String? profileImage,
  }) {
    final cleanSeat = seat.toLowerCase();
    final payload = {
      'user': {
        'userId': userId,
        'user_id': userId,
        'seat': cleanSeat,
        'coins': coins,
        'gameSrNumber': gameSrNumber ?? '',
        'name': name ?? '',
        'profileImage': profileImage ?? '',
      },
      'userId': userId,
      'user_id': userId,
      'seat': cleanSeat,
      'coins': coins,
      'gameSrNumber': gameSrNumber ?? '',
    };
    _socketService.rawSocket?.emit(ApiConfig.cardGameApplySeatEvent, payload);
    debugPrint('🃏 [LiveGameSocketService] Placed bet on Seat $seat with $coins coins for round $gameSrNumber');
  }

  /// Listen for Card Game events
  void listenCardGameEvents({
    required Function(Map<String, dynamic> data) onNewStarted,
    required Function(Map<String, dynamic> data) onUpdate,
    required Function(Map<String, dynamic> data) onDeclare,
    required Function(Map<String, dynamic> data) onSync,
    required Function(Map<String, dynamic> data) onGameOver,
  }) {
    final raw = _socketService.rawSocket;
    if (raw == null) return;

    offCardGameEvents();

    raw.on(ApiConfig.cardGameNewStartedEvent, (data) {
      if (data is Map) onNewStarted(Map<String, dynamic>.from(data));
    });

    raw.on(ApiConfig.cardGameUpdateEvent, (data) {
      if (data is Map) onUpdate(Map<String, dynamic>.from(data));
    });

    raw.on(ApiConfig.cardGameDeclareEvent, (data) {
      if (data is Map) onDeclare(Map<String, dynamic>.from(data));
    });

    raw.on(ApiConfig.cardGameSyncEvent, (data) {
      if (data is Map) onSync(Map<String, dynamic>.from(data));
    });

    raw.on(ApiConfig.cardGameOverEvent, (data) {
      if (data is Map) onGameOver(Map<String, dynamic>.from(data));
    });
  }

  /// Remove Card Game listeners
  void offCardGameEvents() {
    final raw = _socketService.rawSocket;
    if (raw == null) return;

    raw.off(ApiConfig.cardGameNewStartedEvent);
    raw.off(ApiConfig.cardGameUpdateEvent);
    raw.off(ApiConfig.cardGameDeclareEvent);
    raw.off(ApiConfig.cardGameSyncEvent);
    raw.off(ApiConfig.cardGameOverEvent);
  }

  // ==========================================
  // GREEDY ROULETTE (8-Slot Fruit & Car)
  // ==========================================

  /// Join Greedy Game room
  void joinGreedyGame() {
    final raw = _socketService.rawSocket;
    if (raw == null || !raw.connected) {
      debugPrint('⚠️ [LiveGameSocketService] Cannot join greedy: Socket not connected');
      _socketService.connect().then((_) {
        _socketService.rawSocket?.emit(ApiConfig.greedyJoinEvent);
      });
      return;
    }
    raw.emit(ApiConfig.greedyJoinEvent);
    debugPrint('🎰 [LiveGameSocketService] Emitted ${ApiConfig.greedyJoinEvent}');
  }

  /// Leave Greedy room
  void leaveGreedyGame() {
    _socketService.rawSocket?.emit(ApiConfig.greedyLeaveEvent);
    debugPrint('🎰 [LiveGameSocketService] Emitted ${ApiConfig.greedyLeaveEvent}');
  }

  /// Place a bet on a Greedy slot (0 to 7)
  void applyGreedySlot({
    required int userId,
    required int slotIndex, // 0..7
    required int coins,
  }) {
    final payload = {
      'userId': userId,
      'indexNo': slotIndex,
      'batCoin': coins,
    };
    _socketService.rawSocket?.emit(ApiConfig.greedyApplyEvent, payload);
    debugPrint('🎰 [LiveGameSocketService] Placed greedy bet on slot $slotIndex with $coins coins');
  }

  /// Listen for Greedy Game events
  void listenGreedyEvents({
    required Function(Map<String, dynamic> data) onStarted,
    required Function(Map<String, dynamic> data) onUpdate,
    required Function(Map<String, dynamic> data) onDeclared,
  }) {
    final raw = _socketService.rawSocket;
    if (raw == null) return;

    offGreedyEvents();

    raw.on(ApiConfig.greedyStartedEvent, (data) {
      if (data is Map) onStarted(Map<String, dynamic>.from(data));
    });

    raw.on(ApiConfig.greedyUpdateEvent, (data) {
      if (data is Map) onUpdate(Map<String, dynamic>.from(data));
    });

    raw.on(ApiConfig.greedyDeclaredEvent, (data) {
      if (data is Map) onDeclared(Map<String, dynamic>.from(data));
    });
  }

  /// Remove Greedy Game listeners
  void offGreedyEvents() {
    final raw = _socketService.rawSocket;
    if (raw == null) return;

    raw.off(ApiConfig.greedyStartedEvent);
    raw.off(ApiConfig.greedyUpdateEvent);
    raw.off(ApiConfig.greedyDeclaredEvent);
  }
}
