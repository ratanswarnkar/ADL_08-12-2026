import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;

import '../controllers/seller_topup_controller.dart';
import 'seller_topup_state.dart';

final sellerTopupControllerProvider =
    StateNotifierProvider<SellerTopupController, SellerTopupState>(
  (ref) => SellerTopupController(),
);
