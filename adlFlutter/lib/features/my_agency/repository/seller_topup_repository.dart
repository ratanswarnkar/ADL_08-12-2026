import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/seller_topup_data_source.dart';

class SellerTopupRepository {
  final SellerTopupDataSource _dataSource = SellerTopupDataSource();

  /// Seller topup - add gold to seller account
  Future<ApiResponse<Map<String, dynamic>>> sellerTopup({
    required int sellerId,
    required int goldAmount,
  }) async {
    return _dataSource.sellerTopup(
      sellerId: sellerId,
      goldAmount: goldAmount,
    );
  }
}
