import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class FavouriteRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<dynamic>> getFavouriteList(int userId) async {
    try {
      await _apiClient.initialize();

      final path = ApiConfig.eComGetFavourite(userId);

      try {
        debugPrint('GetFavourite -> GET $path');
      } catch (_) {}

      final response = await _apiClient.get<dynamic>(path);

      try {
        debugPrint(
          'GetFavourite -> response statusCode: ${response.statusCode} data: ${jsonEncode(response.data)}',
        );
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while fetching favourites: ${e.toString()}',
        ),
      );
    }
  }

  Future<ApiResponse<dynamic>> addFavourite({
    required int userId,
    required int productId,
  }) async {
    try {
      await _apiClient.initialize();

      final payload = {'userId': userId, 'productId': productId};

      try {
        debugPrint(
          'AddFavourite -> POST ${ApiConfig.eComAddFavourite} payload: ${jsonEncode(payload)}',
        );
      } catch (_) {}

      final response = await _apiClient.post<dynamic>(
        ApiConfig.eComAddFavourite,
        data: payload,
      );

      try {
        debugPrint(
          'AddFavourite -> response statusCode: ${response.statusCode} data: ${jsonEncode(response.data)}',
        );
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while adding favourite: ${e.toString()}',
        ),
      );
    }
  }
}
