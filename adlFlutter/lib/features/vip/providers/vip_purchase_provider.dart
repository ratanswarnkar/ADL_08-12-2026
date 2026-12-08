import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../../settings/providers/wallet_provider.dart';
import '../repository/vip_purchase_repository.dart';

enum VipPurchaseStatus { initial, loading, success, error }

class VipPurchaseState {
  final VipPurchaseStatus status;
  final String? errorMessage;
  final String? successMessage;

  const VipPurchaseState({
    this.status = VipPurchaseStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  VipPurchaseState copyWith({
    VipPurchaseStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return VipPurchaseState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class VipPurchaseController extends StateNotifier<VipPurchaseState> {
  VipPurchaseController(this.ref) : super(const VipPurchaseState());

  final Ref ref;
  final VipPurchaseRepository _repository = VipPurchaseRepository();

  /// Purchase VIP level (paid with gold)
  Future<bool> purchaseVipLevel({
    required int userId,
    required int vipLevelId,
    required int amount,
  }) async {
    state = state.copyWith(status: VipPurchaseStatus.loading);

    try {
      final apiResponse = await _repository.purchaseVipLevel(
        userId: userId,
        vipLevelId: vipLevelId,
        amount: amount,
      );

      if (apiResponse.isSuccess && apiResponse.data != null) {
        final responseData = apiResponse.data!;

        // Update wallet if response contains balance
        final remainingGold = responseData['remaining_gold'] as int?;
        final remainingDiamonds = responseData['remaining_diamonds'] as int?;
        if (remainingGold != null || remainingDiamonds != null) {
          final walletState = ref.read(walletControllerProvider);
          final currentGold = walletState.wallet?.gold ?? 0;
          final currentDiamonds = walletState.wallet?.diamonds ?? 0;
          await ref.read(walletControllerProvider.notifier).updateWalletBalance(
                userId: userId,
                diamonds: remainingDiamonds ?? currentDiamonds,
                gold: remainingGold ?? currentGold,
              );
        }

        final message = responseData['message'] as String? ??
            'VIP level activated successfully';

        state = state.copyWith(
          status: VipPurchaseStatus.success,
          successMessage: message,
        );
        return true;
      } else {
        String errorMessage = 'VIP purchase failed';
        if (apiResponse.error != null &&
            apiResponse.error!.message.isNotEmpty) {
          errorMessage = apiResponse.error!.message;
        } else if (apiResponse.data != null &&
            apiResponse.data is Map<String, dynamic>) {
          final responseData = apiResponse.data as Map<String, dynamic>;
          errorMessage = responseData['message'] as String? ??
              responseData['error'] as String? ??
              responseData['error_message'] as String? ??
              responseData['msg'] as String? ??
              errorMessage;
        }
        state = state.copyWith(
          status: VipPurchaseStatus.error,
          errorMessage: errorMessage,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: VipPurchaseStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const VipPurchaseState();
  }
}

final vipPurchaseControllerProvider =
    StateNotifierProvider<VipPurchaseController, VipPurchaseState>(
  (ref) => VipPurchaseController(ref),
);
