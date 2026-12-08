import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/seller_list_response.dart';

class SellerRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// Get seller list from API
  Future<ApiResponse<SellerListResponse>> getSellerList() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.sellerList,
      );

      if (response.isSuccess && response.data != null) {
        try {
          final sellerListResponse =
              SellerListResponse.fromJson(response.data!);
          return ApiResponse.success(
            sellerListResponse,
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse seller list: $e'),
          );
        }
      } else {
        return ApiResponse.error(
          response.error ??
              ApiError.networkError('Failed to fetch seller list'),
        );
      }
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
