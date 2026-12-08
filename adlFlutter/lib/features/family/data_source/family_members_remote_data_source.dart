import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/family_members_response.dart';

class FamilyMembersRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<FamilyMembersResponse>> getFamilyMembers(
    int familyId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.familyMembers(familyId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = FamilyMembersResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse family members: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to load family members'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
