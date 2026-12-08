import 'package:flutter/material.dart';
import 'package:grandMastii/features/e-commerce/cart/view/payments_page.dart';
import 'package:grandMastii/features/e-commerce/model/address.dart';
import 'package:grandMastii/features/e-commerce/model/cart.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class OrderSummaryPage extends StatelessWidget {
  const OrderSummaryPage({
    super.key,
    required this.userId,
    required this.addressId,
    required this.items,
    required this.deliveryAddress,
    required this.subtotal,
  });

  final int userId;
  final int addressId;
  final List<CartItem> items;
  final EcomAddress deliveryAddress;
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final deliveryCharge = items.isEmpty ? 0.0 : 40.0;
    final taxAmount = subtotal * 0.05;
    final total = subtotal + deliveryCharge + taxAmount;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0x44FF1493),
        title: const AppText(
          'Order Summary',
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PaymentsPage(
                    userId: userId,
                    addressId: addressId,
                    orderTotal: total,
                    itemCount: items.length,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFCC00),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const AppText('Continue'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _AddressCard(address: deliveryAddress),
          const SizedBox(height: 10),
          _ItemsCard(items: items),
          const SizedBox(height: 10),
          _PriceCard(
            subtotal: subtotal,
            deliveryCharge: deliveryCharge,
            taxAmount: taxAmount,
            total: total,
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address});

  final EcomAddress address;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Deliver to',
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          const SizedBox(height: 8),
          AppText(address.name, fontWeight: FontWeight.w600),
          const SizedBox(height: 3),
          AppText(address.fullAddress, fontSize: 12, color: Colors.black87),
          const SizedBox(height: 3),
          AppText('Mobile: ${address.mobile}', fontSize: 12),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.items});

  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                const AppText(
                  'Items',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                const Spacer(),
                AppText('${items.length} item${items.length == 1 ? '' : 's'}'),
              ],
            ),
          ),
          const Divider(height: 1),
          ...items.map(
            (item) => ListTile(
              dense: true,
              title: AppText(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: AppText('Qty: ${item.quantity}', fontSize: 12),
              trailing: AppText(
                '₹${((item.price ?? 0) * item.quantity).toStringAsFixed(0)}',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.subtotal,
    required this.deliveryCharge,
    required this.taxAmount,
    required this.total,
  });

  final double subtotal;
  final double deliveryCharge;
  final double taxAmount;
  final double total;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {bool emphasized = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            AppText(label, fontSize: emphasized ? 14 : 13),
            const Spacer(),
            AppText(
              value,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
              fontSize: emphasized ? 15 : 13,
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          row('Subtotal', '₹${subtotal.toStringAsFixed(0)}'),
          row('Delivery charges', '₹${deliveryCharge.toStringAsFixed(0)}'),
          row('Taxes', '₹${taxAmount.toStringAsFixed(0)}'),
          const Divider(height: 20),
          row('Order total', '₹${total.toStringAsFixed(0)}', emphasized: true),
        ],
      ),
    );
  }
}
