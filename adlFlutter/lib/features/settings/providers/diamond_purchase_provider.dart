import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../models/diamond_package.dart';
import '../repository/diamond_purchase_repository.dart';
import 'wallet_provider.dart';

enum DiamondPurchaseStatus { initial, loading, success, error }

class DiamondPurchaseState {
  final DiamondPurchaseStatus status;
  final String? errorMessage;
  final String? successMessage;

  const DiamondPurchaseState({
    this.status = DiamondPurchaseStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  DiamondPurchaseState copyWith({
    DiamondPurchaseStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return DiamondPurchaseState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class DiamondPurchaseController extends StateNotifier<DiamondPurchaseState> {
  DiamondPurchaseController(this.ref) : super(const DiamondPurchaseState());

  final Ref ref;
  final DiamondPurchaseRepository _repository = DiamondPurchaseRepository();

  /// Purchase diamond package
  Future<bool> purchaseDiamondPackage({
    required int userId,
    required DiamondPackage package,
    required String paymentMethod,
    String? transactionId,
    String? response,
  }) async {
    state = state.copyWith(status: DiamondPurchaseStatus.loading);

    try {
      final apiResponse = await _repository.purchaseDiamondPackage(
        userId: userId,
        packageId: package.id,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
        response: response,
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final responseData = apiResponse.data!;

        // Update wallet with new balances
        final diamonds = responseData['diamonds'] as int? ?? 0;
        final gold = responseData['golds'] as int? ?? 0;

        // Update wallet balance
        await ref.read(walletControllerProvider.notifier).updateWalletBalance(
          userId: userId,
          diamonds: diamonds,
          gold: gold,
        );

        state = state.copyWith(
          status: DiamondPurchaseStatus.success,
          successMessage: responseData['message'] as String? ?? 'Purchase successful',
        );

        return true;
      } else {
        state = state.copyWith(
          status: DiamondPurchaseStatus.error,
          errorMessage: apiResponse.error?.message ?? 'Purchase failed',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: DiamondPurchaseStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const DiamondPurchaseState();
  }
}

final diamondPurchaseControllerProvider =
    StateNotifierProvider<DiamondPurchaseController, DiamondPurchaseState>(
  (ref) => DiamondPurchaseController(ref),
);
