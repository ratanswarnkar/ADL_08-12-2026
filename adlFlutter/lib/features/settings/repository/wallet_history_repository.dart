import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/wallet_history_data_source.dart';
import '../models/wallet_history_response.dart';

class WalletHistoryRepository {
  final WalletHistoryDataSource _dataSource = WalletHistoryDataSource();

  /// Fetch wallet history for user
  Future<ApiResponse<WalletHistoryResponse>> getWalletHistory(int userId) async {
    return _dataSource.getWalletHistory(userId);
  }
}
