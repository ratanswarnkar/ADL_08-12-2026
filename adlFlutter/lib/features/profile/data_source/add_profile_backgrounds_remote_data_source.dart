import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/profile/models/add_profile_backgrounds_request.dart';
import 'package:grandMastii/features/profile/models/add_profile_backgrounds_response.dart';

class AddProfileBackgroundsRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Add profile background images for a user
  /// POST user-add-profile-backgrounds
  Future<ApiResponse<AddProfileBackgroundsResponse>> addProfileBackgrounds(
    AddProfileBackgroundsRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.userAddProfileBackgrounds,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final addProfileBackgroundsResponse =
              AddProfileBackgroundsResponse.fromJson(response.data!);
          return ApiResponse.success(
            addProfileBackgroundsResponse,
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
                'Failed to parse add profile backgrounds response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to add profile backgrounds'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
