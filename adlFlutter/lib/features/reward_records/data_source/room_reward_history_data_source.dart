import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/room_reward_history_response.dart';

class RoomRewardHistoryDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Fetch room reward history
  /// API: GET /api/room-reward-history/{roomId}
  Future<ApiResponse<RoomRewardHistoryResponse>> getRoomRewardHistory(
    int roomId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.roomRewardHistory(roomId),
      );

      if (response.isSuccess && response.data != null) {
        final roomRewardResponse =
            RoomRewardHistoryResponse.fromJson(response.data!);
        return ApiResponse.success(
          roomRewardResponse,
          response.statusCode,
        );
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to fetch room reward history'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
