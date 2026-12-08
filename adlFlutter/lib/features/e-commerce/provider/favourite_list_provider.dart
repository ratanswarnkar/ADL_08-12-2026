import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/model/favourite_list_item.dart';
import 'package:grandMastii/features/e-commerce/repository/favourite_repository.dart';

final favouriteRepositoryProvider = Provider<FavouriteRepository>((ref) {
  return FavouriteRepository();
});

final favouriteListProvider = FutureProvider.autoDispose
    .family<List<FavouriteListItem>, int>((ref, userId) async {
      if (userId <= 0) return <FavouriteListItem>[];
      final repository = ref.read(favouriteRepositoryProvider);
      return repository.fetchFavouriteList(userId);
    });
