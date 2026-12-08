import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/user_level_response.dart';

class UserLevelRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Get user level data from API
  Future<ApiResponse<UserLevelResponse>> getUserLevelData(int userId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.getUserLevel(userId),
      );

      if (response.isSuccess && response.data != null) {
        try {
          final userLevelResponse = UserLevelResponse.fromJson(response.data!);
          return ApiResponse.success(userLevelResponse, response.statusCode);
        } catch (e) {
          print('Parse error: $e');
          print('Response data: ${response.data}');
          return ApiResponse.error(
            ApiError.clientError('Failed to parse response: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to fetch user level data'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}