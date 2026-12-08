import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/model/order_history.dart';
import 'package:grandMastii/features/e-commerce/repository/order_history_repository.dart';

final orderHistoryRepositoryProvider = Provider<OrderHistoryRepository>((ref) {
  return OrderHistoryRepository();
});

final orderHistoryListProvider = FutureProvider.autoDispose
    .family<List<EcomOrderHistoryItem>, int>((ref, userId) async {
      if (userId <= 0) return <EcomOrderHistoryItem>[];
      final repository = ref.read(orderHistoryRepositoryProvider);
      return repository.fetchOrdersHistory(userId);
    });
