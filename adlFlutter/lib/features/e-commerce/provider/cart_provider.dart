import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/cart_repository.dart';
import '../model/cart.dart';
// ApiResponse types are returned by the repository; no direct import needed here

final cartProvider = FutureProvider.autoDispose.family<CartResponse?, int>((
  ref,
  userId,
) async {
  if (userId <= 0) return null;
  final repo = CartRepository();
  final resp = await repo.fetchCart(userId);

  CartResponse? tryParse(dynamic raw) {
    try {
      if (raw is CartResponse) return raw;
      if (raw is Map<String, dynamic>) {
        // common shapes: { data: {...} } or { cart: {...} } or direct cart map
        if (raw.containsKey('data')) {
          final fromData = tryParse(raw['data']);
          if (fromData != null) return fromData;
        }
        if (raw.containsKey('cart')) {
          final fromCart = tryParse(raw['cart']);
          if (fromCart != null) return fromCart;
        }
        if (raw.containsKey('result')) {
          final fromResult = tryParse(raw['result']);
          if (fromResult != null) return fromResult;
        }
        // direct shape
        return CartResponse.fromJson(raw);
      }

      if (raw is List) {
        // backend returned list of items; wrap into CartResponse
        final items = raw
            .map((e) {
              if (e is Map<String, dynamic>) return CartItem.fromJson(e);
              return null;
            })
            .whereType<CartItem>()
            .toList();
        return CartResponse(items: items, totalCount: items.length);
      }
    } catch (_) {}
    return null;
  }

  // resp might be ApiResponse, raw Map, or other
  try {
    final apiResp = resp;
    if (!apiResp.isSuccess) return null;
    final parsed = tryParse(apiResp.data);
    if (parsed != null) return parsed;

    // sometimes ApiResponse.data is a stringified JSON
    if (apiResp.data is String) {
      try {
        final decoded = jsonDecode(apiResp.data as String);
        final fromDecoded = tryParse(decoded);
        if (fromDecoded != null) return fromDecoded;
      } catch (_) {}
    }

    final direct = tryParse(resp);
    if (direct != null) return direct;
  } catch (_) {}

  return null;
});
