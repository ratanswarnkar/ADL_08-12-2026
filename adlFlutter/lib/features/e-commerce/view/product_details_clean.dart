import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/core/api/api_config.dart';
import '../model/product_details.dart';
import '../provider/product_detail_provider.dart';
import '../provider/add_to_cart_provider.dart';
import '../../profile/providers/local_user_provider.dart';

class ProductDetailScreenClean extends ConsumerStatefulWidget {
  final ProductDetail? product;
  final int? productId;

  const ProductDetailScreenClean({super.key, this.product, this.productId})
    : assert(product != null || productId != null);

  @override
  ConsumerState<ProductDetailScreenClean> createState() =>
      _ProductDetailScreenCleanState();
}

class _ProductDetailScreenCleanState
    extends ConsumerState<ProductDetailScreenClean> {
  static const Duration _minNotFoundDelay = Duration(seconds: 2);

  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int? _selectedVariantIndex;
  int? _selectedSizeIndex;
  int selectedVariantIndex = 0;
  List<String> _displayedImages = [];
  DateTime? _loadingStartedAt;

  int _currentUserId() {
    return ref.read(localUserProvider).value?.id ?? 0;
  }

  Future<void> _loadProductDetails() async {
    final productId = widget.productId;
    if (productId == null) return;

    final userId = _currentUserId();
    await ref
        .read(productDetailProvider.notifier)
        .load(productId, userId: userId > 0 ? userId : null);
  }

  @override
  void initState() {
    super.initState();
    if (widget.product == null && widget.productId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final current = ref.read(productDetailProvider);
        if (current == null || current.id != widget.productId!) {
          _loadingStartedAt = DateTime.now();
          Future.delayed(_minNotFoundDelay, () {
            if (mounted) setState(() {});
          });
          _loadProductDetails().then((_) {
            if (mounted) setState(() {});
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    if (widget.productId != null) {
      _displayedImages = [];
      _currentIndex = 0;
      _loadingStartedAt = DateTime.now();
      Future.delayed(_minNotFoundDelay, () {
        if (mounted) setState(() {});
      });
      await _loadProductDetails();
      if (mounted) setState(() {});
      return;
    }
    if (mounted) setState(() {});
  }

  void _selectVariant(
    int index,
    Map<String, dynamic> variant,
    List<String> availableImages,
  ) {
    setState(() {
      _selectedVariantIndex = index;
      selectedVariantIndex = index;
    });
    if (availableImages.isEmpty) return;
    // normalize available images
    final normAvail = availableImages.map((s) => _normalizeUrl(s)).toList();

    // ensure local displayed images initialized
    if (_displayedImages.isEmpty) {
      final p = ref.read(productDetailProvider);
      _displayedImages = (p?.images ?? [])
          .map((s) => _normalizeUrl(s))
          .toList();
    }

    // try to find any available image in displayed images
    int foundIndex = -1;
    for (final a in normAvail) {
      final idx = _displayedImages.indexWhere(
        (d) => d == a || d.endsWith(a) || a.endsWith(d),
      );
      if (idx >= 0) {
        foundIndex = idx;
        break;
      }
    }

    if (foundIndex >= 0) {
      _pageController.animateToPage(
        foundIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentIndex = foundIndex);
      return;
    }

    // insert first available variant image at front and show it
    final toInsert = normAvail.first;
    if (!_displayedImages.contains(toInsert)) {
      setState(() {
        _displayedImages.insert(0, toInsert);
        _currentIndex = 0;
      });
      _pageController.jumpToPage(0);
    } else {
      final idx = _displayedImages.indexOf(toInsert);
      _pageController.animateToPage(
        idx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product ?? ref.watch(productDetailProvider);

    final loadingStartedAt = _loadingStartedAt;
    final waitingForNotFound =
        widget.product == null &&
        widget.productId != null &&
        product == null &&
        loadingStartedAt != null &&
        DateTime.now().difference(loadingStartedAt) < _minNotFoundDelay;

    // initialize displayed images from product when first shown
    if (product != null &&
        _displayedImages.isEmpty &&
        product.images.isNotEmpty) {
      _displayedImages = product.images.map((s) => _normalizeUrl(s)).toList();
    }

    final addToCartState = ref.watch(addToCartControllerProvider);
    final stockInfo = _resolveStockInfo(product);
    final isInStock = stockInfo['isInStock'] as bool;
    final stockCount = stockInfo['stockCount'] as int?;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0x44FF1493),
        title: _searchBar(),
      ),
      body: product == null
          ? (waitingForNotFound
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppText(
                          'Product not found',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        const SizedBox(height: 8),
                        const AppText(
                          'Please try again after some time.',
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: _onRefresh,
                          child: const AppText('Retry', fontSize: 12),
                        ),
                      ],
                    ),
                  ))
          : RefreshIndicator(
              onRefresh: _onRefresh,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        product.title,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                      const SizedBox(height: 8),

                      // images are initialized above in build when product is available
                      if (_displayedImages.isNotEmpty) ...[
                        SizedBox(
                          height: 300,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _displayedImages.length,
                            onPageChanged: (i) =>
                                setState(() => _currentIndex = i),
                            itemBuilder: (context, i) => CachedImage(
                              imageUrl: _displayedImages[i],
                              fit: BoxFit.cover,
                              height: 300,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 70,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _displayedImages.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final u = _displayedImages[i];
                              return GestureDetector(
                                onTap: () {
                                  _pageController.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeInOut,
                                  );
                                  setState(() => _currentIndex = i);
                                },
                                child: Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _currentIndex == i
                                          ? Colors.blue
                                          : Colors.grey.shade300,
                                      width: 2,
                                    ),
                                  ),
                                  child: CachedImage(
                                    imageUrl: u,
                                    width: 70,
                                    height: 70,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      Row(
                        children: [
                          AppText(
                            product.price != null
                                ? '₹${product.price!.toStringAsFixed(0)}'
                                : 'Price unavailable',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          const SizedBox(width: 12),
                          if (product.originalPrice != null)
                            AppText(
                              'M.R.P. ₹${product.originalPrice!.toStringAsFixed(0)}',
                              color: Colors.grey,
                            ),
                          const SizedBox(width: 10),
                          AppText(
                            isInStock
                                ? (stockCount != null
                                      ? 'In stock ($stockCount left)'
                                      : 'In stock')
                                : 'Out of stock',
                            color: isInStock ? Colors.green : Colors.red,
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      // Size selector (under images) - collects size-like values from variants
                      Builder(
                        builder: (context) {
                          final sizes = <String>[];
                          final Map<String, int> sizeToVariant = {};
                          for (var i = 0; i < product.variantsRaw.length; i++) {
                            final v = product.variantsRaw[i];
                            for (final k in v.keys) {
                              final lower = k.toString().toLowerCase();
                              final val = v[k];
                              if (val == null) continue;
                              final s = val.toString();
                              if (lower.contains('size')) {
                                if (!sizes.contains(s)) {
                                  sizes.add(s);
                                  sizeToVariant[s] = i;
                                }
                              } else if ([
                                'label',
                                'option',
                                'value',
                              ].contains(lower)) {
                                // heuristic: short values likely sizes (S, M, L, XL, etc.)
                                if (s.length <= 4 ||
                                    RegExp(
                                      r'^(xs|s|m|l|xl|xxl|xxxl|\d+)$',
                                      caseSensitive: false,
                                    ).hasMatch(s.toLowerCase())) {
                                  if (!sizes.contains(s)) {
                                    sizes.add(s);
                                    sizeToVariant[s] = i;
                                  }
                                }
                              }
                            }
                          }

                          if (sizes.isEmpty) return const SizedBox.shrink();

                          // ensure a selected size
                          if (_selectedSizeIndex == null)
                            _selectedSizeIndex = 0;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const AppText(
                                    'Selected Size:',
                                    fontWeight: FontWeight.w700,
                                  ),
                                  const SizedBox(width: 8),
                                  AppText(
                                    sizes[_selectedSizeIndex!],
                                    color: Colors.black87,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: List.generate(sizes.length, (i) {
                                  final s = sizes[i];
                                  final selected = _selectedSizeIndex == i;
                                  return GestureDetector(
                                    onTap: () {
                                      // find variant index for this size and select variant
                                      final vi = sizeToVariant[s] ?? 0;
                                      final v = product.variantsRaw[vi];
                                      final varImages = <String>[];
                                      try {
                                        if (v['images'] is List) {
                                          for (final it in v['images']) {
                                            if (it == null) continue;
                                            if (it is String) {
                                              varImages.add(_normalizeUrl(it));
                                            } else if (it is Map) {
                                              final ss =
                                                  (it['url'] ??
                                                          it['image'] ??
                                                          it['path'])
                                                      ?.toString();
                                              if (ss != null) {
                                                varImages.add(
                                                  _normalizeUrl(ss),
                                                );
                                              }
                                            }
                                          }
                                        } else if (v['image'] is String)
                                          varImages.add(
                                            _normalizeUrl(v['image']),
                                          );
                                        else if (v['image_url'] is String)
                                          varImages.add(
                                            _normalizeUrl(v['image_url']),
                                          );
                                      } catch (_) {}

                                      setState(() {
                                        _selectedSizeIndex = i;
                                      });
                                      _selectVariant(
                                        vi,
                                        v,
                                        varImages.map((s) => s.trim()).toList(),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? Colors.black
                                            : Colors.white,
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: AppText(
                                        s,
                                        color: selected
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        },
                      ),
                      AppText(
                        product.description ?? 'No description available',
                      ),
                      const SizedBox(height: 16),
                      const Divider(),

                      const SizedBox(height: 12),
                      AppText(
                        product.description ?? 'No description available',
                      ),
                      const SizedBox(height: 16),
                      const Divider(),

                      // Specifications (two-column like marketplace)
                      AppText(
                        'Specifications',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (context) {
                          final specs = <MapEntry<String, String>>[];
                          if (product.variantsRaw.isNotEmpty) {
                            final first = product.variantsRaw.first;
                            for (final k in first.keys) {
                              if (k == 'images' ||
                                  k == 'image' ||
                                  k == 'image_url' ||
                                  k == 'price' ||
                                  k == 'selling_price' ||
                                  k == 'stock' ||
                                  k == 'in_stock') {
                                continue;
                              }
                              final v = first[k];
                              specs.add(
                                MapEntry(k.toString(), v?.toString() ?? '-'),
                              );
                            }
                          }

                          if (specs.isEmpty) {
                            return AppText(
                              'No specification information available',
                              color: Colors.grey,
                            );
                          }

                          // render two columns
                          final rows = <Widget>[];
                          for (var i = 0; i < specs.length; i += 2) {
                            final left = specs[i];
                            final right = (i + 1) < specs.length
                                ? specs[i + 1]
                                : null;
                            rows.add(
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AppText(
                                            left.key,
                                            color: Colors.grey[700],
                                          ),
                                          const SizedBox(height: 6),
                                          AppText(
                                            left.value,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: right == null
                                          ? const SizedBox.shrink()
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                AppText(
                                                  right.key,
                                                  color: Colors.grey[700],
                                                ),
                                                const SizedBox(height: 6),
                                                AppText(
                                                  right.value,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Column(children: rows);
                        },
                      ),

                      const SizedBox(height: 16),

                      AppText(
                        'Variants',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                      const SizedBox(height: 8),
                      if (product.variantsRaw.isEmpty)
                        AppText(
                          'No variant information available',
                          color: Colors.grey,
                        )
                      else
                        Column(
                          children: List.generate(product.variantsRaw.length, (
                            vi,
                          ) {
                            final v = product.variantsRaw[vi];

                            // gather variant images (kept for selection logic)
                            final List<String> varImages = [];
                            try {
                              if (v['images'] is List) {
                                for (final it in v['images']) {
                                  if (it == null) continue;
                                  if (it is String) {
                                    varImages.add(_normalizeUrl(it));
                                  } else if (it is Map) {
                                    final s =
                                        (it['url'] ?? it['image'] ?? it['path'])
                                            ?.toString();
                                    if (s != null) {
                                      varImages.add(_normalizeUrl(s));
                                    }
                                  }
                                }
                              } else if (v['image'] is String)
                                varImages.add(_normalizeUrl(v['image']));
                              else if (v['image_url'] is String)
                                varImages.add(_normalizeUrl(v['image_url']));
                            } catch (_) {}

                            // show variant attributes in simple key : value rows (left: key, right: value)
                            final attributeKeys = v.keys
                                .where(
                                  (k) =>
                                      k != 'images' &&
                                      k != 'image' &&
                                      k != 'image_url',
                                )
                                .toList();

                            return GestureDetector(
                              onTap: () => _selectVariant(
                                vi,
                                v,
                                varImages.map((s) => s.trim()).toList(),
                              ),
                              child: Card(
                                color: _selectedVariantIndex == vi
                                    ? Colors.grey.shade100
                                    : Colors.white,
                                elevation: 0,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: attributeKeys.map((k) {
                                      final val = v[k];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: AppText(
                                                k.toString(),
                                                fontSize: 14,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Flexible(
                                              child: Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: AppText(
                                                  val == null
                                                      ? '-'
                                                      : val.toString(),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap:
                                  !isInStock ||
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
                                  color: isInStock
                                      ? const Color(0x66FF1493)
                                      : Colors.grey.shade400,
                                ),
                                child: Center(
                                  child: !isInStock
                                      ? AppText(
                                          'Out of stock',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        )
                                      : addToCartState.status ==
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
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Map<String, dynamic> _resolveStockInfo(ProductDetail? product) {
    if (product == null) {
      return {'isInStock': false, 'stockCount': null};
    }

    bool? parsedInStock;
    int? parsedStockCount;

    int parseInt(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    if (product.variantsRaw.isNotEmpty) {
      final idx = (_selectedVariantIndex ?? selectedVariantIndex);
      final safeIndex = idx < 0
          ? 0
          : (idx >= product.variantsRaw.length
                ? product.variantsRaw.length - 1
                : idx);
      final variant = product.variantsRaw[safeIndex];

      if (variant['in_stock'] is bool) {
        parsedInStock = variant['in_stock'] as bool;
      }

      final stockRaw = variant['stock'] ?? variant['quantity'];
      if (stockRaw != null) {
        final count = parseInt(stockRaw);
        parsedStockCount = count;
        parsedInStock ??= count > 0;
      }
    }

    parsedInStock ??= product.inStock ?? true;

    return {'isInStock': parsedInStock, 'stockCount': parsedStockCount};
  }

  String _normalizeUrl(String url) {
    final trimmed = url.toString().trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    try {
      var base = ApiConfig.baseUrlByEnvironment;
      base = base.replaceFirst('/api/', '');
      if (!base.endsWith('/') && !trimmed.startsWith('/')) {
        return base + '/' + trimmed;
      }
      return base + (trimmed.startsWith('/') ? trimmed.substring(1) : trimmed);
    } catch (_) {
      return trimmed;
    }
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
        ],
      ),
    );
  }
}
