import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/update_family_announcement_request.dart';
import 'package:grandMastii/features/family/models/update_family_request.dart';
import 'package:grandMastii/features/family/models/update_family_response.dart';

class UpdateFamilyRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<UpdateFamilyResponse>> updateFamily(
    UpdateFamilyRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.familyUpdate(request.familyId),
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = UpdateFamilyResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse update family response: $e'),
          );
        }
      }

      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to update family'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<UpdateFamilyResponse>> updateFamilyAnnouncement(
    UpdateFamilyAnnouncementRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.familyUpdate(request.familyId),
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = UpdateFamilyResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
              'Failed to parse update family announcement response: $e',
            ),
          );
        }
      }

      return ApiResponse.error(
        response.error ??
            ApiError.networkError('Failed to update family announcement'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError(
          'Unexpected error: ${e.toString()}',
        ),
      );
    }
  }
}

