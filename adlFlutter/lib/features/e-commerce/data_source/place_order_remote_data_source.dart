import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/e-commerce/model/place_order.dart';

class PlaceOrderRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<dynamic>> placeOrder(PlaceOrderRequest request) async {
    try {
      await _apiClient.initialize();
      final payload = request.toJson();

      try {
        debugPrint(
          'PlaceOrder -> POST ${ApiConfig.eComPlaceOrder} payload: ${jsonEncode(payload)}',
        );
      } catch (_) {}

      final response = await _apiClient.post<dynamic>(
        ApiConfig.eComPlaceOrder,
        data: payload,
      );

      try {
        debugPrint('PlaceOrder -> response: ${jsonEncode(response.data)}');
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while placing order: ${e.toString()}',
        ),
      );
    }
  }
}
