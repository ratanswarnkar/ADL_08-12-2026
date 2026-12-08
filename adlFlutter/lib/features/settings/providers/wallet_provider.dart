import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../../profile/repository/profile_repository.dart';
import '../repository/wallet_repository.dart';
import 'wallet_state.dart';

class WalletController extends StateNotifier<WalletState> {
  WalletController() : super(const WalletState());

  final WalletRepository _repository = WalletRepository();
  bool _bootstrapInFlight = false;

  /// Load wallet for user from local DB into provider state.
  Future<void> loadWallet(int userId) async {
    // Don't flash loading if we already have a balance — gift UI must stay snappy.
    if (state.wallet == null) {
      state = state.copyWith(status: WalletStatus.loading);
    }

    try {
      final wallet = await _repository.getWallet(userId);
      state = WalletState(
        status: WalletStatus.loaded,
        wallet: wallet,
      );
    } catch (e) {
      state = state.copyWith(
        status: WalletStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Fetch profile (syncs wallet to local DB), then refresh provider state.
  Future<void> bootstrap(int userId, {bool forceRefresh = false}) async {
    if (_bootstrapInFlight) return;
    _bootstrapInFlight = true;
    state = state.copyWith(status: WalletStatus.loading);
    try {
      final profileRepo = ProfileRepository();
      await profileRepo.fetchAndSaveProfile(
        userId,
        userId,
        forceRefresh: forceRefresh,
        useServerGold: forceRefresh,
        waitForInProgress: true,
      );
    } catch (_) {
      // Profile fetch failed — still try local wallet below.
    }
    try {
      final wallet = await _repository.getWallet(userId);
      state = WalletState(
        status: WalletStatus.loaded,
        wallet: wallet,
      );
    } catch (e) {
      state = state.copyWith(
        status: WalletStatus.error,
        errorMessage: e.toString(),
      );
    } finally {
      _bootstrapInFlight = false;
    }
  }

  /// Refresh from local DB (e.g. after profile sync or gift deduction).
  Future<void> refreshFromLocal(int userId) => loadWallet(userId);

  /// Update wallet balance
  Future<void> updateWalletBalance({
    required int userId,
    required int diamonds,
    required int gold,
  }) async {
    try {
      await _repository.updateWalletBalance(
        userId: userId,
        diamonds: diamonds,
        gold: gold,
      );

      // Reload wallet after update
      await loadWallet(userId);
    } catch (e) {
      state = state.copyWith(
        status: WalletStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Add diamonds to wallet
  Future<void> addDiamonds(int userId, int diamondsToAdd) async {
    try {
      await _repository.addDiamonds(userId, diamondsToAdd);
      await loadWallet(userId);
    } catch (e) {
      state = state.copyWith(
        status: WalletStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Add gold to wallet
  Future<void> addGold(int userId, int goldToAdd) async {
    try {
      await _repository.addGold(userId, goldToAdd);
      await loadWallet(userId);
    } catch (e) {
      state = state.copyWith(
        status: WalletStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Deduct gold immediately in memory, then persist. Returns false if insufficient.
  Future<bool> deductGold(int userId, int amount) async {
    if (amount <= 0) return true;
    try {
      final current = state.wallet;
      if (current != null) {
        if (current.gold < amount) return false;
        state = WalletState(
          status: WalletStatus.loaded,
          wallet: current.copyWith(gold: current.gold - amount),
        );
        unawaited(
          _repository.deductGold(userId, amount).then((ok) {
            if (!ok && mounted) unawaited(loadWallet(userId));
          }).catchError((_) {
            if (mounted) unawaited(loadWallet(userId));
          }),
        );
        return true;
      }

      final ok = await _repository.deductGold(userId, amount);
      if (ok) await loadWallet(userId);
      return ok;
    } catch (e) {
      state = state.copyWith(
        status: WalletStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final walletControllerProvider =
    StateNotifierProvider<WalletController, WalletState>(
  (ref) => WalletController(),
);

final walletProvider = Provider((ref) {
  final state = ref.watch(walletControllerProvider);
  return state.wallet;
});
