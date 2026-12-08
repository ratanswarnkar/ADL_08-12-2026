import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/features/e-commerce/view/product_details.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

import '../model/product_model.dart';
import '../view/product_details_clean.dart';

class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        // Navigate to detail screen by id; the screen will fetch details via provider
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: product.id),
          ),
        );
      },

      child: Container(
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              blurRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(10),
              ),
              child: product.image.isNotEmpty
                  ? CachedImage(
                      imageUrl: product.image,
                      height: 140,
                      fit: BoxFit.cover,
                    )
                  : const SizedBox(height: 140),
            ),

            // Middle content (title, rating, price) expands to avoid overflow
            Padding(
              padding: EdgeInsets.only(left: 8.0, right: 8, top: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    product.title,
                    maxLines: 1,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // const SizedBox(height: 6),
                  Row(
                    children: [
                      AppText(product.rating.toString(), fontSize: 12),
                      const Icon(Icons.star, color: Colors.orange, size: 12),
                      AppText(" (${product.reviews})", fontSize: 12),
                    ],
                  ),
                  // const Spacer(),
                  AppText(
                    "₹${product.price}",
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ),
            ),
            // const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
