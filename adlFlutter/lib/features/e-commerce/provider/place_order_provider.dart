import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/repository/place_order_repository.dart';

final placeOrderRepositoryProvider = Provider<PlaceOrderRepository>((ref) {
  return PlaceOrderRepository();
});
