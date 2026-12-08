import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/provider/favourite_list_provider.dart';
import 'package:grandMastii/features/e-commerce/model/favourite_list_item.dart';
import 'package:grandMastii/features/e-commerce/view/product_details_clean.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

class WishlistPage extends ConsumerStatefulWidget {
  const WishlistPage({super.key, required this.userId});

  final int userId;

  @override
  ConsumerState<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends ConsumerState<WishlistPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(favouriteListProvider(widget.userId));
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(favouriteListProvider(widget.userId));
    await ref.read(favouriteListProvider(widget.userId).future);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userId <= 0) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0x44FF1493),
          title: const AppText(
            'Wishlist',
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        body: const Center(
          child: AppText('Please login to view your wishlist'),
        ),
      );
    }

    final wishlistAsync = ref.watch(favouriteListProvider(widget.userId));

    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),
      appBar: AppBar(
        backgroundColor: const Color(0x44FF1493),
        elevation: 0,
        title: const AppText(
          'My Wishlist',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: wishlistAsync.when(
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 160),
                  Center(child: AppText('No wishlist items found')),
                ],
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return _WishlistItemCard(item: item);
              },
            );
          },
          loading: () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 160),
              Center(child: CircularProgressIndicator()),
            ],
          ),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 160),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AppText('Failed to load wishlist: $error'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WishlistItemCard extends StatelessWidget {
  const _WishlistItemCard({required this.item});

  final FavouriteListItem item;

  @override
  Widget build(BuildContext context) {
    final priceText = item.price != null
        ? '₹${item.price!.toStringAsFixed(0)}'
        : 'Price unavailable';
    final originalPriceText = item.originalPrice != null
        ? '₹${item.originalPrice!.toStringAsFixed(0)}'
        : null;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: item.productId > 0
            ? () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        ProductDetailScreenClean(productId: item.productId),
                  ),
                );
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 96,
                  height: 96,
                  color: Colors.grey.shade100,
                  child: item.imageUrl.trim().isNotEmpty
                      ? CachedImage(
                          imageUrl: item.imageUrl,
                          fit: BoxFit.cover,
                          width: 96,
                          height: 96,
                        )
                      : const Icon(Icons.image_not_supported_outlined),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      item.name.isNotEmpty ? item.name : 'Unnamed Product',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        AppText(
                          priceText,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        if (originalPriceText != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            originalPriceText,
                            style: const TextStyle(
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.favorite, color: Colors.red, size: 16),
                        const SizedBox(width: 4),
                        AppText(
                          item.isFavourite ? 'Saved in wishlist' : 'Not saved',
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                        if (item.avgRating != null) ...[
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.star,
                            color: Colors.orange,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          AppText(
                            item.avgRating!.toStringAsFixed(1),
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ],
                        if (item.totalReviews > 0) ...[
                          const SizedBox(width: 6),
                          AppText(
                            '(${item.totalReviews})',
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}
