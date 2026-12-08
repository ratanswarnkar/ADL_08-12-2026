import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class AddressRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<dynamic>> getAllAddresses(int userId) async {
    try {
      await _apiClient.initialize();
      final path = ApiConfig.eComGetAllAddresses(userId);
      final response = await _apiClient.get<dynamic>(path);

      try {
        debugPrint('GetAllAddresses -> GET $path response: ${jsonEncode(response.data)}');
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while fetching addresses: ${e.toString()}',
        ),
      );
    }
  }

  Future<ApiResponse<dynamic>> addEditAddress(
    Map<String, dynamic> payload,
  ) async {
    try {
      await _apiClient.initialize();

      try {
        debugPrint(
          'AddEditAddress -> POST ${ApiConfig.eComAddEditAddress} payload: ${jsonEncode(payload)}',
        );
      } catch (_) {}

      final response = await _apiClient.post<dynamic>(
        ApiConfig.eComAddEditAddress,
        data: payload,
      );

      try {
        debugPrint(
          'AddEditAddress -> response: ${jsonEncode(response.data)}',
        );
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while saving address: ${e.toString()}',
        ),
      );
    }
  }

  Future<ApiResponse<dynamic>> deleteAddress({
    required int userId,
    required int addressId,
  }) async {
    try {
      await _apiClient.initialize();

      final payload = {
        'userId': userId,
        'addressId': addressId,
      };

      try {
        debugPrint(
          'DeleteAddress -> DELETE ${ApiConfig.eComDeleteAddress} payload: ${jsonEncode(payload)}',
        );
      } catch (_) {}

      final response = await _apiClient.delete<dynamic>(
        ApiConfig.eComDeleteAddress,
        data: payload,
      );

      try {
        debugPrint('DeleteAddress -> response: ${jsonEncode(response.data)}');
      } catch (_) {}

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error while deleting address: ${e.toString()}',
        ),
      );
    }
  }
}
