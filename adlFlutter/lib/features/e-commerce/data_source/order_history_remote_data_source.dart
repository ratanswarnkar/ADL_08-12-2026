import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class OrderHistoryRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<dynamic>> getOrdersHistory(int userId) async {
    try {
      await _apiClient.initialize();
      final path = ApiConfig.eComOrdersHistory(userId);
      final response = await _apiClient.get<dynamic>(path);

      try {
        debugPrint(
          'OrdersHistory -> GET $path response: ${jsonEncode(response.data)}',
        );
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while fetching order history: ${e.toString()}',
        ),
      );
    }
  }
}
