import 'package:flutter_riverpod/legacy.dart';
import '../model/product_details.dart' show ProductDetail;

final productDetailProvider =
    StateNotifierProvider<ProductDetailController, ProductDetail?>((ref) {
      return ProductDetailController();
    });

class ProductDetailController extends StateNotifier<ProductDetail?> {
  ProductDetailController() : super(null);

  void setProduct(ProductDetail product) {
    state = product;
  }

  void clear() {
    state = null;
  }
}
