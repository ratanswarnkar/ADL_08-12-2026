import '../models/seller_history_item.dart';

enum SellerHistoryStatus { initial, loading, loaded, error }

class SellerHistoryState {
  final SellerHistoryStatus status;
  final List<SellerHistoryItem> items;
  final String? errorMessage;

  const SellerHistoryState({
    this.status = SellerHistoryStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  SellerHistoryState copyWith({
    SellerHistoryStatus? status,
    List<SellerHistoryItem>? items,
    String? errorMessage,
  }) {
    return SellerHistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
