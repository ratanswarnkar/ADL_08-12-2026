import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;

import '../controllers/seller_transfer_controller.dart';
import 'seller_transfer_state.dart';

final sellerTransferControllerProvider =
    StateNotifierProvider<SellerTransferController, SellerTransferState>(
  (ref) => SellerTransferController(),
);
