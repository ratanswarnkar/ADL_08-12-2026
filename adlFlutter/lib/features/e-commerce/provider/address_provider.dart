import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/model/address.dart';
import 'package:grandMastii/features/e-commerce/repository/address_repository.dart';

final ecomAddressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository();
});

final ecomAddressListProvider =
    FutureProvider.family<List<EcomAddress>, int>((ref, userId) async {
  if (userId <= 0) return <EcomAddress>[];
  final repository = ref.read(ecomAddressRepositoryProvider);
  return repository.fetchAddresses(userId);
});
