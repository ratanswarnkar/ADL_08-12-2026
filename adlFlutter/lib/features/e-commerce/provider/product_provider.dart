import 'package:flutter_riverpod/legacy.dart';
import '../model/product_model.dart';
import '../repository/product_repository.dart';

// Provider that loads products from API and maps them to the UI model
final productProvider = StateNotifierProvider<ProductNotifier, List<Product>>((ref) {
  return ProductNotifier();
});

class ProductNotifier extends StateNotifier<List<Product>> {
  ProductNotifier() : super([]) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      final repo = ProductRepository();
      final apiProducts = await repo.getProducts(limit: 50);
      // Map API `models.Product` to UI `Product` expected by the screen
      state = apiProducts.map((p) {
        return Product(
          id: p.id,
          title: p.title,
          image: p.imageUrl ?? '',
          price: p.price ?? 0,
          rating: 0.0,
          reviews: 0,
        );
      }).toList();
    } catch (_) {
      state = [];
    }
  }
}
