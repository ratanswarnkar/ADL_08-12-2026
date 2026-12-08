import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/foundation.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/features/e-commerce/provider/cart_provider.dart';
import 'package:grandMastii/features/e-commerce/provider/add_to_cart_provider.dart';
import 'package:grandMastii/features/e-commerce/provider/address_provider.dart';
import 'package:grandMastii/features/e-commerce/model/address.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/e-commerce/cart/view/address_map_picker.dart';
import 'package:grandMastii/features/e-commerce/cart/view/address_management_page.dart';
import 'package:grandMastii/features/e-commerce/cart/view/order_summary_page.dart';

class AmazonCartPage extends ConsumerStatefulWidget {
  const AmazonCartPage({super.key});

  @override
  ConsumerState<AmazonCartPage> createState() => _AmazonCartPageState();
}

class _AmazonCartPageState extends ConsumerState<AmazonCartPage> {
  String? _tempAddress;
  int? _selectedAddressId;

  Future<void> _onRefresh() async {
    final userId = ref.read(localUserProvider).value?.id ?? 0;
    if (userId <= 0) return;
    ref.invalidate(cartProvider(userId));
    ref.invalidate(ecomAddressListProvider(userId));
    await Future.wait([
      ref.read(cartProvider(userId).future),
      ref.read(ecomAddressListProvider(userId).future),
    ]);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = ref.read(localUserProvider).value?.id ?? 0;
      if (userId > 0) {
        ref.invalidate(cartProvider(userId));
      }
    });
  }

  String _formatAddressForDisplay(String? input) {
    final value = input?.trim() ?? '';
    if (value.isEmpty) return value;

    final coordinatePattern = RegExp(
      r'^\s*-?\d+(?:\.\d+)?\s*,\s*-?\d+(?:\.\d+)?\s*$',
    );

    if (coordinatePattern.hasMatch(value)) {
      return 'Selected map location';
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final localUser = ref.watch(localUserProvider);
    final userId = localUser.value?.id ?? 0;
    final cartAsync = ref.watch(cartProvider(userId));
    final addressesAsync = ref.watch(ecomAddressListProvider(userId));

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      // Persistent bottom bar with subtotal and Place order
      bottomNavigationBar: cartAsync.when(
        data: (cart) {
          final subtotal =
              cart?.subtotal ??
              cart?.items.fold<double>(
                0,
                (p, e) => p + (e.price ?? 0) * e.quantity,
              ) ??
              0.0;
          final itemCount = cart?.items.length ?? 0;
          final addresses =
              addressesAsync.asData?.value ?? const <EcomAddress>[];
          final selectedAddress = _resolveSelectedAddress(addresses);
          final canPlaceOrder = selectedAddress != null && itemCount > 0;

          return Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${subtotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              _showPriceDetails(context, subtotal, itemCount),
                          child: const AppText(
                            'View price details',
                            color: Color(0xFF1565C0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: canPlaceOrder
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => OrderSummaryPage(
                                  userId: userId,
                                  addressId: selectedAddress.id,
                                  items: cart?.items ?? const [],
                                  deliveryAddress: selectedAddress,
                                  subtotal: subtotal,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFCC00),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                    ),
                    child: const AppText('Place order'),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      ),
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Container(
            color: Color(0x44FF1493),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey.shade500),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 10),
                              const Icon(Icons.search, color: Colors.grey),

                              const SizedBox(width: 8),

                              const Expanded(
                                child: AppText(
                                  "Search or ask a question",
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                  ],
                ),
              ),
            ),
          ),

          // Delivery address area (under header)
          Builder(
            builder: (ctx) {
              final addresses =
                  addressesAsync.asData?.value ?? const <EcomAddress>[];
              final selectedAddress = _resolveSelectedAddress(addresses);
              final addr = _tempAddress ?? selectedAddress?.fullAddress;
              final displayAddr = _formatAddressForDisplay(addr?.toString());
              final hasAddress = displayAddr.trim().isNotEmpty;

              return Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasAddress)
                            Row(
                              children: [
                                Expanded(
                                  child: AppText(
                                    'Deliver to: $displayAddr',
                                    fontSize: 14,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _openAddressSheet(ctx, userId),
                                  child: const AppText(
                                    'Change',
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            )
                          else
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Color(0xFF1565C0),
                                ),
                                SizedBox(width: 5),
                                Expanded(
                                  child: AppText(
                                    'No delivery address found',
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _openAddressSheet(ctx, userId),
                                  child: const AppText(
                                    'Add address',
                                    color: Colors.blueAccent,
                                  ),
                                ),
                              ],
                            ),
                          if (hasAddress) const SizedBox(height: 6),
                          // if (hasAddress)
                          //   AppText(
                          //     displayAddr,
                          //     fontSize: 12,
                          //     color: Colors.black54,
                          //   ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ── Scrollable body ───────────────────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: cartAsync.when(
                data: (cart) {
                  // If no items, show the existing empty/fallback UI
                  if (cart == null || cart.items.isEmpty) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildEmptyCart(),
                          const SizedBox(height: 8),
                          // _buildPrimeBanner(),
                          // const SizedBox(height: 8),
                          // _buildAmazonPayStrip(),
                          const SizedBox(height: 8),
                        ],
                      ),
                    );
                  }

                  // Build filled cart using real data
                  final subtotal =
                      cart.subtotal ??
                      cart.items.fold<double>(
                        0,
                        (p, e) => p + (e.price ?? 0) * e.quantity,
                      );
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header area showing subtotal and proceed
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const AppText(
                                    'Subtotal',
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  AppText(
                                    '₹${subtotal.toStringAsFixed(0)}',
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF7F3),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  children: [
                                    Expanded(
                                      child: AppText(
                                        'Save extra with offers',
                                        color: Color(0xFF00695C),
                                      ),
                                    ),
                                    AppText(
                                      'Apply offers >',
                                      color: Color(0xFF007185),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFCC00),
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: AppText(
                                    'Proceed to Buy (${cart.items.length} item${cart.items.length > 1 ? 's' : ''})',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // items list
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: cart.items.map((it) {
                              try {
                                debugPrint(
                                  'CartItem debug -> id:${it.id} productId:${it.productId} variantId:${it.variantId} quantity:${it.quantity}',
                                );
                              } catch (_) {}
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Checkbox
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        right: 8,
                                        top: 6,
                                      ),
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF007185),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    // image - use CachedImage with normalization and placeholder
                                    () {
                                      final raw = it.image ?? '';
                                      final url = raw.trim();
                                      String? normalized;
                                      if (url.isEmpty) {
                                        normalized = null;
                                      } else if (url.toLowerCase().startsWith(
                                        'http',
                                      )) {
                                        normalized = url;
                                      } else if (url.startsWith('//')) {
                                        normalized = 'https:$url';
                                      } else {
                                        normalized = 'https://$url';
                                      }

                                      debugPrint(
                                        'Cart item image URL -> $normalized',
                                      );

                                      if (normalized != null &&
                                          normalized.isNotEmpty) {
                                        return CachedImage(
                                          imageUrl: normalized,
                                          width: 92,
                                          height: 92,
                                          fit: BoxFit.cover,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        );
                                      }

                                      return Container(
                                        width: 92,
                                        height: 92,
                                        color: Colors.grey.shade200,
                                      );
                                    }(),
                                    const SizedBox(width: 12),
                                    // details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AppText(
                                            it.title,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          const AppText(
                                            'Limited time deal',
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                          const SizedBox(height: 6),
                                          Wrap(
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            spacing: 8,
                                            children: [
                                              AppText(
                                                it.price != null
                                                    ? '₹${it.price!.toStringAsFixed(0)}'
                                                    : '-',
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                              AppText(
                                                it.price != null ? 'MRP' : '-',
                                                fontSize: 12,
                                                color: Colors.black54,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          AppText(
                                            it.quantity > 0
                                                ? 'Qty: ${it.quantity}'
                                                : 'Qty: 1',
                                            fontSize: 12,
                                            color: Colors.black54,
                                          ),
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 12,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors.grey.shade300,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  color: Colors.white,
                                                ),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      // Decrease quantity
                                                      InkWell(
                                                        onTap: () async {
                                                          showDialog(
                                                            context: context,
                                                            barrierDismissible:
                                                                false,
                                                            builder: (_) => const Dialog(
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              elevation: 0,
                                                              child: Center(
                                                                child:
                                                                    CircularProgressIndicator(),
                                                              ),
                                                            ),
                                                          );
                                                          try {
                                                            // prevent duplicate requests at provider level
                                                            final currentState =
                                                                ref.read(
                                                                  addToCartControllerProvider,
                                                                );
                                                            if (currentState
                                                                    .status ==
                                                                AddToCartStatus
                                                                    .loading)
                                                              return;

                                                            final controller =
                                                                ref.read(
                                                                  addToCartControllerProvider
                                                                      .notifier,
                                                                );
                                                            final newQty =
                                                                (it.quantity -
                                                                        1) <=
                                                                    0
                                                                ? 0
                                                                : it.quantity -
                                                                      1;
                                                            final payload =
                                                                <
                                                                  String,
                                                                  dynamic
                                                                >{
                                                                  'userId':
                                                                      userId,
                                                                  'productId': it
                                                                      .productId,
                                                                  'quantity':
                                                                      newQty,
                                                                };
                                                            if (it.variantId !=
                                                                    null &&
                                                                it.variantId! >
                                                                    0) {
                                                              payload['variantId'] =
                                                                  it.variantId;
                                                            }

                                                            final ok =
                                                                await controller
                                                                    .addToCart(
                                                                      payload:
                                                                          payload,
                                                                    );
                                                            final stateAfter =
                                                                ref.read(
                                                                  addToCartControllerProvider,
                                                                );
                                                            if (ok) {
                                                              final msg =
                                                                  stateAfter
                                                                      .successMessage ??
                                                                  (newQty == 0
                                                                      ? 'Removed from cart'
                                                                      : 'Quantity updated');
                                                              ScaffoldMessenger.of(
                                                                context,
                                                              ).showSnackBar(
                                                                SnackBar(
                                                                  content:
                                                                      AppText(
                                                                        msg,
                                                                      ),
                                                                ),
                                                              );
                                                              final _ = ref
                                                                  .refresh(
                                                                    cartProvider(
                                                                      userId,
                                                                    ),
                                                                  );
                                                            } else {
                                                              ScaffoldMessenger.of(
                                                                context,
                                                              ).showSnackBar(
                                                                SnackBar(
                                                                  content: AppText(
                                                                    stateAfter
                                                                            .errorMessage ??
                                                                        'Failed to update cart',
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                          } finally {
                                                            Navigator.of(
                                                              context,
                                                              rootNavigator:
                                                                  true,
                                                            ).pop();
                                                          }
                                                        },
                                                        child: const Padding(
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                horizontal: 6.0,
                                                              ),
                                                          child: Icon(
                                                            Icons.remove,
                                                            size: 18,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        '${it.quantity}',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      // Increase quantity
                                                      InkWell(
                                                        onTap: () async {
                                                          showDialog(
                                                            context: context,
                                                            barrierDismissible:
                                                                false,
                                                            builder: (_) => const Dialog(
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              elevation: 0,
                                                              child: Center(
                                                                child:
                                                                    CircularProgressIndicator(),
                                                              ),
                                                            ),
                                                          );
                                                          try {
                                                            final currentState =
                                                                ref.read(
                                                                  addToCartControllerProvider,
                                                                );
                                                            if (currentState
                                                                    .status ==
                                                                AddToCartStatus
                                                                    .loading)
                                                              return;

                                                            final controller =
                                                                ref.read(
                                                                  addToCartControllerProvider
                                                                      .notifier,
                                                                );
                                                            final newQty =
                                                                it.quantity + 1;
                                                            final payload =
                                                                <
                                                                  String,
                                                                  dynamic
                                                                >{
                                                                  'userId':
                                                                      userId,
                                                                  'productId': it
                                                                      .productId,
                                                                  'quantity':
                                                                      newQty,
                                                                };
                                                            if (it.variantId !=
                                                                    null &&
                                                                it.variantId! >
                                                                    0) {
                                                              payload['variantId'] =
                                                                  it.variantId;
                                                            }

                                                            final ok =
                                                                await controller
                                                                    .addToCart(
                                                                      payload:
                                                                          payload,
                                                                    );
                                                            final stateAfter =
                                                                ref.read(
                                                                  addToCartControllerProvider,
                                                                );
                                                            if (ok) {
                                                              final msg =
                                                                  stateAfter
                                                                      .successMessage ??
                                                                  'Quantity updated';
                                                              ScaffoldMessenger.of(
                                                                context,
                                                              ).showSnackBar(
                                                                SnackBar(
                                                                  content:
                                                                      AppText(
                                                                        msg,
                                                                      ),
                                                                ),
                                                              );
                                                              final _ = ref
                                                                  .refresh(
                                                                    cartProvider(
                                                                      userId,
                                                                    ),
                                                                  );
                                                            } else {
                                                              ScaffoldMessenger.of(
                                                                context,
                                                              ).showSnackBar(
                                                                SnackBar(
                                                                  content: AppText(
                                                                    stateAfter
                                                                            .errorMessage ??
                                                                        'Failed to update cart',
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                          } finally {
                                                            Navigator.of(
                                                              context,
                                                              rootNavigator:
                                                                  true,
                                                            ).pop();
                                                          }
                                                        },
                                                        child: const Padding(
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                horizontal: 6.0,
                                                              ),
                                                          child: Icon(
                                                            Icons.add,
                                                            size: 18,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              // TextButton(
                                              //   onPressed: () {},
                                              //   child: const Text('Delete'),
                                              // ),
                                              // TextButton(
                                              //   onPressed: () {},
                                              //   child: const Text(
                                              //     'Save for later',
                                              //   ),
                                              // ),
                                              // OutlinedButton(
                                              //   onPressed: () {},
                                              //   child: const Text(
                                              //     'See more like this',
                                              //   ),
                                              // ),
                                              // OutlinedButton(
                                              //   onPressed: () {},
                                              //   child: const Text('Share'),
                                              // ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(
                  child: AppText('Failed to load cart: ${e.toString()}'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  EcomAddress? _resolveSelectedAddress(List<EcomAddress> addresses) {
    if (addresses.isEmpty) return null;

    if (_selectedAddressId != null) {
      for (final address in addresses) {
        if (address.id == _selectedAddressId) return address;
      }
    }

    for (final address in addresses) {
      if (address.isDefaultAddress) return address;
    }

    return addresses.first;
  }

  Future<void> _openAddressSheet(BuildContext context, int userId) async {
    if (userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to manage addresses')),
      );
      return;
    }

    final selected = await Navigator.of(context).push<EcomAddress>(
      MaterialPageRoute(
        builder: (_) => AddressManagementPage(
          userId: userId,
          selectedAddressId: _selectedAddressId,
          selectionMode: true,
        ),
      ),
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedAddressId = selected.id;
      _tempAddress = selected.fullAddress;
    });
  }

  Future<EcomAddress?> _openAddressFormSheet({
    required BuildContext sheetContext,
    required int userId,
    required String prefilledLocation,
    EcomAddress? editAddress,
  }) async {
    var name = editAddress?.name ?? '';
    var mobile = editAddress?.mobile ?? '';
    var line1 = editAddress?.addressLine1 ?? '';
    var locality = editAddress?.addressLine2?.trim().isNotEmpty == true
        ? editAddress!.addressLine2!
        : prefilledLocation;
    var city = editAddress?.city ?? '';
    var state = editAddress?.state ?? '';
    var pincode = editAddress?.pincode ?? '';

    final savedAddress = await showModalBottomSheet<EcomAddress>(
      context: sheetContext,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            editAddress == null
                                ? 'Add Address'
                                : 'Edit Address',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: line1,
                        onChanged: (value) => line1 = value,
                        decoration: const InputDecoration(
                          labelText: 'Flat/House/Building name *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: locality,
                        onChanged: (value) => locality = value,
                        decoration: const InputDecoration(
                          labelText: 'Area / Sector / Locality *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: name,
                        onChanged: (value) => name = value,
                        decoration: const InputDecoration(
                          labelText: 'Full name *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: mobile,
                        onChanged: (value) => mobile = value,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: '10-digit mobile number *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: city,
                        onChanged: (value) => city = value,
                        decoration: const InputDecoration(labelText: 'City *'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: state,
                        onChanged: (value) => state = value,
                        decoration: const InputDecoration(labelText: 'State *'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: pincode,
                        onChanged: (value) => pincode = value,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Pincode *',
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  name = name.trim();
                                  mobile = mobile.trim();
                                  line1 = line1.trim();
                                  locality = locality.trim();
                                  city = city.trim();
                                  state = state.trim();
                                  pincode = pincode.trim();

                                  if (name.isEmpty ||
                                      mobile.length < 10 ||
                                      line1.isEmpty ||
                                      locality.isEmpty ||
                                      city.isEmpty ||
                                      state.isEmpty ||
                                      pincode.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please fill all required fields',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  setModalState(() => isSaving = true);
                                  final req = AddEditEcomAddressRequest(
                                    userId: userId,
                                    id: editAddress?.id,
                                    name: name,
                                    mobile: mobile,
                                    addressLine1: line1,
                                    addressLine2: locality,
                                    city: city,
                                    state: state,
                                    pincode: pincode,
                                    isDefault: 1,
                                  );

                                  final repo = ref.read(
                                    ecomAddressRepositoryProvider,
                                  );
                                  final response = await repo.addOrEditAddress(
                                    req,
                                  );

                                  if (!mounted) return;

                                  if (!response.isSuccess) {
                                    setModalState(() => isSaving = false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          response.error?.message ??
                                              'Unable to save address',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  ref.invalidate(
                                    ecomAddressListProvider(userId),
                                  );
                                  final latest = await ref.read(
                                    ecomAddressListProvider(userId).future,
                                  );

                                  EcomAddress? selected;
                                  if (editAddress != null) {
                                    for (final address in latest) {
                                      if (address.id == editAddress.id) {
                                        selected = address;
                                        break;
                                      }
                                    }
                                  }
                                  selected ??= _resolveSelectedAddress(latest);
                                  selected ??= latest.isNotEmpty
                                      ? latest.first
                                      : null;

                                  if (!mounted) return;
                                  Navigator.pop(ctx, selected);
                                },
                          child: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const AppText(
                                  'Save address',
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    return savedAddress;
  }

  void _showPriceDetails(BuildContext context, double subtotal, int itemCount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText(
                    'Price details',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Price (${itemCount} items)'),
                  Text('₹${subtotal.toStringAsFixed(0)}'),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [Text('Delivery Charges'), Text('FREE')],
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '₹${subtotal.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // ─── Empty Cart ────────────────────────────────────────────────────────────
  Widget _buildEmptyCart() {
    return Container(
      width: ScreenSize.width,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: Column(
        children: const [
          Icon(
            Icons.remove_shopping_cart_outlined,
            size: 54,
            color: Colors.black38,
          ),
          SizedBox(height: 10),
          AppText(
            'No product in cart',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          SizedBox(height: 6),
          AppText(
            'Add products to your cart to place an order.',
            color: Colors.black54,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
