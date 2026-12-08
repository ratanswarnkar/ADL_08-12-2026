import 'package:state_notifier/state_notifier.dart';

import '../providers/seller_transfer_state.dart';
import '../repository/seller_transfer_repository.dart';

class SellerTransferController extends StateNotifier<SellerTransferState> {
  SellerTransferController() : super(const SellerTransferState());

  final SellerTransferRepository _repository = SellerTransferRepository();

  /// Transfer gold from seller to user
  Future<bool> transfer({
    required int sellerId,
    required int userId,
    required int goldAmount,
  }) async {
    state = state.copyWith(status: SellerTransferStatus.loading);

    try {
      final response = await _repository.sellerTransfer(
        sellerId: sellerId,
        userId: userId,
        goldAmount: goldAmount,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        final message = data['message'] as String?;
        final transferData = data['data'] as Map<String, dynamic>?;
        final orderNumber = transferData?['orderNumber'] as String?;

        state = state.copyWith(
          status: SellerTransferStatus.success,
          successMessage: message ?? 'Transfer successful.',
          orderNumber: orderNumber,
        );
        return true;
      } else {
        state = state.copyWith(
          status: SellerTransferStatus.error,
          errorMessage: response.error?.message ??
              'Failed to transfer. Please try again.',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: SellerTransferStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const SellerTransferState();
  }
}
