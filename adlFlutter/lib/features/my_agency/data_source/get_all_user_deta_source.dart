import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../../../core/api/api_config.dart';

class GetAllUserDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.getAllUsers,
      );

      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}