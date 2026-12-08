import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import '../models/spin_game_model.dart';
import '../services/live_game_api_service.dart';

class SpinState {
  final int selectedTier; // 100, 1000, 10000
  final List<SpinItem> items;
  final bool isLoading;
  final bool isSpinning;
  final SpinPlayResult? lastResult;
  final List<SpinHistoryItem> history;
  final String? errorMessage;

  const SpinState({
    this.selectedTier = 100,
    this.items = const [],
    this.isLoading = false,
    this.isSpinning = false,
    this.lastResult,
    this.history = const [],
    this.errorMessage,
  });

  SpinState copyWith({
    int? selectedTier,
    List<SpinItem>? items,
    bool? isLoading,
    bool? isSpinning,
    SpinPlayResult? lastResult,
    List<SpinHistoryItem>? history,
    String? errorMessage,
  }) {
    return SpinState(
      selectedTier: selectedTier ?? this.selectedTier,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isSpinning: isSpinning ?? this.isSpinning,
      lastResult: lastResult ?? this.lastResult,
      history: history ?? this.history,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final spinGameProvider = StateNotifierProvider<SpinGameNotifier, SpinState>((ref) {
  final api = ref.read(liveGameApiServiceProvider);
  return SpinGameNotifier(ref, api);
});

class SpinGameNotifier extends StateNotifier<SpinState> {
  final Ref _ref;
  final LiveGameApiService _api;

  SpinGameNotifier(this._ref, this._api) : super(const SpinState()) {
    loadItems(state.selectedTier);
  }

  /// Change tier (100, 1000, 10000) and fetch wheel items
  Future<void> changeTier(int tier) async {
    if (state.selectedTier == tier && state.items.isNotEmpty) return;
    state = state.copyWith(selectedTier: tier, isLoading: true);
    await loadItems(tier);
  }

  Future<void> loadItems(int tier) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _api.getSpinItems(tier);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Execute Spin
  Future<SpinPlayResult?> playSpin(int userId) async {
    if (state.isSpinning || state.items.isEmpty) return null;

    state = state.copyWith(isSpinning: true, errorMessage: null);

    try {
      final result = await _api.playSpin(
        userId: userId,
        tier: state.selectedTier,
        currentItems: state.items,
      );

      state = state.copyWith(
        isSpinning: false,
        lastResult: result,
        errorMessage: result.err ? result.msg : null,
      );

      if (!result.err) {
        // Sync local wallet
        final walletController = _ref.read(walletControllerProvider.notifier);
        walletController.loadWallet(userId);
      }

      return result;
    } catch (e) {
      state = state.copyWith(isSpinning: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> loadHistory(int userId) async {
    try {
      final list = await _api.getSpinHistory(userId);
      state = state.copyWith(history: list);
    } catch (_) {}
  }
}
