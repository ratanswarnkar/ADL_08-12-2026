import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/voice_party/models/super_beans_history_item.dart';
import 'package:grandMastii/features/voice_party/models/super_beans_response.dart';
import 'package:grandMastii/features/voice_party/models/super_beans_withdrawal_request.dart';
import 'package:grandMastii/features/voice_party/models/withdrawal_history_item.dart';

class SuperBeansRepository {
  final ApiClient _apiClient;

  SuperBeansRepository([ApiClient? apiClient])
      : _apiClient = apiClient ?? ApiClient.instance;

  /// GET /api/get-user-superbeans/{userId}
  Future<ApiResponse<SuperBeansResponse>> fetchSuperBeans(int userId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.getUserSuperBeans(userId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        final ok = data['status'] == true || data['success'] == true;
        if (!ok) {
          return ApiResponse.error(
            ApiError.clientError(
              data['message'] as String? ?? 'Failed to fetch super beans',
            ),
          );
        }
        final payload = data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data;
        return ApiResponse.success(
          SuperBeansResponse.fromJson(payload),
          response.statusCode,
        );
      }

      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch super beans'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// GET /api/superbeans-history/{userId}
  Future<ApiResponse<List<SuperBeansHistoryItem>>> fetchSuperBeansHistory(
    int userId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.superbeansHistory(userId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        final ok = data['success'] == true || data['status'] == true;
        if (!ok) {
          return ApiResponse.error(
            ApiError.clientError(
              data['message'] as String? ??
                  'Failed to fetch SuperBeans history',
            ),
          );
        }
        final raw = data['data'];
        final items = raw is List
            ? raw
                .whereType<Map>()
                .map(
                  (e) => SuperBeansHistoryItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
            : <SuperBeansHistoryItem>[];
        return ApiResponse.success(items, response.statusCode);
      }

      return ApiResponse.error(
        response.error ??
            ApiError.networkError('Failed to fetch SuperBeans history'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// POST /api/withdrawal/request
  Future<ApiResponse<Map<String, dynamic>>> submitWithdrawalRequest(
    WithdrawalRequest request,
  ) async {
    try {
      return await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.withdrawalRequest,
        data: request.toJson(),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// GET /api/withdrawal/history/{userId}
  Future<ApiResponse<List<WithdrawalHistoryItem>>> fetchWithdrawalHistory(
    int userId,
  ) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.withdrawalHistory(userId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        if (data['status'] != true) {
          return ApiResponse.error(
            ApiError.clientError(
              data['message'] as String? ??
                  'Failed to fetch withdrawal history',
            ),
          );
        }
        final raw = data['data'];
        final items = raw is List
            ? raw
                .whereType<Map>()
                .map(
                  (e) => WithdrawalHistoryItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
            : <WithdrawalHistoryItem>[];
        return ApiResponse.success(items, response.statusCode);
      }

      return ApiResponse.error(
        response.error ??
            ApiError.networkError('Failed to fetch withdrawal history'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
