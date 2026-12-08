import 'package:flutter_riverpod/legacy.dart';
import '../model/product_details.dart';
import '../repository/product_repository.dart';

// Provider to load a product detail by id
final productDetailProvider =
    StateNotifierProvider<ProductDetailNotifier, ProductDetail?>((ref) {
      return ProductDetailNotifier();
    });

class ProductDetailNotifier extends StateNotifier<ProductDetail?> {
  ProductDetailNotifier() : super(null);

  Future<void> load(int id, {int? userId}) async {
    state = null;
    try {
      final repo = ProductRepository();
      final det = await repo.getProductDetail(id, userId: userId);
      state = det;
    } catch (_) {
      state = null;
    }
  }

  void clear() {
    state = null;
  }
}
