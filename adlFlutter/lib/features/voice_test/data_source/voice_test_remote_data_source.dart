import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/voice_match_models.dart';

class VoiceTestRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Submit a voice test response
  Future<ApiResponse<Map<String, dynamic>>> submitVoiceTestResponse({
    required int userId,
    required int questionId,
    required int answerId,
    required String voiceUrl,
  }) async {
    final data = {
      'userId': userId,
      'questionId': questionId,
      'preferredAnswer': answerId,
      'voiceUrl': voiceUrl,
    };

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.voiceQuestionCreate,
      data: data,
    );

    return response;
  }

  /// Get user questions for voice matching
  Future<ApiResponse<VoiceMatchResponse>> getUserQuestions(int userId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.getUserQuestion(userId),
    );

    if (response.isSuccess && response.data != null) {
      try {
        final voiceMatchResponse = VoiceMatchResponse.fromJson(response.data!);
        return ApiResponse.success(voiceMatchResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch user questions'),
      );
    }
  }

  /// Acknowledge match found between two users
  Future<ApiResponse<Map<String, dynamic>>> acknowledgeMatch(int userId1, int userId2) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.getMatchProfile(userId1, userId2),
    );

    return response;
  }
}
