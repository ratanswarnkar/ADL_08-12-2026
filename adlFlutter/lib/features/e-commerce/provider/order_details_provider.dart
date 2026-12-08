import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/model/order_details.dart';
import 'package:grandMastii/features/e-commerce/repository/order_details_repository.dart';

class OrderDetailsRequest {
  final int orderId;
  final int userId;

  const OrderDetailsRequest({required this.orderId, required this.userId});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderDetailsRequest &&
        other.orderId == orderId &&
        other.userId == userId;
  }

  @override
  int get hashCode => Object.hash(orderId, userId);
}

final orderDetailsRepositoryProvider = Provider<OrderDetailsRepository>((ref) {
  return OrderDetailsRepository();
});

final orderDetailsProvider = FutureProvider.autoDispose
    .family<EcomOrderDetails, OrderDetailsRequest>((ref, req) async {
      if (req.orderId <= 0 || req.userId <= 0) {
        throw Exception('Invalid order or user');
      }
      final repository = ref.read(orderDetailsRepositoryProvider);
      return repository.fetchOrderDetails(
        orderId: req.orderId,
        userId: req.userId,
      );
    });
