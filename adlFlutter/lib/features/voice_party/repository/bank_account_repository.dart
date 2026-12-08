import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/voice_party/models/bank_account.dart';

class BankAccountRepository {
  final ApiClient _apiClient;

  BankAccountRepository([ApiClient? apiClient])
      : _apiClient = apiClient ?? ApiClient.instance;

  /// GET /api/bank-accounts/{userId}
  Future<ApiResponse<List<BankAccount>>> fetchBankAccounts(int userId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.bankAccounts(userId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        if (data['status'] != true) {
          return ApiResponse.error(
            ApiError.clientError(
              data['message'] as String? ?? 'Failed to fetch accounts',
            ),
          );
        }
        final raw = data['data'];
        final accounts = raw is List
            ? raw
                .whereType<Map>()
                .map((e) => BankAccount.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : <BankAccount>[];
        return ApiResponse.success(accounts, response.statusCode);
      }

      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch accounts'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// POST /api/add-bank-account
  Future<ApiResponse<Map<String, dynamic>>> addBankAccount(
    AddBankAccountRequest request,
  ) async {
    try {
      return await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.addBankAccount,
        data: request.toJson(),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// POST /api/delete-bank-account
  Future<ApiResponse<Map<String, dynamic>>> deleteBankAccount({
    required int userId,
    required int accountId,
  }) async {
    try {
      return await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.deleteBankAccount,
        data: {
          'user_id': userId,
          'account_id': accountId,
        },
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
