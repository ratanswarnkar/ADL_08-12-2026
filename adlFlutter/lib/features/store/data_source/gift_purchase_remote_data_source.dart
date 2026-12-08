import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class GiftPurchaseRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Purchase gift
  Future<ApiResponse<Map<String, dynamic>>> purchaseGift({
    required int userId,
    required int giftId,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'gift_id': giftId,
      };

      final apiResponse = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.purchaseGift,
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
