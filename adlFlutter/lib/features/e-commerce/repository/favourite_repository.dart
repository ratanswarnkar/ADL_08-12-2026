import 'package:grandMastii/features/e-commerce/data_source/favourite_remote_data_source.dart';
import 'package:grandMastii/features/e-commerce/model/favourite_list_item.dart';

class FavouriteResult {
  final bool isFavourite;
  final String message;

  const FavouriteResult({required this.isFavourite, required this.message});
}

class FavouriteRepository {
  final FavouriteRemoteDataSource _remote;

  FavouriteRepository({FavouriteRemoteDataSource? remote})
    : _remote = remote ?? FavouriteRemoteDataSource();

  Future<FavouriteResult> addFavourite({
    required int userId,
    required int productId,
  }) async {
    final response = await _remote.addFavourite(
      userId: userId,
      productId: productId,
    );

    if (!response.isSuccess) {
      throw Exception(response.error?.message ?? 'Failed to add favourite');
    }

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid add-favourite response format');
    }

    final success = data['success'] == true;
    if (!success) {
      throw Exception(data['message']?.toString() ?? 'Failed to add favourite');
    }

    return FavouriteResult(
      isFavourite: data['isFavourite'] == true,
      message: data['message']?.toString() ?? 'Updated favourite',
    );
  }

  Future<List<FavouriteListItem>> fetchFavouriteList(int userId) async {
    final response = await _remote.getFavouriteList(userId);

    if (!response.isSuccess) {
      throw Exception(response.error?.message ?? 'Failed to load wishlist');
    }

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid get-favourite response format');
    }

    if (data['success'] != true) {
      throw Exception(data['message']?.toString() ?? 'Failed to load wishlist');
    }

    final root = data['data'];
    if (root is! Map<String, dynamic>) {
      return <FavouriteListItem>[];
    }

    final favourites = root['favourites'];
    if (favourites is! List) {
      return <FavouriteListItem>[];
    }

    return favourites
        .whereType<Map<String, dynamic>>()
        .map(FavouriteListItem.fromJson)
        .toList();
  }
}
