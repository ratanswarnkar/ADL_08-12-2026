import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/model/order_history.dart';
import 'package:grandMastii/features/e-commerce/repository/ecom_config_repo.dart';
import 'package:grandMastii/features/e-commerce/provider/order_history_provider.dart';
import 'package:grandMastii/features/e-commerce/orders/view/order_details_page.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

class OrderHistoryPage extends ConsumerStatefulWidget {
  const OrderHistoryPage({super.key, required this.userId});

  final int userId;

  @override
  ConsumerState<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends ConsumerState<OrderHistoryPage> {
  final EcomConfigRepository _configRepo = EcomConfigRepository();
  List<String> _orderBanners = <String>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(orderHistoryListProvider(widget.userId));
      _loadOrderBanners();
    });
  }

  Future<void> _loadOrderBanners() async {
    await _configRepo.fetchAndSaveConfig();
    final banners = await _configRepo.getBannerImagesByType('order');
    if (!mounted) return;
    setState(() {
      _orderBanners = banners;
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(orderHistoryListProvider(widget.userId));
    await _loadOrderBanners();
    await ref.read(orderHistoryListProvider(widget.userId).future);
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(orderHistoryListProvider(widget.userId));

    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),
      appBar: AppBar(
        backgroundColor: Color(0x44FF1493),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const AppText(
          'My Orders',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      body: Column(
        children: [
          _buildTopPromo(),
          _buildSearchFilterRow(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ordersAsync.when(
                data: (orders) {
                  if (orders.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 140),
                        Center(child: AppText('No orders found')),
                      ],
                    );
                  }

                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      return _OrderHistoryTile(item: orders[index]);
                    },
                  );
                },
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 140),
                    Center(child: CircularProgressIndicator()),
                  ],
                ),
                error: (error, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 140),
                    Center(child: AppText('Failed to load orders: $error')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPromo() {
    if (_orderBanners.isNotEmpty) {
      return Container(
        color: Colors.white,
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: SizedBox(
          height: 112,
          child: PageView.builder(
            itemCount: _orderBanners.length,
            itemBuilder: (_, i) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedImage(
                  imageUrl: _orderBanners[i],
                  fit: BoxFit.cover,
                  height: 112,
                ),
              );
            },
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 112,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0F1E67),
                  Color(0xFF1B1464),
                  Color(0xFF2A1E7A),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        'Get ₹1,250 vouchers*',
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      SizedBox(height: 4),
                      AppText(
                        'Flipkart Axis Bank Credit Card',
                        color: Colors.white70,
                      ),
                      SizedBox(height: 4),
                      AppText(
                        'Apply now >',
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFCC00),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: AppText(
                      '5%\nCashback',
                      textAlign: TextAlign.center,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(Colors.black87),
              const SizedBox(width: 6),
              _dot(Colors.black26),
              const SizedBox(width: 6),
              _dot(Colors.black26),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 22,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildSearchFilterRow() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  Icon(Icons.search, color: Colors.grey),
                  SizedBox(width: 8),
                  AppText(
                    'Search your order here',
                    color: Colors.grey,
                    fontSize: 12,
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

class _OrderHistoryTile extends StatelessWidget {
  const _OrderHistoryTile({required this.item});

  final EcomOrderHistoryItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => OrderDetailsPage(item: item)));
      },
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _buildImage(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    item.normalizedStatus,
                    color: item.statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                  AppText(
                    "₹ ${item.totalAmount.toString()}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black54, size: 17),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final raw = item.imageUrl?.trim() ?? '';
    if (raw.isEmpty) return _placeholder();

    final image = raw.toLowerCase().startsWith('http')
        ? raw
        : raw.startsWith('//')
        ? 'https:$raw'
        : 'https://$raw';

    if (image.isEmpty || !image.startsWith('http')) return _placeholder();

    return CachedImage(
      imageUrl: image,
      width: 78,
      height: 78,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.circular(4),
      errorWidget: _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Icon(Icons.inventory_2_outlined, color: Colors.grey),
    );
  }
}
