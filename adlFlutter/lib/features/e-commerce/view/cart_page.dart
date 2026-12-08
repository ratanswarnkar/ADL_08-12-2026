// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import '../provider/cart_provider.dart';
// import '../../profile/providers/local_user_provider.dart';
//
// class CartPage extends ConsumerWidget {
//   const CartPage({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final localUser = ref.watch(localUserProvider);
//     final userId = localUser.value?.id ?? 0;
//     final cartAsync = ref.watch(cartProvider(userId));
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0x44FF1493),
//         title: const AppText('My Cart'),
//       ),
//       body: cartAsync.when(
//         data: (cart) {
//           if (cart == null || cart.items.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: const [
//                   AppText('Your cart is empty', fontSize: 18, fontWeight: FontWeight.bold),
//                   SizedBox(height: 8),
//                 ],
//               ),
//             );
//           }
//
//           return ListView.separated(
//             padding: const EdgeInsets.all(12),
//             itemCount: cart.items.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 12),
//             itemBuilder: (ctx, i) {
//               final it = cart.items[i];
//               return Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Row(
//                     children: [
//                       if (it.image != null && it.image!.isNotEmpty)
//                         Image.network(it.image!, width: 80, height: 80, fit: BoxFit.cover)
//                       else
//                         Container(width: 80, height: 80, color: Colors.grey.shade200),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             AppText(it.title, fontWeight: FontWeight.w700),
//                             const SizedBox(height: 6),
//                             AppText(it.price != null ? '₹${it.price!.toStringAsFixed(0)}' : '-', color: Colors.red),
//                             const SizedBox(height: 8),
//                             Row(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                                   decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade300)),
//                                   child: AppText('Qty: ${it.quantity}'),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 if (it.variantId != null) AppText('Variant: ${it.variantId}'),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (e, st) => Center(child: AppText('Failed to load cart: ${e.toString()}')),
//       ),
//     );
//   }
// }
