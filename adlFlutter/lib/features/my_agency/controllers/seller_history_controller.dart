import 'package:state_notifier/state_notifier.dart';

import '../providers/seller_history_state.dart';
import '../repository/seller_history_repository.dart';

class SellerHistoryController extends StateNotifier<SellerHistoryState> {
  SellerHistoryController() : super(const SellerHistoryState());

  final SellerHistoryRepository _repository = SellerHistoryRepository();

  /// Fetch seller history
  Future<void> loadHistory(int sellerId) async {
    state = state.copyWith(status: SellerHistoryStatus.loading);

    try {
      final response = await _repository.getSellerHistory(sellerId);

      if (response.isSuccess && response.data != null) {
        state = state.copyWith(
          status: SellerHistoryStatus.loaded,
          items: response.data!,
          errorMessage: null,
        );
      } else {
        state = state.copyWith(
          status: SellerHistoryStatus.error,
          errorMessage: response.error?.message ?? 'Failed to load history',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: SellerHistoryStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    state = const SellerHistoryState();
  }
}
