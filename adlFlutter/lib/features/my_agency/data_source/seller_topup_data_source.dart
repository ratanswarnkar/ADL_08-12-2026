import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class SellerTopupDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Seller topup - add gold to seller account
  /// API: POST /api/seller-topup
  /// Body: { seller_id, gold_amount }
  Future<ApiResponse<Map<String, dynamic>>> sellerTopup({
    required int sellerId,
    required int goldAmount,
  }) async {
    try {
      final data = <String, dynamic>{
        'seller_id': sellerId,
        'gold_amount': goldAmount,
      };

      final apiResponse = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.sellerTopup,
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
