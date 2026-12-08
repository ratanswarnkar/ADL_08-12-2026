import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/family_history_response.dart';

class FamilyHistoryRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<FamilyHistoryResponse>> getFamilyHistory(
    int familyId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.familyHistory(familyId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = FamilyHistoryResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
              'Failed to parse family history: $e',
            ),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to load family history'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
