import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import '../provider/product_provider.dart';
import '../widgets/product_card.dart';
import '../model/product_model.dart' as ui_model;

class ProductScreen extends ConsumerStatefulWidget {
  final List<ui_model.Product>? initialProducts;
  final String? title;

  const ProductScreen({super.key, this.initialProducts, this.title});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  Future<void> _onRefresh() async {
    if (widget.initialProducts == null) {
      await ref.read(productProvider.notifier).loadProducts();
      return;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final products =
        (widget.initialProducts ?? ref.watch(productProvider)) as List<dynamic>;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0x44FF1493),
        title: AppText(
          widget.title ?? 'Products',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          children: [
            // AmazonTopBar(), // intentionally not shown when using unified ProductScreen
            // _buildFilters(), // filters commented out as requested
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(10),
                  itemCount: products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemBuilder: (context, index) {
                    return ProductCard(
                      product: products[index] as ui_model.Product,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AmazonTopBar extends StatelessWidget {
  const AmazonTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0x44FF1493),
      // color: const Color(0xfff7ca8a), // light orange bg
      padding: const EdgeInsets.only(top: 50),
      child: Column(
        children: [
          // IconButton(onPressed: () {}, icon: Icon(Icons.arrow_back)),
          Row(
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
              // Icon(Icons.qr_code_scanner, color: Colors.black),
              SizedBox(width: 10),
            ],
          ),

          const SizedBox(height: 10),

          /// 📍 LOCATION ROW
          Container(
            color: Color(0x44FF1493),
            // color: const Color(0xfff7ba8a),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 18),

                  const SizedBox(width: 5),

                  const Expanded(
                    child: AppText(
                      "Delivering to 226016 - Update location",
                      fontSize: 13,
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const AppText(
                      "Join Prime",
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
