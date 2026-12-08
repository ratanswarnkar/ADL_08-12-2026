import 'package:flutter/material.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/models/eComConfig.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import '../../../shared/utlis/image_prefetch_image.dart';
import '../../e-commerce/menu/view/my_menu.dart';
import '../repository/ecom_config_repo.dart';

class HorizontalCategoryList extends StatefulWidget {
  const HorizontalCategoryList({Key? key}) : super(key: key);

  @override
  State<HorizontalCategoryList> createState() => _HorizontalCategoryListState();
}

class _HorizontalCategoryListState extends State<HorizontalCategoryList> {
  final EcomConfigRepository _repo = EcomConfigRepository();
  late Future<List<Category>> _futureCategories;

  @override
  void initState() {
    super.initState();
    _futureCategories = _loadCategories();
  }

  Future<List<Category>> _loadCategories() async {
    await _repo.fetchAndSaveConfig();
    return _repo.getCategories(limit: 5);
  }

  String? _resolveImageUrl(String? image) {
    final value = (image ?? '').trim();
    if (value.isEmpty) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    return '${ApiConfig.baseUrlByEnvironment}storage/$value';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: FutureBuilder<List<Category>>(
        future: _futureCategories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = snapshot.data ?? <Category>[];

          final urls = categories
              .map((c) => _resolveImageUrl(c.image))
              .toList();

          ImagePrefetchManager.prefetch(context, urls: urls, mounted: mounted);

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length + 1,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (context, i) {
              if (i == categories.length) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MyMenuScreen()),
                    );
                  },
                  child: Container(
                    width: 75,
                    margin: const EdgeInsets.only(left: 10),
                    child: Column(
                      children: [
                        Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade300,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        AppText(
                          'See All',
                          fontSize: 11,
                          color: AppColor.bottomNavDarkBg,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final cat = categories[i];
              final imageUrl = _resolveImageUrl(cat.image);
              final imageProvider = ImagePrefetchManager.provider(imageUrl);

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyMenuScreen(initialCategoryId: cat.id),
                    ),
                  );
                },
                child: Container(
                  width: 67,
                  margin: const EdgeInsets.only(left: 10),
                  child: Column(
                    children: [
                      Container(
                        height: 60,
                        width: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey.shade200,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: imageProvider != null
                              ? Image(
                                  image: imageProvider,
                                  fit: BoxFit.cover,
                                  width: 60,
                                  height: 60,
                                  errorBuilder: (_, __, ___) => const Center(
                                    child: Icon(
                                      Icons.category,
                                      color: Colors.black26,
                                    ),
                                  ),
                                )
                              : const Center(
                                  child: Icon(
                                    Icons.category,
                                    color: Colors.black26,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      AppText(
                        cat.name ?? '',
                        fontSize: 11,
                        color: AppColor.bottomNavDarkBg,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
