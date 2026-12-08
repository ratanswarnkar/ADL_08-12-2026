import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/voice_party/models/user_gift_history_response.dart';

class UserGiftHistoryRepository {
  final ApiClient _apiClient;

  UserGiftHistoryRepository([ApiClient? apiClient])
      : _apiClient = apiClient ?? ApiClient.instance;

  /// POST /api/gift-history
  Future<ApiResponse<UserGiftHistoryResponse>> fetchGiftHistory({
    required int userId,
    required int type,
    required String filter,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.giftHistory,
        data: {
          'userId': userId,
          'type': type,
          'filter': filter,
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        if (data['status'] != true) {
          return ApiResponse.error(
            ApiError.clientError(
              data['message'] as String? ?? 'Failed to fetch gift history',
            ),
          );
        }
        return ApiResponse.success(
          UserGiftHistoryResponse.fromJson(data),
          response.statusCode,
        );
      }

      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch gift history'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
