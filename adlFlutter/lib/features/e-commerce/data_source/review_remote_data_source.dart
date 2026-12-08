import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class ReviewRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// POST ecommerce/add-review
  /// Payload: { productId, userId, rating, review }
  Future<ApiResponse<dynamic>> addReview({
    required int productId,
    required int userId,
    required int rating,
    required String review,
  }) async {
    try {
      await _apiClient.initialize();

      final payload = {
        'productId': productId,
        'userId': userId,
        'rating': rating,
        'review': review,
      };

      try {
        debugPrint(
          'AddReview -> POST ${ApiConfig.eComAddReview} payload: ${jsonEncode(payload)}',
        );
      } catch (_) {}

      final response = await _apiClient.post<dynamic>(
        ApiConfig.eComAddReview,
        data: payload,
      );

      try {
        debugPrint(
          'AddReview -> response statusCode: ${response.statusCode} data: ${jsonEncode(response.data)}',
        );
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while submitting review: ${e.toString()}',
        ),
      );
    }
  }
}
