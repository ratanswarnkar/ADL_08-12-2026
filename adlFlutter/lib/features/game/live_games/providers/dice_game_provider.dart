import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import '../models/dice_game_model.dart';
import '../services/live_game_api_service.dart';

class DiceState {
  final int betAmount;
  final String guessType; // 'under' (2..6) | 'lucky' (7) | 'over' (8..12) | 'exact'
  final int? targetNumber; // 1..6 if exact
  final bool isRolling;
  final DiceRollResult? lastResult;
  final List<DiceHistoryItem> history;
  final String? errorMessage;

  const DiceState({
    this.betAmount = 100,
    this.guessType = 'under',
    this.targetNumber,
    this.isRolling = false,
    this.lastResult,
    this.history = const [],
    this.errorMessage,
  });

  DiceState copyWith({
    int? betAmount,
    String? guessType,
    int? targetNumber,
    bool? isRolling,
    DiceRollResult? lastResult,
    List<DiceHistoryItem>? history,
    String? errorMessage,
  }) {
    return DiceState(
      betAmount: betAmount ?? this.betAmount,
      guessType: guessType ?? this.guessType,
      targetNumber: targetNumber ?? this.targetNumber,
      isRolling: isRolling ?? this.isRolling,
      lastResult: lastResult ?? this.lastResult,
      history: history ?? this.history,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final diceGameProvider = StateNotifierProvider<DiceGameNotifier, DiceState>((ref) {
  final api = ref.read(liveGameApiServiceProvider);
  return DiceGameNotifier(ref, api);
});

class DiceGameNotifier extends StateNotifier<DiceState> {
  final Ref _ref;
  final LiveGameApiService _api;

  DiceGameNotifier(this._ref, this._api) : super(const DiceState());

  void setBetAmount(int amount) {
    if (amount > 0) state = state.copyWith(betAmount: amount);
  }

  void setGuessType(String type, {int? targetNumber}) {
    state = state.copyWith(guessType: type, targetNumber: targetNumber);
  }

  /// Roll Dice
  Future<DiceRollResult?> rollDice(int userId) async {
    if (state.isRolling) return null;

    state = state.copyWith(isRolling: true, errorMessage: null);

    try {
      final result = await _api.playDiceGame(
        userId: userId,
        betAmount: state.betAmount,
        guessType: state.guessType,
        targetNumber: state.targetNumber,
      );

      state = state.copyWith(
        isRolling: false,
        lastResult: result,
        errorMessage: !result.isWin && result.msg.isNotEmpty ? result.msg : null,
      );

      // Reload wallet balance
      final walletController = _ref.read(walletControllerProvider.notifier);
      walletController.loadWallet(userId);

      return result;
    } catch (e) {
      state = state.copyWith(isRolling: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> loadHistory(int userId) async {
    try {
      final list = await _api.getDiceHistory(userId);
      state = state.copyWith(history: list);
    } catch (_) {}
  }
}
