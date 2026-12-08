import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import '../../e-commerce/provider/add_to_cart_provider.dart';
import '../../e-commerce/provider/favourite_provider.dart';
import '../model/product_details.dart';
import '../provider/product_detail_provider.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/core/api/api_config.dart';
import '../../profile/providers/local_user_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductDetail? product;
  final int? productId;

  const ProductDetailScreen({super.key, this.product, this.productId})
    : assert(product != null || productId != null);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int currentIndex = 0;
  final PageController controller = PageController();
  List<String> displayedImages = [];
  int selectedThumbnailIndex = 0;
  int selectedVariantIndex = 0;

  int _currentUserId(WidgetRef ref) {
    return ref.read(localUserProvider).value?.id ?? 0;
  }

  Future<void> _loadProductDetails(WidgetRef ref) async {
    final productId = widget.productId;
    if (productId == null) return;

    final userId = _currentUserId(ref);
    await ref
        .read(productDetailProvider.notifier)
        .load(productId, userId: userId > 0 ? userId : null);

    final loadedProduct = ref.read(productDetailProvider);
    if (loadedProduct != null) {
      ref
          .read(favouriteControllerProvider.notifier)
          .setFavouriteState(
            productId: loadedProduct.id,
            isFavourite: loadedProduct.isFavourite,
          );
    }
  }

  Future<void> _onRefresh(WidgetRef ref) async {
    if (widget.productId != null) {
      displayedImages = [];
      selectedThumbnailIndex = 0;
      currentIndex = 0;
      await _loadProductDetails(ref);
      return;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        // If product not provided, trigger provider load once
        if (widget.product == null && widget.productId != null) {
          // only request once per build lifecycle
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final current = ref.read(productDetailProvider);
            if (current == null || current.id != widget.productId!) {
              _loadProductDetails(ref);
            }
          });
        }

        final providerDetail = ref.watch(productDetailProvider);
        final ProductDetail? product = widget.product ?? providerDetail;
        final addToCartState = ref.watch(addToCartControllerProvider);
        final favouriteState = ref.watch(favouriteControllerProvider);

        // If product not yet loaded, show loader
        if (product == null) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Color(0x44FF1493),
              title: _searchBar(),
              actions: const [
                // Icon(Icons.qr_code_scanner, color: Colors.black),
                SizedBox(width: 10),
              ],
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        // initialize displayedImages when product becomes available
        if (displayedImages.isEmpty) {
          displayedImages = List<String>.from(product.images);
          if (displayedImages.isEmpty) displayedImages.add('');
          selectedThumbnailIndex = 0;
          selectedVariantIndex = 0;
        }

        if (favouriteState.itemsByProduct[product.id] == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref
                .read(favouriteControllerProvider.notifier)
                .setFavouriteState(
                  productId: product.id,
                  isFavourite: product.isFavourite,
                );
          });
        }

        final favouriteItem = favouriteState.itemsByProduct[product.id];
        final isFavourite = favouriteItem?.isFavourite ?? product.isFavourite;
        final isFavouriteLoading = favouriteItem?.isLoading ?? false;
        final attributes = product.uniqueAttributes;
        Map<String, dynamic>? selectedVariant;

        if (product.variantsRaw.isNotEmpty &&
            selectedVariantIndex < product.variantsRaw.length) {
          selectedVariant = product.variantsRaw[selectedVariantIndex];
        }

        double? variantPrice = double.tryParse(
          selectedVariant?['price']?.toString() ?? '',
        );

        double? variantMrp = double.tryParse(
          selectedVariant?['mrp']?.toString() ??
              selectedVariant?['original_price']?.toString() ??
              '',
        );

        return Scaffold(
          backgroundColor: Colors.white,

          /// 🔥 APP BAR (Amazon style)
          appBar: AppBar(
            backgroundColor: Color(0x44FF1493),
            title: _searchBar(),
            actions: const [
              // Icon(Icons.qr_code_scanner, color: Colors.black),
              SizedBox(width: 10),
            ],
          ),

          body: RefreshIndicator(
            onRefresh: () => _onRefresh(ref),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔵 TITLE + RATING
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            product.title,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star, color: Colors.orange),
                        const Icon(Icons.star, color: Colors.orange),
                        const Icon(Icons.star, color: Colors.orange),
                        const Icon(Icons.star_border, color: Colors.orange),
                        const SizedBox(width: 6),
                        AppText(
                          product.reviews != null
                              ? product.reviews.toString()
                              : '-',
                          color: AppColor.bottomNavDarkBg,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    AppText(product.description ?? 'No description available'),

                    const SizedBox(height: 20),

                    /// 🖼 IMAGE SLIDER (NO EXPANDED ❌)
                    SizedBox(
                      height: 300,
                      child: Stack(
                        children: [
                          PageView.builder(
                            controller: controller,
                            itemCount: displayedImages.length,
                            onPageChanged: (i) {
                              setState(() {
                                currentIndex = i;
                                selectedThumbnailIndex = i;
                              });
                            },
                            itemBuilder: (_, i) {
                              final url = displayedImages[i];
                              return Container(
                                color: Colors.grey.shade200,
                                child: url.isNotEmpty
                                    ? CachedImage(
                                        imageUrl: url,
                                        fit: BoxFit.cover,
                                        width: 80,
                                        height: 80,
                                      )
                                    : const SizedBox.shrink(),
                              );
                            },
                          ),

                          /// DOTS
                          Positioned(
                            bottom: 10,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                displayedImages.length,
                                (index) => Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  width: currentIndex == index ? 8 : 6,
                                  height: currentIndex == index ? 8 : 6,
                                  decoration: BoxDecoration(
                                    color: currentIndex == index
                                        ? Colors.black
                                        : Colors.grey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          /// ❤️ SHARE
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: Row(
                              children: [
                                _icon(
                                  isFavourite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFavourite
                                      ? Colors.red
                                      : Colors.black,
                                  onTap: isFavouriteLoading
                                      ? null
                                      : () => _handleFavourite(ref, product.id),
                                ),
                                const SizedBox(width: 10),
                                _icon(Icons.share),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Variant / options selector and thumbnails
                    if (product.variantsRaw.isNotEmpty) ...[
                      AppText('Options', fontWeight: FontWeight.w700),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          itemCount: product.variantsRaw.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final v = product.variantsRaw[idx];
                            final label =
                                (v['name'] ??
                                        v['option'] ??
                                        v['value'] ??
                                        v['label'] ??
                                        'Option ${idx + 1}')
                                    .toString();
                            final selected = idx == selectedVariantIndex;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedVariantIndex = idx;
                                  String? cand;
                                  try {
                                    if (v['images'] is List &&
                                        (v['images'] as List).isNotEmpty) {
                                      cand = (v['images'] as List)
                                          .firstWhere(
                                            (e) => e != null,
                                            orElse: () => null,
                                          )
                                          ?.toString();
                                    }
                                    cand ??= (v['image'] ?? v['image_url'])
                                        ?.toString();
                                  } catch (_) {}

                                  if (cand != null && cand.isNotEmpty) {
                                    var normalized = cand.trim();
                                    if (!normalized.startsWith('http')) {
                                      var base = ApiConfig.baseUrlByEnvironment
                                          .replaceFirst('/api/', '');
                                      normalized =
                                          base +
                                          (normalized.startsWith('/')
                                              ? normalized.substring(1)
                                              : normalized);
                                    }
                                    final found = displayedImages.indexWhere(
                                      (x) => x == normalized,
                                    );
                                    if (found >= 0) {
                                      selectedThumbnailIndex = found;
                                      controller.animateToPage(
                                        found,
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        curve: Curves.easeInOut,
                                      );
                                      currentIndex = found;
                                    } else {
                                      displayedImages.insert(0, normalized);
                                      selectedThumbnailIndex = 0;
                                      controller.jumpToPage(0);
                                      currentIndex = 0;
                                    }
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.blue.shade50
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.blue
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Center(
                                  child: AppText(label, fontSize: 13),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (displayedImages.isNotEmpty) ...[
                      SizedBox(
                        height: 90,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: displayedImages.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final url = displayedImages[idx];
                            final selected = idx == selectedThumbnailIndex;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedThumbnailIndex = idx;
                                  controller.animateToPage(
                                    idx,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                  currentIndex = idx;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: selected
                                        ? Colors.blue
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CachedImage(
                                  imageUrl: url,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    const Divider(),

                    /// 🔥 DEAL
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const AppText(
                        "Limited time deal",
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// 💰 PRICE
                    Row(
                      children: [
                        if (variantMrp != null && variantPrice != null)
                          AppText(
                            _calcDiscount(variantMrp, variantPrice),
                            color: Colors.red,
                          ),
                        const SizedBox(width: 10),

                        AppText(
                          variantPrice != null
                              ? '₹ ${variantPrice.toStringAsFixed(0)}.00'
                              : '',
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ],
                    ),

                    if (variantMrp != null && variantPrice != null)
                      Row(
                        children: [
                          AppText('M.R.P.:', color: Colors.grey),
                          AppText(
                            ' ₹${variantMrp.toStringAsFixed(0)}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),

                    if (product.originalPrice != null)
                      Row(
                        children: [
                          AppText('M.R.P.:', color: Colors.grey),
                          AppText(
                            ' ₹${product.originalPrice!.toStringAsFixed(0)}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap:
                                addToCartState.status ==
                                        AddToCartStatus.loading ||
                                    addToCartState.status ==
                                        AddToCartStatus.success
                                ? null
                                : () async {
                                    final controller = ref.read(
                                      addToCartControllerProvider.notifier,
                                    );
                                    final payload = <String, dynamic>{
                                      'productId': product.id,
                                      'quantity': 1,
                                    };

                                    // attach current user id if available (some backends expect user_id in body)
                                    try {
                                      final uid =
                                          ref
                                              .read(localUserProvider)
                                              .value
                                              ?.id ??
                                          0;
                                      if (uid > 0) {
                                        payload['userId'] = uid;
                                      }
                                    } catch (_) {}

                                    // include selected variant if available — prefer sending variant id
                                    if (product.variantsRaw.isNotEmpty &&
                                        selectedVariantIndex <
                                            product.variantsRaw.length) {
                                      final varData = product
                                          .variantsRaw[selectedVariantIndex];
                                      final variantId =
                                          varData['id'] ??
                                          varData['variant_id'] ??
                                          varData['product_variant_id'] ??
                                          varData['variantId'];
                                      if (variantId != null) {
                                        payload['variantId'] = variantId;
                                      }
                                    }

                                    final ok = await controller.addToCart(
                                      payload: payload,
                                    );
                                    final state = ref.read(
                                      addToCartControllerProvider,
                                    );
                                    if (!mounted) return;
                                    if (ok) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: AppText(
                                            state.successMessage ??
                                                'Added to cart',
                                          ),
                                        ),
                                      );
                                      Future.delayed(
                                        const Duration(seconds: 2),
                                        () {
                                          if (!mounted) return;
                                          ref
                                              .read(
                                                addToCartControllerProvider
                                                    .notifier,
                                              )
                                              .reset();
                                        },
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: AppText(
                                            state.errorMessage ??
                                                'Failed to add to cart',
                                          ),
                                        ),
                                      );
                                      Future.delayed(
                                        const Duration(seconds: 2),
                                        () {
                                          if (!mounted) return;
                                          ref
                                              .read(
                                                addToCartControllerProvider
                                                    .notifier,
                                              )
                                              .reset();
                                        },
                                      );
                                    }
                                  },
                            child: Container(
                              height: ScreenSize.height * 0.06,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: const Color(0x66FF1493),
                              ),
                              child: Center(
                                child:
                                    addToCartState.status ==
                                        AddToCartStatus.loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : addToCartState.status ==
                                          AddToCartStatus.success
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AppText(
                                            'Added to cart',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 18,
                                          ),
                                        ],
                                      )
                                    : AppText(
                                        'Add to cart',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    const SizedBox(height: 24),
                    AppText(
                      "Product highlights",
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),

                    const SizedBox(height: 10),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: attributes.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                      itemBuilder: (context, index) {
                        final item = attributes[index];

                        return Container(
                          padding: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey.shade300),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                item['title'] ?? '',
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                              const SizedBox(height: 4),
                              AppText(
                                item['value'] ?? '',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    AppText(
                      "Ratings & Reviews",
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        AppText(
                          product.rating?.toStringAsFixed(1) ?? '0.0',
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.star, color: Colors.orange, size: 26),
                        const SizedBox(width: 8),
                        AppText(
                          "(${product.reviews ?? 0} reviews)",
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: product.reviewList.length,
                      itemBuilder: (context, index) {
                        final r = product.reviewList[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// ⭐ Rating Badge
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      children: [
                                        AppText(
                                          r.rating.toString(),
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                        const Icon(
                                          Icons.star,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  /// Review Text
                                  Expanded(
                                    child: AppText(
                                      r.review,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              /// User + Date
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  AppText(
                                    r.userName ?? 'User',
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  if (r.createdAt != null)
                                    AppText(
                                      "${r.createdAt!.day}/${r.createdAt!.month}/${r.createdAt!.year}",
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _searchBar() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: const Row(
        children: [
          SizedBox(width: 10),
          Icon(Icons.search, color: Colors.black),
          SizedBox(width: 8),
          Expanded(child: AppText("Search or ask a question")),

          SizedBox(width: 10),
        ],
      ),
    );
  }

  String _calcDiscount(double original, double current) {
    if (original <= 0 || current <= 0) return '';
    final diff = original - current;
    final pct = (diff / original * 100).round();
    return pct > 0 ? '-${pct.toString()}%' : '';
  }

  Future<void> _handleFavourite(WidgetRef ref, int productId) async {
    final userId = ref.read(localUserProvider).value?.id ?? 0;
    if (userId <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Please login first', fontSize: 12)),
      );
      return;
    }

    await ref
        .read(favouriteControllerProvider.notifier)
        .addFavourite(userId: userId, productId: productId);

    final updated = ref
        .read(favouriteControllerProvider)
        .itemsByProduct[productId];
    if (!mounted || updated == null) return;

    if (updated.error != null && updated.error!.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(updated.error!, fontSize: 12)));
      return;
    }

    final msg = (updated.message ?? '').trim();
    if (msg.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(msg, fontSize: 12)));
      ref.read(favouriteControllerProvider.notifier).clearMessage(productId);
    }
  }

  Widget _icon(IconData icon, {Color? color, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}
