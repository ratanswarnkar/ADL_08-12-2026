import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/seller_transfer_data_source.dart';

class SellerTransferRepository {
  final SellerTransferDataSource _dataSource = SellerTransferDataSource();

  /// Seller transfer - transfer gold from seller to user
  Future<ApiResponse<Map<String, dynamic>>> sellerTransfer({
    required int sellerId,
    required int userId,
    required int goldAmount,
  }) async {
    return _dataSource.sellerTransfer(
      sellerId: sellerId,
      userId: userId,
      goldAmount: goldAmount,
    );
  }
}
