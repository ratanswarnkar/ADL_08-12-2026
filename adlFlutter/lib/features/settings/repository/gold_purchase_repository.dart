import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/gold_purchase_remote_data_source.dart';

class GoldPurchaseRepository {
  final GoldPurchaseRemoteDataSource _remoteDataSource =
      GoldPurchaseRemoteDataSource();

  /// Purchase gold package
  Future<ApiResponse<Map<String, dynamic>>> purchaseGoldPackage({
    required int userId,
    required int packageId,
    required String paymentMethod,
    String? transactionId,
    String? response,
  }) async {
    return await _remoteDataSource.purchaseGoldPackage(
      userId: userId,
      packageId: packageId,
      paymentMethod: paymentMethod,
      transactionId: transactionId,
      response: response,
    );
  }

  /// Exchange diamonds to gold
  Future<ApiResponse<Map<String, dynamic>>> exchangeDiamondToGold({
    required int userId,
    required int diamonds,
  }) async {
    return await _remoteDataSource.exchangeDiamondToGold(
      userId: userId,
      diamonds: diamonds,
    );
  }
}
