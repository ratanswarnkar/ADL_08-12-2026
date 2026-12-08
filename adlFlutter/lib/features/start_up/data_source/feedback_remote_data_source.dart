import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

import '../models/feedback_submit_request.dart';

class FeedbackRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse<Map<String, dynamic>>> submitFeedback(
    FeedbackSubmitRequest request,
  ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.submitReport,
        data: request.toJson(),
      );
      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getMyFeedbacks({
    required int userId,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.myReports,
        queryParameters: {'user_id': userId},
      );
      return response;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
