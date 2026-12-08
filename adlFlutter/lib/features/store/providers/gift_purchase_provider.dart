import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../repository/gift_purchase_repository.dart';
import '../data_source/gift_transaction_local_data_source.dart';
import '../models/gift_transaction.dart';
import '../../settings/providers/wallet_provider.dart';
import 'gift_transaction_provider.dart';

enum GiftPurchaseStatus { initial, loading, success, error }

class GiftPurchaseState {
  final GiftPurchaseStatus status;
  final String? errorMessage;
  final String? successMessage;

  const GiftPurchaseState({
    this.status = GiftPurchaseStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  GiftPurchaseState copyWith({
    GiftPurchaseStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return GiftPurchaseState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class GiftPurchaseController extends StateNotifier<GiftPurchaseState> {
  GiftPurchaseController(this.ref) : super(const GiftPurchaseState());

  final Ref ref;
  final GiftPurchaseRepository _repository = GiftPurchaseRepository();
  final GiftTransactionLocalDataSource _localDataSource =
      GiftTransactionLocalDataSource();

  /// Purchase gift
  Future<bool> purchaseGift({
    required int userId,
    required int giftId,
  }) async {
    state = state.copyWith(status: GiftPurchaseStatus.loading);

    try {
      final apiResponse = await _repository.purchaseGift(
        userId: userId,
        giftId: giftId,
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final responseData = apiResponse.data!;

        // Update wallet with remaining_diamonds from response
        final remainingDiamonds = responseData['remaining_diamonds'] as int?;
        if (remainingDiamonds != null) {
          // Get current wallet to preserve gold value
          final walletState = ref.read(walletControllerProvider);
          final currentGold = walletState.wallet?.gold ?? 0;

          // Update wallet balance with remaining diamonds
          await ref.read(walletControllerProvider.notifier).updateWalletBalance(
                userId: userId,
                diamonds: remainingDiamonds,
                gold: currentGold,
              );
        }

        // Save gift transaction to local database
        final purchaseData = responseData['purchaseData'] as Map<String, dynamic>?;
        if (purchaseData != null) {
          try {
            final transaction = GiftTransaction.fromJson(purchaseData);
            await _localDataSource.saveGiftTransaction(transaction);
            // Invalidate backpack provider so it shows new item in real-time
            ref.invalidate(giftTransactionsProvider(userId));
            ref.invalidate(availableGiftTransactionsProvider(userId));
            ref.invalidate(purchasedGiftsByCategoryProvider(userId));
          } catch (e) {
            // Log error but don't fail the purchase
            print('[GiftPurchaseController] Error saving transaction to local DB: $e');
          }
        }

        // Extract success message from response
        final message = responseData['message'] as String? ?? 'Gift purchased successfully';

        state = state.copyWith(
          status: GiftPurchaseStatus.success,
          successMessage: message,
        );

        return true;
      } else {
        // Extract error message - check multiple possible sources
        String errorMessage = 'Gift purchase failed';
        
        if (apiResponse.error != null && apiResponse.error!.message.isNotEmpty) {
          errorMessage = apiResponse.error!.message;
        } else if (apiResponse.data != null && apiResponse.data is Map<String, dynamic>) {
          final responseData = apiResponse.data as Map<String, dynamic>;
          errorMessage = responseData['message'] as String? ??
              responseData['error'] as String? ??
              responseData['error_message'] as String? ??
              responseData['msg'] as String? ??
              errorMessage;
        }

        state = state.copyWith(
          status: GiftPurchaseStatus.error,
          errorMessage: errorMessage,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: GiftPurchaseStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const GiftPurchaseState();
  }
}

final giftPurchaseControllerProvider =
    StateNotifierProvider<GiftPurchaseController, GiftPurchaseState>(
  (ref) => GiftPurchaseController(ref),
);
