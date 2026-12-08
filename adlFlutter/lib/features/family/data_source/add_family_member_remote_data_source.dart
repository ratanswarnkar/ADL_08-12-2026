import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/models/add_family_member_request.dart';
import 'package:grandMastii/features/family/models/add_family_member_response.dart';

class AddFamilyMemberRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Add a member to a family
  Future<ApiResponse<AddFamilyMemberResponse>> addFamilyMember(
    AddFamilyMemberRequest request,
  ) async {
    try {
      // ignore: avoid_print
      print('[AddFamilyMember] API call: ${request.toJson()}');
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.addFamilyMember,
        data: request.toJson(),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final addFamilyMemberResponse =
              AddFamilyMemberResponse.fromJson(response.data!);
          return ApiResponse.success(
            addFamilyMemberResponse,
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError(
                'Failed to parse add family member response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to add family member'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
