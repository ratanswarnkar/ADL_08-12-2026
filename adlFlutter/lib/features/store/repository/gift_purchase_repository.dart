import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/gift_purchase_remote_data_source.dart';

class GiftPurchaseRepository {
  final GiftPurchaseRemoteDataSource _remoteDataSource =
      GiftPurchaseRemoteDataSource();

  /// Purchase gift
  Future<ApiResponse<Map<String, dynamic>>> purchaseGift({
    required int userId,
    required int giftId,
  }) async {
    return await _remoteDataSource.purchaseGift(
      userId: userId,
      giftId: giftId,
    );
  }
}
