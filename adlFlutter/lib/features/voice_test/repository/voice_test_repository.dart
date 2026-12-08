import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/voice_test_remote_data_source.dart';
import '../models/voice_match_models.dart';

class VoiceTestRepository {
  final VoiceTestRemoteDataSource _remoteDataSource = VoiceTestRemoteDataSource();

  /// Submit a voice test response
  Future<ApiResponse<Map<String, dynamic>>> submitVoiceTestResponse({
    required int userId,
    required int questionId,
    required int answerId,
    required String voiceUrl,
  }) async {
    return await _remoteDataSource.submitVoiceTestResponse(
      userId: userId,
      questionId: questionId,
      answerId: answerId,
      voiceUrl: voiceUrl,
    );
  }

  /// Get user questions for voice matching
  Future<ApiResponse<VoiceMatchResponse>> getUserQuestions(int userId) async {
    return await _remoteDataSource.getUserQuestions(userId);
  }

  /// Acknowledge match found between two users
  Future<ApiResponse<Map<String, dynamic>>> acknowledgeMatch(int currentUserId, int matchedUserId) async {
    return await _remoteDataSource.acknowledgeMatch(currentUserId, matchedUserId);
  }
}
