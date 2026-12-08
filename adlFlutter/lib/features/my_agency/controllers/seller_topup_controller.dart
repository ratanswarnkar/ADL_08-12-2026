import 'package:state_notifier/state_notifier.dart';

import '../providers/seller_topup_state.dart';
import '../repository/seller_topup_repository.dart';

class SellerTopupController extends StateNotifier<SellerTopupState> {
  SellerTopupController() : super(const SellerTopupState());

  final SellerTopupRepository _repository = SellerTopupRepository();

  /// Add gold to seller account
  Future<bool> topup({
    required int sellerId,
    required int goldAmount,
  }) async {
    state = state.copyWith(status: SellerTopupStatus.loading);

    try {
      final response = await _repository.sellerTopup(
        sellerId: sellerId,
        goldAmount: goldAmount,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        final message = data['message'] as String?;
        final topupData = data['data'] as Map<String, dynamic>?;
        final goldAmountAdded = topupData?['gold_amount'] as int?;
        final orderNumber = topupData?['orderNumber'] as String?;

        state = state.copyWith(
          status: SellerTopupStatus.success,
          successMessage: message ?? 'Coins added successfully.',
          goldAmount: goldAmountAdded ?? goldAmount,
          orderNumber: orderNumber,
        );
        return true;
      } else {
        state = state.copyWith(
          status: SellerTopupStatus.error,
          errorMessage: response.error?.message ??
              'Failed to add coins. Please try again.',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: SellerTopupStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void reset() {
    state = const SellerTopupState();
  }
}
