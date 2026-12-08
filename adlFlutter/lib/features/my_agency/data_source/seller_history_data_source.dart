import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/seller_history_item.dart';

class SellerHistoryDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Fetch seller history
  /// API: GET /api/seller-history/{sellerId}
  Future<ApiResponse<List<SellerHistoryItem>>> getSellerHistory(
    int sellerId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.sellerHistory(sellerId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        final status = data['status'] as bool? ?? false;
        if (!status) {
          return ApiResponse.error(
            ApiError.clientError(
              data['message'] as String? ?? 'Failed to fetch seller history',
            ),
          );
        }

        final list = data['data'] as List<dynamic>? ?? [];
        final items = list
            .map((e) => SellerHistoryItem.fromJson(e as Map<String, dynamic>))
            .toList();

        return ApiResponse.success(items, response.statusCode);
      } else {
        return ApiResponse.error(
          response.error ?? ApiError.networkError('Failed to fetch seller history'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
