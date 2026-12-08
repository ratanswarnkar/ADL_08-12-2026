import 'package:grandMastii/features/settings/models/gold_package.dart';
import 'package:grandMastii/features/settings/repository/gold_purchase_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'wallet_provider.dart';

enum GoldPurchaseStatus { initial, loading, success, error }

class GoldPurchaseState {
  final GoldPurchaseStatus status;
  final String? errorMessage;
  final String? successMessage;

  const GoldPurchaseState({
    this.status = GoldPurchaseStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  GoldPurchaseState copyWith({
    GoldPurchaseStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return GoldPurchaseState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class GoldPurchaseController extends StateNotifier<GoldPurchaseState> {
  GoldPurchaseController(this.ref) : super(const GoldPurchaseState());

  final Ref ref;
  final GoldPurchaseRepository _repository = GoldPurchaseRepository();

  /// Purchase gold package
  Future<bool> purchaseGoldPackage({
    required int userId,
    required GoldPackage package,
    required String paymentMethod,
    String? transactionId,
    String? response,
  }) async {
    state = state.copyWith(status: GoldPurchaseStatus.loading);

    try {
      final apiResponse = await _repository.purchaseGoldPackage(
        userId: userId,
        packageId: package.id,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
        response: response,
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final responseData = apiResponse.data!;

        // API may return wallet in "wallet" object (real-time balance) or top-level
        int diamonds;
        int gold;
        final walletObj = responseData['wallet'] as Map<String, dynamic>?;
        if (walletObj != null) {
          diamonds = walletObj['diamonds'] as int? ?? walletObj['diamond'] as int? ?? 0;
          gold = walletObj['golds'] as int? ?? walletObj['gold'] as int? ?? 0;
        } else {
          diamonds = responseData['diamonds'] as int? ?? 0;
          gold = responseData['golds'] as int? ?? 0;
        }

        await ref.read(walletControllerProvider.notifier).updateWalletBalance(
          userId: userId,
          diamonds: diamonds,
          gold: gold,
        );

        state = state.copyWith(
          status: GoldPurchaseStatus.success,
          successMessage:
          responseData['message'] as String? ?? 'Purchase successful',
        );

        return true;
      } else {
        state = state.copyWith(
          status: GoldPurchaseStatus.error,
          errorMessage: apiResponse.error?.message ?? 'Purchase failed',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: GoldPurchaseStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Exchange diamonds to gold
  Future<bool> exchangeDiamondToGold({
    required int userId,
    required int diamonds,
  }) async {
    state = state.copyWith(status: GoldPurchaseStatus.loading);

    try {
      final apiResponse = await _repository.exchangeDiamondToGold(
        userId: userId,
        diamonds: diamonds,
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final responseData = apiResponse.data!;
        // API returns wallet balances inside "wallet" object
        final wallet = responseData['wallet'] as Map<String, dynamic>?;
        final newDiamonds = wallet?['diamonds'] as int? ?? 0;
        final newGold = wallet?['golds'] as int? ?? 0;

        await ref.read(walletControllerProvider.notifier).updateWalletBalance(
          userId: userId,
          diamonds: newDiamonds,
          gold: newGold,
        );

        state = state.copyWith(
          status: GoldPurchaseStatus.success,
          successMessage:
          responseData['message'] as String? ?? 'Exchange successful',
        );

        return true;
      } else {
        state = state.copyWith(
          status: GoldPurchaseStatus.error,
          errorMessage: apiResponse.error?.message ?? 'Exchange failed',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: GoldPurchaseStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const GoldPurchaseState();
  }
}

final goldPurchaseControllerProvider =
StateNotifierProvider<GoldPurchaseController, GoldPurchaseState>(
      (ref) => GoldPurchaseController(ref),
);
