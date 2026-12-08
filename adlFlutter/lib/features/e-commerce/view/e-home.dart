import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import '../../e-commerce/cart/view/address_map_picker.dart';
import '../../e-commerce/provider/cart_provider.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../e-commerce/cart/view/my_cart_screen.dart';
import '../widgets/horizontal_cat_list.dart';
import '../repository/product_repository.dart';
import '../repository/ecom_config_repo.dart';
import '../models/product.dart';
import '../view/all_product_screen.dart';
import '../view/product_details.dart';
import '../model/product_model.dart' as ui_model;

class EmoceHomePage extends StatefulWidget {
  const EmoceHomePage({super.key});

  @override
  State<EmoceHomePage> createState() => _EmoceHomePageState();
}

class _EmoceHomePageState extends State<EmoceHomePage> {
  int _refreshVersion = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() {
      _refreshVersion++;
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Container(
                    width: ScreenSize.width,
                    decoration: const BoxDecoration(color: Color(0x44FF1493)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset(
                          Graphics.appLogo,
                          height: ScreenSize.height * 0.05,
                          width: ScreenSize.width * 0.4,
                          fit: BoxFit.contain,
                        ),
                        Stack(
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AmazonCartPage(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.shopping_cart_outlined,
                                size: 20,
                              ),
                            ),

                            /// 🔴 Badge Count
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final userId =
                                      ref.watch(localUserProvider).value?.id ??
                                      0;
                                  final cartAsync = ref.watch(
                                    cartProvider(userId),
                                  );

                                  return cartAsync.when(
                                    data: (cart) {
                                      final count = cart?.items.length ?? 0;

                                      if (count == 0) return const SizedBox();

                                      return Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        constraints: const BoxConstraints(
                                          minWidth: 18,
                                          minHeight: 18,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$count',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    loading: () => const SizedBox(),
                                    error: (_, __) => const SizedBox(),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        // IconButton(
                        //   onPressed: () {
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (_) => AmazonCartPage(),
                        //       ),
                        //     );
                        //   },
                        //   icon: const Icon(
                        //     Icons.shopping_cart_outlined,
                        //     size: 20,
                        //   ),
                        // ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),
                  LocationBar(key: ValueKey('loc_$_refreshVersion')),
                  const SizedBox(height: AppSpacing.md),
                  _BannerSlider(key: ValueKey('banner_$_refreshVersion')),
                  const SizedBox(height: AppSpacing.md),
                  const SizedBox(height: AppSpacing.md),
                  HorizontalCategoryList(key: ValueKey('cat_$_refreshVersion')),
                  const SizedBox(height: AppSpacing.md),
                  _OfferGrid(key: ValueKey('offer_$_refreshVersion')),
                ],
              ),
            ),
    );
  }
}

// class EmoceHomePage extends StatefulWidget {
//   const EmoceHomePage({super.key});
//
//   @override
//   State<EmoceHomePage> createState() => _EmoceHomePageState();
// }
//
// class _EmoceHomePageState extends State<EmoceHomePage> {
//   int _refreshVersion = 0;
//
//   Future<void> _onRefresh() async {
//     setState(() {
//       _refreshVersion++;
//     });
//     await Future<void>.delayed(const Duration(milliseconds: 250));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: RefreshIndicator(
//         onRefresh: _onRefresh,
//         child: ListView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           children: [
//             Container(
//               // height: ScreenSize.height * 0.1,
//               width: ScreenSize.width,
//               decoration: BoxDecoration(color: Color(0x44FF1493)),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Image.asset(
//                     Graphics.appLogo,
//                     height: ScreenSize.height * 0.05,
//                     width: ScreenSize.width * 0.4,
//                     fit: BoxFit.contain,
//                   ),
//                   IconButton(
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => AmazonCartPage()),
//                       );
//                     },
//                     icon: Icon(
//                       Icons.shopping_cart_outlined,
//                       color: Colors.black,
//                       size: 20,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // SizedBox(height: 10),
//             // _SearchSection(),
//             SizedBox(height: 10),
//             LocationBar(key: ValueKey('loc_$_refreshVersion')),
//             SizedBox(height: 10),
//             _BannerSlider(key: ValueKey('banner_$_refreshVersion')),
//             SizedBox(height: 10),
//             HorizontalCategoryList(key: ValueKey('cat_$_refreshVersion')),
//             SizedBox(height: 10),
//             _OfferGrid(key: ValueKey('offer_$_refreshVersion')),
//           ],
//         ),
//       ),
//     );
//   }
// }

class _SearchSection extends StatelessWidget {
  const _SearchSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        height: 45,
        decoration: BoxDecoration(color: Colors.white),
        child: Center(
          child: const TextField(
            style: TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: "Search or ask a question",

              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }
}

// ================== LOCATION ==================
class LocationBar extends StatefulWidget {
  const LocationBar({super.key});

  @override
  State<LocationBar> createState() => _LocationBarState();
}

class _LocationBarState extends State<LocationBar> {
  String locationText = "Delivering to 226016 - Update location";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GestureDetector(
        onTap: () async {
          final mapAddress = await Navigator.of(context).push<String>(
            MaterialPageRoute(
              builder: (_) => AddressMapPickerPage(
                useCurrentLocation: true, // ya false as per need
                autoConfirmCurrentLocation: true,
              ),
            ),
          );

          if (mapAddress != null && mapAddress.isNotEmpty) {
            setState(() {
              locationText = mapAddress;
            });
          }
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0x44FF1493),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, size: 18),
              const SizedBox(width: 6),
              Expanded(child: AppText(locationText, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerSlider extends StatefulWidget {
  const _BannerSlider({super.key});

  @override
  State<_BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<_BannerSlider> {
  bool _loading = true;
  List<String> _banners = [];
  final EcomConfigRepository _configRepo = EcomConfigRepository();

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    await _configRepo.fetchAndSaveConfig();
    var banners = await _configRepo.getBannerImagesByType('homepage');
    if (banners.isEmpty) {
      banners = await ProductRepository().getBanners(limit: 20);
    }
    if (mounted) {
      setState(() {
        _banners = banners;
        _loading = false;
      });
      try {
        debugPrint('Ecom banners loaded: ${_banners.length}');
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox(height: 170);

    if (_banners.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 170,
      child: PageView.builder(
        itemCount: _banners.length,
        itemBuilder: (_, i) {
          final url = _banners[i];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedImage(imageUrl: url, fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   if (_loading) {
  //     return const SizedBox(
  //       height: 170,
  //       child: Center(child: CircularProgressIndicator()),
  //     );
  //   }
  //
  //   if (_banners.isEmpty) return const SizedBox.shrink();
  //
  //   return SizedBox(
  //     height: 170,
  //     child: PageView.builder(
  //       itemCount: _banners.length,
  //       itemBuilder: (_, i) {
  //         final url = _banners[i];
  //         return Container(
  //           margin: const EdgeInsets.symmetric(horizontal: 12),
  //           child: ClipRRect(
  //             borderRadius: BorderRadius.circular(12),
  //             child: CachedImage(imageUrl: url, fit: BoxFit.cover),
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }
}

// ================== GRID ==================
class _OfferGrid extends StatefulWidget {
  const _OfferGrid({super.key});

  @override
  State<_OfferGrid> createState() => _OfferGridState();
}

class _OfferGridState extends State<_OfferGrid> {
  bool _isLoading = true;
  Map<String, List<Product>> _sections = {};
  String _heading = '';

  List<Product> get _topRated => _sections['topRated'] ?? <Product>[];
  List<Product> get _topSelling => _sections['topSelling'] ?? <Product>[];
  List<Product> get _all => _sections['all'] ?? <Product>[];

  @override
  void initState() {
    super.initState();
    _loadSections();
  }

  Future<void> _loadSections() async {
    try {
      final sections = await ProductRepository().getSections(limit: 12);
      final heading = await ProductRepository().getSectionsTitle(limit: 12);
      if (mounted) {
        setState(() {
          _sections = sections;
          _heading = heading;
          _isLoading = false;
        });
        try {
          debugPrint(
            'Ecom sections loaded: topRated=${_topRated.length} topSelling=${_topSelling.length} all=${_all.length} heading=${_heading}',
          );
        } catch (_) {}
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _sections = {};
          _isLoading = false;
        });
        try {
          debugPrint('Ecom sections load failed or empty');
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_heading.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 12.0),
            child: AppText(_heading, fontSize: 15, fontWeight: FontWeight.w700),
          ),

        // ✅ Top Rated (same)
        if (_topRated.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AppText(
                  'Top Rated',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                TextButton(
                  onPressed: () {
                    final list = _topRated
                        .map(
                          (p) => ui_model.Product(
                            id: p.id,
                            title: p.title,
                            image: p.imageUrl ?? '',
                            price: p.price?.toDouble() ?? 0.0,
                            rating: 0.0,
                            reviews: 0,
                          ),
                        )
                        .toList();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductScreen(
                          initialProducts: list,
                          title: 'Top Rated',
                        ),
                      ),
                    );
                  },
                  child: const AppText('See all', color: Colors.blue),
                ),
              ],
            ),
          ),
          SizedBox(
            height: ScreenSize.height * 0.26,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              scrollDirection: Axis.horizontal,
              itemCount: _topRated.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) =>
                  SizedBox(width: 160, child: _Card(product: _topRated[i])),
            ),
          ),
        ],

        // ✅ Top Selling (same)
        if (_topSelling.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  'Top Selling',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                TextButton(
                  onPressed: () {
                    final list = _topSelling
                        .map(
                          (p) => ui_model.Product(
                            id: p.id,
                            title: p.title,
                            image: p.imageUrl ?? '',
                            price: p.price?.toDouble() ?? 0.0,
                            rating: 0.0,
                            reviews: 0,
                          ),
                        )
                        .toList();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductScreen(
                          initialProducts: list,
                          title: 'Top Selling',
                        ),
                      ),
                    );
                  },
                  child: const AppText('See all', color: Colors.blue),
                ),
              ],
            ),
          ),
          SizedBox(
            height: ScreenSize.height * 0.26,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              scrollDirection: Axis.horizontal,
              itemCount: _topSelling.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) =>
                  SizedBox(width: 160, child: _Card(product: _topSelling[i])),
            ),
          ),
        ],

        // ✅ Grid (same)
        if (_all.isNotEmpty)
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: _all.length,
            itemBuilder: (_, i) => _Card(product: _all[i]),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Product product;

  const _Card({required this.product});

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl ?? '';
    final title = product.title;

    final price = product.price;
    final originalPrice = product.originalPrice;
    final discount = product.discount;

    final priceText = (price != null && price > 0)
        ? '₹${price.toStringAsFixed(0)}'
        : '';

    final originalPriceText =
        (originalPrice != null && price != null && originalPrice > price)
        ? '₹${originalPrice.toStringAsFixed(0)}'
        : '';

    final discountText = (discount != null && discount > 0)
        ? '$discount% OFF'
        : '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: product.id),
          ),
        );
      },
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼 IMAGE
            Container(
              padding: const EdgeInsets.all(6),
              height: ScreenSize.height * 0.12,
              width: ScreenSize.height * 0.12,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? CachedImage(imageUrl: imageUrl, fit: BoxFit.cover)
                    : const Icon(Icons.image, size: 40, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 6),

            // 📦 DETAILS
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🏷 TITLE
                  AppText(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),

                  const SizedBox(height: 2),

                  // 📝 DESCRIPTION
                  if (product.description != null &&
                      product.description!.isNotEmpty)
                    AppText(
                      product.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      color: Colors.black54,
                      fontSize: 12,
                    ),

                  const SizedBox(height: 4),

                  // 💰 PRICE SECTION
                  if (priceText.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // FINAL PRICE
                        AppText(
                          priceText,
                          color: Colors.blueAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),

                        const SizedBox(height: 2),

                        // MRP + DISCOUNT
                        if (originalPriceText.isNotEmpty ||
                            discountText.isNotEmpty)
                          Row(
                            children: [
                              if (originalPriceText.isNotEmpty)
                                Text(
                                  originalPriceText,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),

                              const SizedBox(width: 6),

                              if (discountText.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: AppText(
                                    discountText,
                                    color: Colors.green,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
