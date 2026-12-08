import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/create_family_request.dart';
import 'package:grandMastii/features/family/models/create_family_response.dart';

class CreateFamilyRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Create a new family
  Future<ApiResponse<CreateFamilyResponse>> createFamily(
    CreateFamilyRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.createFamily,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final createFamilyResponse =
              CreateFamilyResponse.fromJson(response.data!);
          return ApiResponse.success(
            createFamilyResponse,
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse create family response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to create family'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
