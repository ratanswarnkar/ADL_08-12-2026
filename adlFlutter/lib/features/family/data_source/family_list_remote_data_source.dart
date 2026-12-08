import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/family_list_response.dart';

class FamilyListRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Get family list from API
  Future<ApiResponse<FamilyListResponse>> getFamilyList() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.familyList,
      );

      if (response.isSuccess && response.data != null) {
        try {
          final familyListResponse =
              FamilyListResponse.fromJson(response.data!);
          return ApiResponse.success(
            familyListResponse,
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse family list: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to fetch family list'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
