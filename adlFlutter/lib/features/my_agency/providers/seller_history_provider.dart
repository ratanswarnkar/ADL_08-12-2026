import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;

import '../controllers/seller_history_controller.dart';
import 'seller_history_state.dart';

final sellerHistoryControllerProvider =
    StateNotifierProvider<SellerHistoryController, SellerHistoryState>(
  (ref) => SellerHistoryController(),
);
