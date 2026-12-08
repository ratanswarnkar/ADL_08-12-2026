import 'package:flutter/material.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import '../models/product.dart';

class EcomProductsListScreen extends StatelessWidget {
  final String title;
  final List<Product> products;
  final Future<void> Function()? onRefresh;

  const EcomProductsListScreen({
    super.key,
    required this.title,
    required this.products,
    this.onRefresh,
  });

  Future<void> _handleRefresh() async {
    if (onRefresh != null) {
      await onRefresh!();
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0x44FF1493),
        title: AppText(title, fontSize: 16, fontWeight: FontWeight.w700),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemCount: products.length,
          itemBuilder: (_, i) {
            final p = products[i];
            final priceText = p.price != null
                ? '₹${p.price!.toStringAsFixed(0)}'
                : '';

            return GestureDetector(
              onTap: () {
                // You can navigate to detail page here if needed
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(10),
                      ),
                      child: p.imageUrl != null
                          ? CachedImage(
                              imageUrl: p.imageUrl!,
                              height: 140,
                              fit: BoxFit.cover,
                            )
                          : const SizedBox(height: 140),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: AppText(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (p.description != null && p.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: AppText(
                          p.description!,
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: AppText(
                        priceText,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
