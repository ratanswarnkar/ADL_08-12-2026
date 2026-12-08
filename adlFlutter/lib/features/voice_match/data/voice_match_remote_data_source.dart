import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

import '../models/voice_match_user.dart';

class VoiceMatchRemoteDataSource {
  final ApiClient _apiClient = ApiClient();

  Future<ApiResponse<List<VoiceMatchUser>>> getMatchList(int userId) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.getMatchList(userId),
    );

    if (response.isSuccess && response.data != null) {
      try {
        final userList = response.data!['userlist'] as List<dynamic>;
        print("dddd: $userList");
        final users = userList
            .map(
              (userJson) =>
                  VoiceMatchUser.fromJson(userJson as Map<String, dynamic>),
            )
            .toList();
        return ApiResponse.success(users);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse match list: ${e.toString()}'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Unknown error occurred'),
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> storeVoiceMatch({
    required int userId,
    required int matchUserId,
    required int status,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final requestData = {
      'user_id': userId,
      'match_user_id': matchUserId,
      'status': status,
    };

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.voiceMatchStore,
      data: requestData,
    );
  }
}
