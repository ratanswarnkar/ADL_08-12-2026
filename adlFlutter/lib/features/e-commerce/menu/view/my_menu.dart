import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/e-commerce/view/product_details.dart';

import '../../../../core/api/models/eComConfig.dart';
import '../../../../shared/utlis/image_prefetch_image.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../repository/ecom_config_repo.dart';
// import '../../view/product_details_clean.dart';

class MyMenuScreen extends StatefulWidget {
  final int? initialCategoryId;
  const MyMenuScreen({super.key, this.initialCategoryId});

  @override
  State<MyMenuScreen> createState() => _MyMenuScreenState();
}

class _MyMenuScreenState extends State<MyMenuScreen> {
  final EcomConfigRepository _repo = EcomConfigRepository();

  // In-memory cache (persists while app process is alive)
  static List<Category>? _cachedCategories;
  static final Map<int, List<Subcategory>> _cachedSubsByCategory =
      <int, List<Subcategory>>{};
  static int? _cachedSelectedCategoryId;

  List<Category> _categories = <Category>[];
  List<Subcategory> _subcategories = <Subcategory>[];
  int? _selectedCategoryId;
  bool _loading = true;

  // ProductDetail _mapSubToProduct(Subcategory sub) {
  //   return ProductDetail(
  //     title: sub.name ?? '',
  //     price: 0.0,
  //     images: <String>[if ((sub.image ?? '').isNotEmpty) sub.image!],
  //   );
  // }

  @override
  void initState() {
    super.initState();
    _hydrateFromCacheOrLoad();
  }

  Future<void> _hydrateFromCacheOrLoad() async {
    final hasCatsCache =
        _cachedCategories != null && _cachedCategories!.isNotEmpty;

    if (hasCatsCache) {
      final initialId =
          widget.initialCategoryId ??
          _cachedSelectedCategoryId ??
          _cachedCategories!.first.id;
      final cachedSubs = initialId != null
          ? (_cachedSubsByCategory[initialId] ?? <Subcategory>[])
          : <Subcategory>[];

      setState(() {
        _categories = _cachedCategories!;
        _selectedCategoryId = initialId;
        _subcategories = cachedSubs;
        _loading = false; // no shimmer when cache exists
      });

      _prefetchImages(cats: _categories, subs: _subcategories);

      // Silent refresh in background (no shimmer)
      _silentRefresh(initialId);
      return;
    }

    await _loadMenuData(showLoader: true);
  }

  Future<void> _silentRefresh(int? selectedId) async {
    final cats = await _repo.getAllCategories();
    int? sid = selectedId ?? widget.initialCategoryId;
    if (sid == null && cats.isNotEmpty) sid = cats.first.id;

    List<Subcategory> subs = <Subcategory>[];
    if (sid != null) {
      subs = await _repo.getSubcategoriesForCategory(sid);
    }

    // update static cache
    _cachedCategories = cats;
    _cachedSelectedCategoryId = sid;
    if (sid != null) {
      _cachedSubsByCategory[sid] = subs;
    }

    if (!mounted) return;
    setState(() {
      _categories = cats;
      _selectedCategoryId = sid;
      _subcategories = subs;
    });

    _prefetchImages(cats: cats, subs: subs);
  }

  Future<void> _loadMenuData({required bool showLoader}) async {
    if (showLoader) {
      setState(() => _loading = true);
    }

    final cats = await _repo.getAllCategories();
    int? selectedId = widget.initialCategoryId;

    if (selectedId == null && cats.isNotEmpty) {
      selectedId = cats.first.id;
    }

    List<Subcategory> subs = <Subcategory>[];
    if (selectedId != null) {
      // use per-category cache first
      if (_cachedSubsByCategory.containsKey(selectedId)) {
        subs = _cachedSubsByCategory[selectedId]!;
      } else {
        subs = await _repo.getSubcategoriesForCategory(selectedId);
      }
    }

    // update static cache
    _cachedCategories = cats;
    _cachedSelectedCategoryId = selectedId;
    if (selectedId != null) {
      _cachedSubsByCategory[selectedId] = subs;
    }

    if (!mounted) return;
    setState(() {
      _categories = cats;
      _selectedCategoryId = selectedId;
      _subcategories = subs;
      _loading = false;
    });

    _prefetchImages(cats: cats, subs: subs);
  }

  Future<void> _onCategoryTap(Category category) async {
    final id = category.id;
    if (id == null) return;

    // instant UI from cache if present
    if (_cachedSubsByCategory.containsKey(id)) {
      setState(() {
        _selectedCategoryId = id;
        _subcategories = _cachedSubsByCategory[id]!;
        _loading = false;
      });
      _cachedSelectedCategoryId = id;
      _prefetchImages(cats: _categories, subs: _subcategories);
      return;
    }

    // only small transition, avoid full blank shimmer
    setState(() {
      _selectedCategoryId = id;
      _loading = true;
    });

    final subs = await _repo.getSubcategoriesForCategory(id);

    _cachedSubsByCategory[id] = subs;
    _cachedSelectedCategoryId = id;

    if (!mounted) return;
    setState(() {
      _subcategories = subs;
      _loading = false;
    });

    _prefetchImages(cats: _categories, subs: subs);
  }

  void _prefetchImages({
    required List<Category> cats,
    required List<Subcategory> subs,
  }) {
    final urls = <String?>[
      ...cats.map((c) => c.image),
      ...subs.map((s) => s.image),
    ];
    ImagePrefetchManager.prefetch(context, urls: urls, mounted: mounted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const AppText('Menu'),
        backgroundColor: const Color(0x44FF1493),
      ),
      body: _loading && _categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 95,
                  color: const Color(0xFFF0F2F2),
                  child: ListView.builder(
                    itemCount: _categories.length,
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      final selected = cat.id == _selectedCategoryId;

                      return GestureDetector(
                        onTap: () => _onCategoryTap(cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? Colors.white : Colors.transparent,
                            border: selected
                                ? const Border(
                                    left: BorderSide(
                                      color: Color(0xFFFF9900),
                                      width: 3,
                                    ),
                                  )
                                : null,
                          ),
                          child: Column(
                            children: [
                              ClipOval(
                                child: ImagePrefetchManager.cachedImage(
                                  cat.image,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              const SizedBox(height: 6),
                              AppText(
                                cat.name ?? '',
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                fontSize: 10,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.normal,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _selectedCategoryId == null
                        ? const Center(child: AppText('No category found'))
                        : _subcategories.isEmpty
                        ? const Center(child: AppText('No subcategories'))
                        : GridView.builder(
                            itemCount: _subcategories.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 0.88,
                                ),
                            itemBuilder: (context, i) {
                              final sub = _subcategories[i];
                              return GestureDetector(
                                onTap: () {
                                  final productId = sub.id;
                                  if (productId == null || productId <= 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: AppText(
                                          'Product details not available',
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                        productId: productId,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 3,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ImagePrefetchManager.cachedImage(
                                        sub.image,
                                        width: ScreenSize.width * 0.16,
                                        height: ScreenSize.width * 0.16,
                                        fit: BoxFit.contain,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      const SizedBox(height: 6),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: AppText(
                                          sub.name ?? '',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
