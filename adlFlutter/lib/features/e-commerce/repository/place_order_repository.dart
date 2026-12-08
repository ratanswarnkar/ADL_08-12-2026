import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/e-commerce/data_source/place_order_remote_data_source.dart';
import 'package:grandMastii/features/e-commerce/model/place_order.dart';

class PlaceOrderRepository {
  final PlaceOrderRemoteDataSource _remote;

  PlaceOrderRepository({PlaceOrderRemoteDataSource? remote})
    : _remote = remote ?? PlaceOrderRemoteDataSource();

  Future<ApiResponse<PlaceOrderResponse>> placeOrder(
    PlaceOrderRequest request,
  ) async {
    final response = await _remote.placeOrder(request);

    if (!response.isSuccess) {
      return ApiResponse.error(
        response.error ?? ApiError.serverError('Unable to place order'),
        response.statusCode,
      );
    }

    final raw = response.data;
    if (raw is! Map<String, dynamic>) {
      return ApiResponse.error(
        ApiError.serverError('Invalid place order response'),
        response.statusCode,
      );
    }

    return ApiResponse.success(
      PlaceOrderResponse.fromJson(raw),
      response.statusCode,
    );
  }
}
