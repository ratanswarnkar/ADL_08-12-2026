import '../data_source/cart_remote_data_source.dart';
import 'package:grandMastii/core/api/models/api_response.dart';

class CartRepository {
  final CartRemoteDataSource _remote = CartRemoteDataSource();

  /// Calls remote add-to-cart endpoint. Returns ApiResponse from remote.
  Future<ApiResponse<dynamic>> addToCart(Map<String, dynamic> payload) async {
    final resp = await _remote.addToCart(payload);
    return resp;
  }

  /// Fetch cart data for the given user id
  Future<ApiResponse<dynamic>> fetchCart(int userId) async {
    final resp = await _remote.viewCart(userId);
    return resp;
  }
}
