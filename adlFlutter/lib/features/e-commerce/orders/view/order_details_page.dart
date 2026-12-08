import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/model/order_details.dart';
import 'package:grandMastii/features/e-commerce/model/order_history.dart';
import 'package:grandMastii/features/e-commerce/orders/view/rating_review_bottom_sheet.dart';
import 'package:grandMastii/features/e-commerce/provider/order_details_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

class _SubmittedReview {
  final int rating;
  final String review;

  const _SubmittedReview({required this.rating, required this.review});
}

class OrderDetailsPage extends ConsumerStatefulWidget {
  const OrderDetailsPage({super.key, required this.item});

  final EcomOrderHistoryItem item;

  @override
  ConsumerState<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends ConsumerState<OrderDetailsPage> {
  static final Map<String, _SubmittedReview> _submittedReviews =
      <String, _SubmittedReview>{};

  String _reviewKeyForItem(EcomOrderDetailsItem item) =>
      '${widget.item.id}_${item.id}_${item.productId}';

  Future<void> _refreshOrderDetails(int userId) async {
    if (userId <= 0) return;
    final req = OrderDetailsRequest(orderId: widget.item.id, userId: userId);
    ref.invalidate(orderDetailsProvider(req));
    await ref.read(orderDetailsProvider(req).future);
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(localUserProvider).value?.id ?? 0;
    final orderDetailsAsync = userId > 0
        ? ref.watch(
            orderDetailsProvider(
              OrderDetailsRequest(orderId: widget.item.id, userId: userId),
            ),
          )
        : const AsyncValue<EcomOrderDetails>.loading();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0x44FF1493),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const AppText(
          'Order Details',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                side: BorderSide(color: Colors.grey.shade300),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const AppText(
                'Help',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.reply_outlined)),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: orderDetailsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppText('Unable to load order details', fontSize: 14),
                const SizedBox(height: 8),
                AppText(error.toString(), fontSize: 11, color: Colors.black45),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ref.invalidate(
                    orderDetailsProvider(
                      OrderDetailsRequest(
                        orderId: widget.item.id,
                        userId: userId,
                      ),
                    ),
                  ),
                  child: const AppText('Retry', fontSize: 12),
                ),
              ],
            ),
          ),
          data: (details) {
            final displayItem = _resolveDisplayItem(details);
            final amount = _resolveAmountText(details);
            final orderId = details.orderNumber?.trim().isNotEmpty == true
                ? details.orderNumber!.trim()
                : 'OD${details.orderId.toString().padLeft(14, '0')}';

            return RefreshIndicator(
              onRefresh: () => _refreshOrderDetails(userId),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  _buildProductHeader(displayItem),
                  const SizedBox(height: 14),
                  _buildPayOnlineCard(amount, details.paymentMethod),
                  const SizedBox(height: 16),
                  _buildOrderNumberRow(orderId, context),
                  const SizedBox(height: 8),
                  _buildShipmentCard(details),
                  const SizedBox(height: 16),
                  _buildRateReviewCard(context, displayItem),
                  const SizedBox(height: 18),
                  const AppText(
                    'Delivery details',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: 10),
                  _buildDeliveryUpdatedBanner(),
                  const SizedBox(height: 10),
                  _buildDeliveryInfoCard(details.address),
                  const SizedBox(height: 16),
                  const AppText(
                    'Price details',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: 10),
                  _buildPriceDetailsCard(
                    amount,
                    displayItem.quantity,
                    displayItem.total,
                    details.paymentMethod,
                  ),
                  const SizedBox(height: 10),
                  _buildOffersCard(),
                  const SizedBox(height: 16),
                  const AppText(
                    'Order ID',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: 4),
                  _buildOrderIdWithCopy(orderId, context),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: const BorderSide(color: Color(0xFF2874F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const AppText(
                      'Shop more from ADL Voice Chat',
                      color: Color(0xFF2874F0),
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Rate & Review card ─────────────────────────────────────────────────────
  Widget _buildRateReviewCard(BuildContext context, EcomOrderDetailsItem item) {
    final reviewKey = _reviewKeyForItem(item);
    final submitted = _submittedReviews[reviewKey];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Rate & Review Product',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 10),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: submitted != null
              ? null
              : () => _openReviewSheet(context, item, reviewKey),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: submitted == null
                ? Row(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          5,
                          (i) => Icon(
                            Icons.star_border_rounded,
                            size: 26,
                            color: Colors.amber.shade400,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: AppText(
                          'Tap to rate & write a review',
                          fontSize: 13,
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (index) => Icon(
                              index < submitted.rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 24,
                              color: Colors.amber.shade500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppText(
                            '${submitted.rating}/5',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ],
                      ),
                      if (submitted.review.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        AppText(
                          submitted.review,
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ],
                      const SizedBox(height: 8),
                      const AppText(
                        'You have already submitted your review.',
                        fontSize: 12,
                        color: Colors.green,
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ── Product header ─────────────────────────────────────────────────────────
  Widget _buildProductHeader(EcomOrderDetailsItem item) {
    return Row(
      children: [
        _productImage(84, item.image),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                item.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                fontSize: 16,
                color: Colors.black87,
              ),
              if (item.attributeSummary.isNotEmpty) ...[
                const SizedBox(height: 4),
                AppText(
                  item.attributeSummary,
                  fontSize: 12,
                  color: Colors.black45,
                ),
              ],
              const SizedBox(height: 4),
              AppText(
                'Qty: ${item.quantity}  ·  ₹${item.price.toStringAsFixed(0)} each',
                fontSize: 12,
                color: Colors.black45,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPayOnlineCard(String amount, String? paymentMethod) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Expanded(
            child: AppText(
              'Pay online for a smooth doorstep experience',
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF41A5E5), width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            ),
            child: AppText(
              (paymentMethod ?? '').toUpperCase() == 'COD'
                  ? 'Pay on delivery'
                  : 'Pay $amount',
              color: const Color(0xFF2563EB),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderNumberRow(String orderId, BuildContext context) {
    return Row(
      children: [
        AppText('Order #$orderId', color: Colors.black45, fontSize: 14),
        const SizedBox(width: 8),
        InkWell(
          onTap: () => _copyText(context, orderId),
          child: const Icon(Icons.copy, size: 16, color: Color(0xFF2874F0)),
        ),
      ],
    );
  }

  Widget _buildShipmentCard(EcomOrderDetails details) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF2D79D0), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppText(
                details.normalizedStatus,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(details.normalizedStatus),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppText(
                  details.normalizedStatus,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppText(
            details.createdAt != null
                ? 'Ordered on ${_formatDate(details.createdAt!)}'
                : 'Order placed',
            fontSize: 12,
            color: Colors.black87,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stepDot(true),
              _stepLine(
                details.normalizedStatus == 'Shipped' ||
                    details.normalizedStatus == 'Delivered',
              ),
              _stepDot(
                details.normalizedStatus == 'Shipped' ||
                    details.normalizedStatus == 'Delivered',
              ),
              _stepLine(details.normalizedStatus == 'Delivered'),
              _stepDot(details.normalizedStatus == 'Delivered'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Expanded(
                child: AppText(
                  'Order\nPlaced',
                  color: Colors.black54,
                  fontSize: 10,
                ),
              ),
              Expanded(
                child: AppText('Shipped', color: Colors.black54, fontSize: 10),
              ),
              Expanded(
                child: AppText(
                  'Delivered',
                  color: Colors.black54,
                  fontSize: 10,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Center(
            child: AppText(
              'See all updates',
              color: Color(0xFF2464CC),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'You might be also interested in',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, index) {
              return Container(
                width: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Center(
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.black26,
                    size: 36,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryUpdatedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F3E8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, color: Color(0xFF278A48), size: 15),
          SizedBox(width: 10),
          Expanded(
            child: AppText(
              'Order confirmed. Your item will be delivered soon.',
              color: Color(0xFF278A48),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfoCard(EcomOrderDetailsAddress? address) {
    final displayAddress = (address?.fullAddress ?? '').trim();
    final displayName = (address?.name ?? '').trim();
    final displayMobile = (address?.mobile ?? '').trim();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.apartment_outlined, size: 20),
            title: const AppText(
              'Delivery Address',
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
            subtitle: AppText(
              displayAddress.isNotEmpty
                  ? displayAddress
                  : 'Address not available',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              fontSize: 12,
            ),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () {},
          ),
          if (displayName.isNotEmpty || displayMobile.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.person_outline, size: 20),
              title: AppText(
                [
                  displayName,
                  displayMobile,
                ].where((v) => v.isNotEmpty).join('  '),
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceDetailsCard(
    String amount,
    int quantity,
    double itemTotal,
    String? paymentMethod,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          _priceRow(
            'Item price (×$quantity)',
            '₹${itemTotal.toStringAsFixed(0)}',
          ),
          _priceRow(
            'Delivery charges',
            '₹0',
            rightColor: const Color(0xFF278A48),
          ),
          const Divider(height: 24),
          _priceRow('Total amount', amount, bold: true),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                AppText('Paid By', fontSize: 14),
                Spacer(),
                Icon(Icons.currency_rupee, size: 16),
                SizedBox(width: 6),
                AppText(
                  (paymentMethod ?? '').toUpperCase() == 'COD'
                      ? 'Cash On Delivery'
                      : (paymentMethod?.trim().isNotEmpty == true
                            ? paymentMethod!
                            : 'N/A'),
                  fontSize: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOffersCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Row(
        children: [
          Icon(Icons.emoji_events_outlined, size: 20),
          SizedBox(width: 10),
          Expanded(child: AppText('Offers earned', fontSize: 16)),
          Icon(Icons.keyboard_arrow_down, size: 20),
        ],
      ),
    );
  }

  Widget _buildOrderIdWithCopy(String orderId, BuildContext context) {
    return Row(
      children: [
        AppText(orderId, color: Colors.black45, fontSize: 12),
        const SizedBox(width: 8),
        InkWell(
          onTap: () => _copyText(context, orderId),
          child: const Icon(Icons.copy, size: 16, color: Color(0xFF2874F0)),
        ),
      ],
    );
  }

  // ── helpers ────────────────────────────────────────────────────────────────

  Widget _priceRow(
    String label,
    String value, {
    bool bold = false,
    bool strike = false,
    Color? rightColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          AppText(
            label,
            fontSize: 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
          const Spacer(),
          AppText(
            value,
            fontSize: 13,
            color: rightColor,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            style: strike
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _productImage(double size, String? imageUrl) {
    final raw = imageUrl?.trim() ?? '';
    if (raw.isEmpty) return _placeholderImage(size);

    final image = raw.toLowerCase().startsWith('http')
        ? raw
        : raw.startsWith('//')
        ? 'https:$raw'
        : 'https://$raw';

    if (!image.startsWith('http')) return _placeholderImage(size);

    return CachedImage(
      imageUrl: image,
      width: size,
      height: size,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.circular(8),
      errorWidget: _placeholderImage(size),
    );
  }

  Widget _placeholderImage(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.inventory_2_outlined, color: Colors.grey),
    );
  }

  Widget _stepDot(bool done) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: done ? const Color(0xFF11A74B) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: done ? const Color(0xFF11A74B) : Colors.black38,
          width: 2,
        ),
      ),
      child: done
          ? const Icon(Icons.check, color: Colors.white, size: 18)
          : null,
    );
  }

  Widget _stepLine(bool done) {
    return Expanded(
      child: Container(
        height: 4,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: done ? const Color(0xFF11A74B) : Colors.black12,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  Color _statusColor(String normalizedStatus) {
    final text = normalizedStatus.toLowerCase();
    if (text.contains('deliver')) return const Color(0xFF1E8E3E);
    if (text.contains('shipped')) return const Color(0xFF2874F0);
    if (text.contains('cancel')) return Colors.red;
    return Colors.black87;
  }

  String _resolveAmountText(EcomOrderDetails details) {
    return '₹${details.totalAmount.toStringAsFixed(0)}';
  }

  EcomOrderDetailsItem _resolveDisplayItem(EcomOrderDetails details) {
    if (details.items.isEmpty) {
      return EcomOrderDetailsItem(
        id: widget.item.itemId,
        orderId: widget.item.id,
        productId: widget.item.productId,
        productVariantId: widget.item.variantId,
        productName: widget.item.title,
        price: widget.item.unitPrice,
        quantity: widget.item.quantity,
        total: widget.item.itemTotal,
        createdAt: widget.item.itemCreatedAt,
        variantId: widget.item.variantId,
        image: widget.item.imageUrl,
        attributes: widget.item.attributes,
      );
    }

    for (final item in details.items) {
      if (item.id == widget.item.itemId) return item;
    }

    for (final item in details.items) {
      if (item.productId == widget.item.productId) return item;
    }

    return details.items.first;
  }

  Future<void> _openReviewSheet(
    BuildContext context,
    EcomOrderDetailsItem item,
    String reviewKey,
  ) async {
    final userId = ref.read(localUserProvider).value?.id ?? 0;
    if (userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Please login to submit a review', fontSize: 12),
        ),
      );
      return;
    }

    final result = await RatingReviewBottomSheet.show(
      context,
      productId: item.productId,
      userId: userId,
      productName: item.productName,
    );

    if (!mounted || result == null) return;

    setState(() {
      _submittedReviews[reviewKey] = _SubmittedReview(
        rating: result.rating,
        review: result.review,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText('Review submitted successfully', fontSize: 12),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _copyText(BuildContext context, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: AppText('Copied to clipboard', fontSize: 10)),
    );
  }
}
