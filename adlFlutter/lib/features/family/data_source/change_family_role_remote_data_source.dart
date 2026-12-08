import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/change_family_role_request.dart';
import 'package:grandMastii/features/family/models/change_family_role_response.dart';

class ChangeFamilyRoleRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Change a family member's role
  Future<ApiResponse<ChangeFamilyRoleResponse>> changeRole(
    ChangeFamilyRoleRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.familyChangeRole,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = ChangeFamilyRoleResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
              'Failed to parse change role response: $e',
            ),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to change member role'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
