import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/seller.dart';
import '../repository/seller_repository.dart';

/// Provider for SellerRepository
final sellerRepositoryProvider = Provider<SellerRepository>((ref) {
  return SellerRepository();
});

/// Async provider for seller list - fetches real-time data when invoked
final sellerListProvider =
    FutureProvider.autoDispose<List<Seller>>((ref) async {
  final repository = ref.watch(sellerRepositoryProvider);
  final response = await repository.fetchSellerList();

  if (response.isSuccess && response.data != null) {
    return response.data!.sellerList;
  } else {
    throw Exception(response.error?.message ?? 'Failed to load seller list');
  }
});

/// Provider to force refresh seller list (call ref.invalidate to refresh)
final sellerListRefreshProvider =
    StateProvider.autoDispose<int>((ref) => 0);

/// Combined provider that refetches when refresh is triggered
final sellerListWithRefreshProvider =
    FutureProvider.autoDispose<List<Seller>>((ref) async {
  ref.watch(sellerListRefreshProvider);
  final repository = ref.watch(sellerRepositoryProvider);
  final response = await repository.fetchSellerList();

  if (response.isSuccess && response.data != null) {
    return response.data!.sellerList;
  } else {
    throw Exception(response.error?.message ?? 'Failed to load seller list');
  }
});
