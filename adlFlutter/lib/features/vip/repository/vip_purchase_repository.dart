import '../../../core/api/models/api_response.dart';
import '../data_source/vip_purchase_remote_data_source.dart';

class VipPurchaseRepository {
  final VipPurchaseRemoteDataSource _remoteDataSource =
      VipPurchaseRemoteDataSource();

  /// Purchase VIP level
  Future<ApiResponse<Map<String, dynamic>>> purchaseVipLevel({
    required int userId,
    required int vipLevelId,
    required int amount,
  }) async {
    return await _remoteDataSource.purchaseVipLevel(
      userId: userId,
      vipLevelId: vipLevelId,
      amount: amount,
    );
  }
}
