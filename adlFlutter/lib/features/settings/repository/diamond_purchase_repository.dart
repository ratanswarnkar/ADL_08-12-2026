import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/diamond_purchase_remote_data_source.dart';

class DiamondPurchaseRepository {
  final DiamondPurchaseRemoteDataSource _remoteDataSource = DiamondPurchaseRemoteDataSource();

  /// Purchase diamond package
  Future<ApiResponse<Map<String, dynamic>>> purchaseDiamondPackage({
    required int userId,
    required int packageId,
    required String paymentMethod,
    String? transactionId,
    String? response,
  }) async {
    return await _remoteDataSource.purchaseDiamondPackage(
      userId: userId,
      packageId: packageId,
      paymentMethod: paymentMethod,
      transactionId: transactionId,
      response: response,
    );
  }
}
