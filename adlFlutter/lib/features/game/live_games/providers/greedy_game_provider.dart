import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import '../models/greedy_game_model.dart';
import '../services/live_game_socket_service.dart';

final greedyGameProvider = StateNotifierProvider<GreedyGameNotifier, GreedyGameState>((ref) {
  final socketService = ref.read(liveGameSocketServiceProvider);
  return GreedyGameNotifier(ref, socketService);
});

class GreedyGameNotifier extends StateNotifier<GreedyGameState> {
  final Ref _ref;
  final LiveGameSocketService _socketService;

  GreedyGameNotifier(this._ref, this._socketService) : super(const GreedyGameState()) {
    _initSocketListeners();
  }

  void _initSocketListeners() {
    _socketService.listenGreedyEvents(
      onStarted: _handleStarted,
      onUpdate: _handleUpdate,
      onDeclared: _handleDeclared,
    );
  }

  void joinGame() {
    _socketService.joinGreedyGame();
  }

  void leaveGame() {
    _socketService.leaveGreedyGame();
  }

  Future<bool> placeBet({
    required int userId,
    required int slotIndex, // 0..7
    required int coins,
  }) async {
    if (!state.isBettingAllowed) {
      state = state.copyWith(lastMessage: 'Betting is closed for this round.');
      return false;
    }

    state = state.copyWith(isSubmittingBet: true);

    final currentMyBets = Map<int, int>.from(state.myBets);
    currentMyBets[slotIndex] = (currentMyBets[slotIndex] ?? 0) + coins;

    state = state.copyWith(
      myBets: currentMyBets,
      isSubmittingBet: false,
    );

    _socketService.applyGreedySlot(
      userId: userId,
      slotIndex: slotIndex,
      coins: coins,
    );

    // Sync wallet
    final walletController = _ref.read(walletControllerProvider.notifier);
    walletController.loadWallet(userId);

    return true;
  }

  void _handleStarted(Map<String, dynamic> data) {
    final greedyHistory = data['greedyHistory'] as Map<dynamic, dynamic>?;
    final bodgieCoinsRaw = greedyHistory?['bodgieCoins'] as Map<dynamic, dynamic>?;

    final Map<int, int> slotCoins = {};
    for (int i = 0; i < 8; i++) {
      slotCoins[i] = bodgieCoinsRaw?[i.toString()] is num
          ? (bodgieCoinsRaw![i.toString()] as num).toInt()
          : (bodgieCoinsRaw?[i] is num ? (bodgieCoinsRaw![i] as num).toInt() : 0);
    }

    state = GreedyGameState(
      roundNumber: data['roundNumber']?.toString() ?? '',
      gameStatus: 'open',
      slotCoins: slotCoins,
      myBets: const {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0},
      winnerBodgie: null,
      winnerName: null,
      winnerMultiplier: null,
      timing: GreedyTiming.fromJson(data),
      lastMessage: data['msg']?.toString(),
    );
  }

  void _handleUpdate(Map<String, dynamic> data) {
    final greedyHistory = data['greedyHistory'] as Map<dynamic, dynamic>?;
    final bodgieCoinsRaw = greedyHistory?['bodgieCoins'] as Map<dynamic, dynamic>?;

    final Map<int, int> slotCoins = Map<int, int>.from(state.slotCoins);
    if (bodgieCoinsRaw != null) {
      for (int i = 0; i < 8; i++) {
        final val = bodgieCoinsRaw[i.toString()] ?? bodgieCoinsRaw[i];
        if (val is num) slotCoins[i] = val.toInt();
      }
    }

    state = state.copyWith(
      roundNumber: greedyHistory?['greedySrNumber']?.toString() ?? state.roundNumber,
      slotCoins: slotCoins,
      timing: data['serverTime'] != null ? GreedyTiming.fromJson(data) : state.timing,
      lastMessage: data['msg']?.toString(),
    );
  }

  void _handleDeclared(Map<String, dynamic> data) {
    state = state.copyWith(
      gameStatus: 'closed',
      winnerBodgie: data['winnerBodgie'] is num ? (data['winnerBodgie'] as num).toInt() : null,
      winnerName: data['winnerName']?.toString(),
      winnerMultiplier: data['multiplier'] is num ? (data['multiplier'] as num).toInt() : null,
      timing: data['serverTime'] != null ? GreedyTiming.fromJson(data) : state.timing,
      lastMessage: data['msg']?.toString(),
    );
  }

  @override
  void dispose() {
    _socketService.offGreedyEvents();
    super.dispose();
  }
}
