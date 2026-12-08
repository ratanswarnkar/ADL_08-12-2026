import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/quit_family_request.dart';
import 'package:grandMastii/features/family/models/quit_family_response.dart';

class QuitFamilyRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Quit / leave a family
  Future<ApiResponse<QuitFamilyResponse>> quitFamily(
    QuitFamilyRequest request,
  ) async {
    try {
      debugPrint('[QuitFamily] API called - familyId: ${request.familyId}, userId: ${request.userId}');
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.quitFamily,
        data: request.toJson(),
      );

      debugPrint('[QuitFamily] API response received - success: ${response.isSuccess}');
      if (response.isSuccess && response.data != null) {
        try {
          final quitFamilyResponse =
              QuitFamilyResponse.fromJson(response.data!);
          debugPrint('[QuitFamily] API success - message: ${quitFamilyResponse.message}');
          return ApiResponse.success(
            quitFamilyResponse,
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
                'Failed to parse quit family response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to quit family'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
