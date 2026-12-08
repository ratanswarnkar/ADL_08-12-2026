import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/seller_history_data_source.dart';
import '../models/seller_history_item.dart';

class SellerHistoryRepository {
  final SellerHistoryDataSource _dataSource = SellerHistoryDataSource();

  /// Fetch seller history
  Future<ApiResponse<List<SellerHistoryItem>>> getSellerHistory(
    int sellerId,
  ) async {
    return _dataSource.getSellerHistory(sellerId);
  }
}
