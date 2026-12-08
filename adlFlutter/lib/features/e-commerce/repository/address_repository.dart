import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/e-commerce/data_source/address_remote_data_source.dart';
import 'package:grandMastii/features/e-commerce/model/address.dart';

class AddressRepository {
  final AddressRemoteDataSource _remote;

  AddressRepository({AddressRemoteDataSource? remote})
      : _remote = remote ?? AddressRemoteDataSource();

  Future<List<EcomAddress>> fetchAddresses(int userId) async {
    final resp = await _remote.getAllAddresses(userId);
    if (!resp.isSuccess) {
      throw Exception(resp.error?.message ?? 'Unable to fetch saved addresses');
    }

    final raw = resp.data;
    List<dynamic> list = const [];

    if (raw is Map<String, dynamic>) {
      final dynamic data = raw['data'];
      if (data is List) {
        list = data;
      }
    } else if (raw is List) {
      list = raw;
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map(EcomAddress.fromJson)
        .toList();
  }

  Future<ApiResponse<dynamic>> addOrEditAddress(
    AddEditEcomAddressRequest request,
  ) {
    return _remote.addEditAddress(request.toJson());
  }

  Future<ApiResponse<dynamic>> deleteAddress({
    required int userId,
    required int addressId,
  }) {
    return _remote.deleteAddress(userId: userId, addressId: addressId);
  }
}
