import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/models/api_response.dart';

class VipPurchaseRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Purchase VIP level
  Future<ApiResponse<Map<String, dynamic>>> purchaseVipLevel({
    required int userId,
    required int vipLevelId,
    required int amount,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'vip_level_id': vipLevelId,
        'amount': amount,
      };

      final apiResponse = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.vipLevelPurchase,
        data: data,
      );

      return apiResponse;
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
