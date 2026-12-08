import 'package:grandMastii/features/e-commerce/data_source/order_history_remote_data_source.dart';
import 'package:grandMastii/features/e-commerce/model/order_history.dart';

class OrderHistoryRepository {
  final OrderHistoryRemoteDataSource _remote;

  OrderHistoryRepository({OrderHistoryRemoteDataSource? remote})
    : _remote = remote ?? OrderHistoryRemoteDataSource();

  Future<List<EcomOrderHistoryItem>> fetchOrdersHistory(int userId) async {
    final response = await _remote.getOrdersHistory(userId);
    if (!response.isSuccess) {
      throw Exception(
        response.error?.message ?? 'Unable to fetch order history',
      );
    }

    final raw = response.data;
    if (raw is! Map<String, dynamic>) {
      throw Exception('Invalid orders-history response format');
    }

    if (raw['success'] != true) {
      throw Exception('Orders-history API returned unsuccessful response');
    }

    final data = raw['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Orders-history data block is missing');
    }

    final orders = data['orders'];
    if (orders is! List) {
      return <EcomOrderHistoryItem>[];
    }

    final parsed = <EcomOrderHistoryItem>[];
    for (final order in orders) {
      if (order is! Map<String, dynamic>) continue;
      final items = order['items'];
      if (items is! List) continue;

      for (final item in items) {
        if (item is! Map<String, dynamic>) continue;
        parsed.add(EcomOrderHistoryItem.fromOrderAndItem(order, item));
      }
    }

    return parsed;
  }
}
