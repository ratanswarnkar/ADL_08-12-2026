// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/features/seller/models/seller.dart';
// import 'package:grandMastii/features/seller/providers/seller_list_provider.dart';
// import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:grandMastii/shared/widgets/cached_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../chat/view/chat_detail_screen.dart';

// class SellerListScreen extends ConsumerWidget {
//   const SellerListScreen({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final sellerListAsync = ref.watch(sellerListWithRefreshProvider);

//     return Scaffold(
//       backgroundColor: AppColor.white,
//       appBar: AppBar(
//         backgroundColor: AppColor.white,
//         elevation: 0,
//         leading: AppBarBackButton(),
//         centerTitle: false,
//         title: AppText(
//           'Seller list',
//           style: TextStyles.heading4(
//             context,
//           ).copyWith(color: Colors.black, fontWeight: FontWeight.w600),
//         ),
//         actions: [
//           IconButton(
//             onPressed: () {
//               ref.invalidate(sellerListRefreshProvider);
//             },
//             icon: const Icon(Icons.refresh, color: Colors.black87),
//             tooltip: 'Refresh',
//           ),
//         ],
//       ),
//       body: sellerListAsync.when(
//         data: (sellers) => _SellerListContent(
//           sellers: sellers,
//           onRefresh: () async {
//             ref.invalidate(sellerListRefreshProvider);
//             await ref.read(sellerListWithRefreshProvider.future);
//           },
//         ),
//         loading: () =>
//             const Center(child: CircularProgressIndicator(strokeWidth: 2)),
//         error: (error, _) => Center(
//           child: Padding(
//             padding: EdgeInsets.all(AppSpacing.lg),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.error_outline,
//                   size: 48,
//                   color: Colors.grey.shade400,
//                 ),
//                 AppSpacing.sizedBoxMd,
//                 AppText(
//                   error.toString().replaceFirst('Exception: ', ''),
//                   style: TextStyles.body(
//                     context,
//                   ).copyWith(color: Colors.grey.shade600),
//                   textAlign: TextAlign.center,
//                 ),
//                 AppSpacing.sizedBoxMd,
//                 ElevatedButton(
//                   onPressed: () {
//                     ref.invalidate(sellerListRefreshProvider);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColor.primary,
//                     foregroundColor: AppColor.white,
//                   ),
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _SellerListContent extends StatelessWidget {
//   const _SellerListContent({required this.sellers, required this.onRefresh});

//   final List<Seller> sellers;
//   final Future<void> Function() onRefresh;

//   @override
//   Widget build(BuildContext context) {
//     if (sellers.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.store_mall_directory,
//               size: 64,
//               color: Colors.grey.shade300,
//             ),
//             AppSpacing.sizedBoxMd,
//             AppText(
//               'No sellers available',
//               style: TextStyles.heading4(
//                 context,
//               ).copyWith(color: Colors.grey.shade500),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: onRefresh,
//       child: ListView.builder(
//         padding: EdgeInsets.only(
//           left: AppSpacing.md,
//           right: AppSpacing.md,
//           top: AppSpacing.sm,
//           bottom: AppSpacing.bottomPad(context),
//         ),
//         itemCount: sellers.length,
//         itemBuilder: (context, index) {
//           return _SellerListItem(seller: sellers[index]);
//         },
//       ),
//     );
//   }
// }

// class _SellerListItem extends StatelessWidget {
//   const _SellerListItem({required this.seller});

//   final Seller seller;

//   @override
//   Widget build(BuildContext context) {
//     final paymentMethods = seller.paymentMethods
//         .where((method) => method.trim().isNotEmpty)
//         .toList();

//     return Container(
//       margin: EdgeInsets.only(bottom: AppSpacing.md),
//       padding: EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: const Color(0xffebedf0)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               CachedCircleAvatar(
//                 imageUrl: seller.avatarUrl,
//                 radius: 24,
//                 backgroundColor: const Color(0xfff4f4f4),
//               ),
//               AppSpacing.sizedBoxMd,
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     AppText(
//                       seller.name,
//                       style: TextStyles.heading4(context).copyWith(
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     SizedBox(height: AppSpacing.xs),
//                     Wrap(
//                       spacing: AppSpacing.xs,
//                       runSpacing: AppSpacing.xs,
//                       children: [
//                         _InfoChip(
//                           text: 'ID ${seller.displayId}',
//                           background: const Color(0xfff0f2f5),
//                           textColor: const Color(0xff7b818a),
//                         ),
//                         ...paymentMethods.map(
//                           (method) => _InfoChip(
//                             text: method,
//                             background: const Color(0xffdaf3ff),
//                             textColor: const Color(0xff3a97c9),
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (seller.mobile.isNotEmpty || seller.email.isNotEmpty)
//                       Padding(
//                         padding: EdgeInsets.only(top: AppSpacing.xs),
//                         child: AppText(
//                           seller.mobile.isNotEmpty
//                               ? seller.mobile
//                               : seller.email,
//                           style: TextStyles.caption(
//                             context,
//                           ).copyWith(color: Colors.grey.shade500),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                   ],
//                 ),
//               ),

//               IconButton(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ChatDetailScreen(
//                         contactName: seller.name,
//                         otherUserId: seller.id,
//                         conversationId: seller.id.toString(),
//                       ),
//                     ),
//                   );
//                 },
//                 icon: Icon(
//                   Icons.chat_bubble_outline_rounded,
//                   color: AppColor.primary,
//                   size: 22,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: AppSpacing.sm),
//           // ... rest of the code remains the same ...
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                 decoration: BoxDecoration(
//                   color: const Color(0xff1b86e3),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.workspace_premium,
//                       size: 14,
//                       color: Colors.amber,
//                     ),
//                     const SizedBox(width: 4),
//                     AppText(
//                       'LV.4',
//                       style: TextStyles.caption(context).copyWith(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(width: AppSpacing.sm),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                 decoration: BoxDecoration(
//                   color: _statusColor().withValues(alpha: 0.12),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: AppText(
//                   seller.requestStatus.toUpperCase(),
//                   style: TextStyles.caption(context).copyWith(
//                     color: _statusColor(),
//                     fontWeight: FontWeight.w700,
//                     fontSize: 10,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: AppSpacing.sm),
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.symmetric(
//               horizontal: AppSpacing.sm,
//               vertical: AppSpacing.sm,
//             ),
//             decoration: BoxDecoration(
//               color: const Color(0xfff7f7f8),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: AppText(
//               'Number of successful orders in last 30 days: ${seller.successfulOrdersLast30Days}',
//               style: TextStyles.body(context).copyWith(
//                 color: const Color(0xff555b66),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _statusColor() {
//     if (seller.requestStatus.toLowerCase() == 'approved') {
//       return Colors.green.shade700;
//     }
//     if (seller.requestStatus.toLowerCase() == 'pending') {
//       return Colors.orange.shade700;
//     }
//     return Colors.red.shade700;
//   }
// }

// class _InfoChip extends StatelessWidget {
//   const _InfoChip({
//     required this.text,
//     required this.background,
//     required this.textColor,
//   });

//   final String text;
//   final Color background;
//   final Color textColor;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//       decoration: BoxDecoration(
//         color: background,
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: AppText(
//         text,
//         style: TextStyles.caption(
//           context,
//         ).copyWith(color: textColor, fontWeight: FontWeight.w600, fontSize: 10),
//       ),
//     );
//   }
// }


import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/seller/models/seller.dart';
import 'package:grandMastii/features/seller/providers/seller_list_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class SellerListScreen extends ConsumerWidget {
  const SellerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellerListAsync = ref.watch(sellerListWithRefreshProvider);

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppBar(
        backgroundColor: AppColor.white,
        elevation: 0,
        leading: AppBarBackButton(),
        centerTitle: false,
        title: AppText(
          'Seller list',
          style: TextStyles.heading4(
            context,
          ).copyWith(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ref.invalidate(sellerListRefreshProvider);
            },
            icon: const Icon(Icons.refresh, color: Colors.black87),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: sellerListAsync.when(
        data: (sellers) => _SellerListContent(
          sellers: sellers,
          onRefresh: () async {
            ref.invalidate(sellerListRefreshProvider);
            await ref.read(sellerListWithRefreshProvider.future);
          },
        ),
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                AppSpacing.sizedBoxMd,
                AppText(
                  error.toString().replaceFirst('Exception: ', ''),
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                AppSpacing.sizedBoxMd,
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(sellerListRefreshProvider);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
                    foregroundColor: AppColor.white,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SellerListContent extends StatelessWidget {
  const _SellerListContent({required this.sellers, required this.onRefresh});

  final List<Seller> sellers;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (sellers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store_mall_directory,
              size: 64,
              color: Colors.grey.shade300,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'No sellers available',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.sm,
          bottom: AppSpacing.bottomPad(context),
        ),
        itemCount: sellers.length,
        itemBuilder: (context, index) {
          return _SellerListItem(seller: sellers[index]);
        },
      ),
    );
  }
}

class _SellerListItem extends StatelessWidget {
  const _SellerListItem({required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final paymentMethods = seller.paymentMethods
        .where((method) => method.trim().isNotEmpty)
        .toList();

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xffebedf0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CachedCircleAvatar(
                imageUrl: seller.avatarUrl,
                radius: 24,
                backgroundColor: const Color(0xfff4f4f4),
              ),
              AppSpacing.sizedBoxMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      seller.name,
                      style: TextStyles.heading4(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _InfoChip(
                          text: 'ID ${seller.displayId}',
                          background: const Color(0xfff0f2f5),
                          textColor: const Color(0xff7b818a),
                        ),
                        ...paymentMethods.map(
                          (method) => _InfoChip(
                            text: method,
                            background: const Color(0xffdaf3ff),
                            textColor: const Color(0xff3a97c9),
                          ),
                        ),
                      ],
                    ),
                    if (seller.mobile.isNotEmpty || seller.email.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xs),
                        child: AppText(
                          seller.mobile.isNotEmpty
                              ? seller.mobile
                              : seller.email,
                          style: TextStyles.caption(
                            context,
                          ).copyWith(color: Colors.grey.shade500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () => _openWhatsAppChat(context),
                tooltip: 'WhatsApp',
                icon: Image.network(
                  Graphics.whatsappNetworkImage,
                  width: 24,
                  height: 24,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.chat_rounded,
                    color: Color(0xFF25D366),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              //   decoration: BoxDecoration(
              //     color: const Color(0xff1b86e3),
              //     borderRadius: BorderRadius.circular(16),
              //   ),
              //   child: Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       const Icon(
              //         Icons.workspace_premium,
              //         size: 14,
              //         color: Colors.amber,
              //       ),
              //       const SizedBox(width: 4),
              //       AppText(
              //         'LV.4',
              //         style: TextStyles.caption(context).copyWith(
              //           color: Colors.white,
              //           fontWeight: FontWeight.w700,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              
              SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor().withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AppText(
                  seller.requestStatus.toUpperCase(),
                  style: TextStyles.caption(context).copyWith(
                    color: _statusColor(),
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: const Color(0xfff7f7f8),
              borderRadius: BorderRadius.circular(6),
            ),
            child: AppText(
              'Number of successful orders in last 30 days: ${seller.successfulOrdersLast30Days}',
              style: TextStyles.body(context).copyWith(
                color: const Color(0xff555b66),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor() {
    if (seller.requestStatus.toLowerCase() == 'approved') {
      return Colors.green.shade700;
    }
    if (seller.requestStatus.toLowerCase() == 'pending') {
      return Colors.orange.shade700;
    }
    return Colors.red.shade700;
  }

  Future<void> _openWhatsAppChat(BuildContext context) async {
    final phone = seller.mobile.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp number not available')),
      );
      return;
    }
    print('phone: $phone');
    final uri = Uri.parse('https://wa.me/+91$phone');
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open WhatsApp')),
      );
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.text,
    required this.background,
    required this.textColor,
  });

  final String text;
  final Color background;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: AppText(
        text,
        style: TextStyles.caption(
          context,
        ).copyWith(color: textColor, fontWeight: FontWeight.w600, fontSize: 10),
      ),
    );
  }
}