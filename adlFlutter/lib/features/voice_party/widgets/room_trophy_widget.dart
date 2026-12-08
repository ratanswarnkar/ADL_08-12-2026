// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:grandMastii/shared/widgets/cached_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// /// Widget showing top 20 gift givers in the room in last 24 hours
// class RoomTrophyWidget extends ConsumerWidget {
//   const RoomTrophyWidget({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // TODO: Connect to backend API to get top 20 gift givers
//     // For now, showing placeholder UI
//     final topGiftGivers = <Map<String, dynamic>>[]; // Placeholder
//
//     return GestureDetector(
//       onTap: () {
//         _showTrophyList(context, topGiftGivers);
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(
//           horizontal: AppSpacing.sm,
//           vertical: AppSpacing.xs,
//         ),
//         decoration: BoxDecoration(
//           color: Colors.black.withValues(alpha: 0.6),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: AppColor.primary.withValues(alpha: 0.5),
//             width: 1,
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.emoji_events,
//               color: Colors.amber,
//               size: 20,
//             ),
//             AppSpacing.sizedBoxXs,
//             AppText(
//               'Top 20',
//               style: TextStyles.caption2(context).copyWith(
//                 color: AppColor.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showTrophyList(BuildContext context, List<Map<String, dynamic>> giftGivers) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (context) => Container(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.7,
//         ),
//         decoration: BoxDecoration(
//           color: AppColor.bottomNavDarkBg,
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(AppSpacing.md),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   AppText(
//                     'Top 20 Gift Givers (24h)',
//                     style: TextStyles.heading4(context).copyWith(
//                       color: AppColor.white,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () => Navigator.pop(context),
//                     icon: Icon(Icons.close, color: AppColor.white),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: giftGivers.isEmpty
//                   ? Center(
//                       child: AppText(
//                         'No gifts sent yet',
//                         style: TextStyles.body(context).copyWith(
//                           color: AppColor.white.withValues(alpha: 0.7),
//                         ),
//                       ),
//                     )
//                   : ListView.builder(
//                       itemCount: giftGivers.length,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: AppSpacing.md,
//                       ),
//                       itemBuilder: (context, index) {
//                         final giver = giftGivers[index];
//                         return _buildGiftGiverItem(context, giver, index + 1);
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildGiftGiverItem(
//     BuildContext context,
//     Map<String, dynamic> giver,
//     int rank,
//   ) {
//     final name = giver['name'] as String? ?? 'Unknown';
//     final avatarUrl = giver['avatar_url'] as String? ?? '';
//     final giftCount = giver['gift_count'] as int? ?? 0;
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: AppSpacing.sm),
//       padding: const EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(
//         color: Colors.black.withValues(alpha: 0.3),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Row(
//         children: [
//           // Rank badge
//           Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               color: rank <= 3
//                   ? AppColor.primary
//                   : Colors.grey.withValues(alpha: 0.5),
//               shape: BoxShape.circle,
//             ),
//             child: Center(
//               child: AppText(
//                 '#$rank',
//                 style: TextStyles.caption2(context).copyWith(
//                   color: AppColor.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//           AppSpacing.sizedBoxMd,
//           // Avatar
//           CachedCircleAvatar(
//             imageUrl: avatarUrl,
//             radius: 20,
//           ),
//           AppSpacing.sizedBoxMd,
//           // Name and gift count
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 AppText(
//                   name,
//                   style: TextStyles.body(context).copyWith(
//                     color: AppColor.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 AppText(
//                   '$giftCount gifts',
//                   style: TextStyles.caption2(context).copyWith(
//                     color: AppColor.white.withValues(alpha: 0.7),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
