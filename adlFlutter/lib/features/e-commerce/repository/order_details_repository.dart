import 'package:grandMastii/features/e-commerce/data_source/order_details_remote_data_source.dart';
import 'package:grandMastii/features/e-commerce/model/order_details.dart';

class OrderDetailsRepository {
  final OrderDetailsRemoteDataSource _remote;

  OrderDetailsRepository({OrderDetailsRemoteDataSource? remote})
    : _remote = remote ?? OrderDetailsRemoteDataSource();

  Future<EcomOrderDetails> fetchOrderDetails({
    required int orderId,
    required int userId,
  }) async {
    final response = await _remote.getOrderDetails(
      orderId: orderId,
      userId: userId,
    );

    if (!response.isSuccess) {
      throw Exception(
        response.error?.message ?? 'Unable to fetch order details',
      );
    }

    final raw = response.data;
    if (raw is! Map<String, dynamic>) {
      throw Exception('Invalid order-details response format');
    }

    if (raw['success'] != true) {
      throw Exception(
        raw['message']?.toString() ??
            'Order-details API returned unsuccessful response',
      );
    }

    final data = raw['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Order-details data block is missing');
    }

    return EcomOrderDetails.fromJson(data);
  }
}
