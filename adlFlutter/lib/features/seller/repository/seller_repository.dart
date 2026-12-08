import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/seller_remote_data_source.dart';
import '../models/seller_list_response.dart';

class SellerRepository {
  final SellerRemoteDataSource _remoteDataSource = SellerRemoteDataSource();

  /// Fetch seller list from API (always fresh, no cache for real-time data)
  Future<ApiResponse<SellerListResponse>> fetchSellerList() async {
    return _remoteDataSource.getSellerList();
  }
}
