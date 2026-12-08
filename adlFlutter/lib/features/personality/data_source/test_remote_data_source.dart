import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/question.dart';

class TestRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Fetch test with questions by test ID
  Future<ApiResponse<TestWithQuestions>> getTest(int testId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${ApiConfig.getTest}/$testId',
    );

    if (response.isSuccess && response.data != null) {
      try {
        final testData = TestWithQuestions.fromJson(response.data!);
        return ApiResponse.success(testData, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse test response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch test'),
      );
    }
  }

  /// Submit test answers
  Future<ApiResponse<TestSubmitResponse>> submitTest(TestSubmitRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.testSubmit,
      data: request.toJson(),
    );

    if (response.isSuccess && response.data != null) {
      try {
        final submitResponse = TestSubmitResponse.fromJson(response.data!);
        return ApiResponse.success(submitResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse submit response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to submit test'),
      );
    }
  }

  /// Get test results for a user
  Future<ApiResponse<TestResultsResponse>> getTestResults(int userId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.getTestResults(userId),
    );

    if (response.isSuccess && response.data != null) {
      try {
        final resultsResponse = TestResultsResponse.fromJson(response.data!);
        return ApiResponse.success(resultsResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse results response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch test results'),
      );
    }
  }
}