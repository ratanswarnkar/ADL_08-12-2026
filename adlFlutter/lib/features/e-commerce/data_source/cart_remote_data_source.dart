import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class CartRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Add item to cart. Accepts the request payload (product_id, qty, variant, etc.)
  Future<ApiResponse<dynamic>> addToCart(Map<String, dynamic> payload) async {
    try {
      await _apiClient.initialize();

      try {
        debugPrint('AddToCart -> POST ${ApiConfig.eComAddToCart} payload: ${jsonEncode(payload)}');
      } catch (_) {}

      final response = await _apiClient.post<dynamic>(ApiConfig.eComAddToCart, data: payload);

      try {
        debugPrint('AddToCart -> response statusCode: ${response.statusCode} data: ${jsonEncode(response.data)}');
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error while adding to cart: ${e.toString()}'),
      );
    }
  }

  /// Fetch the cart for the given user id
  Future<ApiResponse<dynamic>> viewCart(int userId) async {
    try {
      await _apiClient.initialize();

      final path = 'ecommerce/view-cart/$userId';
      final response = await _apiClient.get<dynamic>(path);

      try {
        debugPrint('ViewCart -> GET $path response: ${jsonEncode(response.data)}');
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error while fetching cart: ${e.toString()}'),
      );
    }
  }
}
