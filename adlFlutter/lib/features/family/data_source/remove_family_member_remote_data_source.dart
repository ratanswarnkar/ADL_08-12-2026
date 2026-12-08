import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/remove_family_member_request.dart';
import 'package:grandMastii/features/family/models/remove_family_member_response.dart';

class RemoveFamilyMemberRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Remove a member from the family
  Future<ApiResponse<RemoveFamilyMemberResponse>> removeMember(
    RemoveFamilyMemberRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.familyRemoveMember,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final parsed = RemoveFamilyMemberResponse.fromJson(response.data!);
          return ApiResponse.success(parsed, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
              'Failed to parse remove member response: $e',
            ),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to remove family member'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
