import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class SellerTransferDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Seller transfer - transfer gold from seller to user
  /// API: POST /api/seller-transfer
  /// Body: { seller_id, user_id, gold_amount }
  /// Response: { status, message, data: { orderNumber } }
  Future<ApiResponse<Map<String, dynamic>>> sellerTransfer({
    required int sellerId,
    required int userId,
    required int goldAmount,
  }) async {
    try {
      final data = <String, dynamic>{
        'seller_id': sellerId,
        'user_id': userId,
        'gold_amount': goldAmount,
      };

      final apiResponse = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.sellerTransfer,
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
