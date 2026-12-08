// import 'dart:ui';
//
// import 'package:grandMastii/core/utils/app_sizing.dart';
// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/generated/assets.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// class PkModeDialog extends StatelessWidget {
//   PkModeDialog({super.key});
//   final lightYellow = Color(0xfff5db95);
//   @override
//   Widget build(BuildContext context) {
//     return BackdropFilter(
//       filter: ImageFilter.blur(sigmaY: 3, sigmaX: 3),
//       child: Container(
//         alignment: Alignment.center,
//         color: Colors.black.withValues(alpha: .2),
//         child: Container(
//           alignment: Alignment.center,
//           height: ScreenSize.height / 2,
//           width: ScreenSize.width,
//           margin: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
//           padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
//           decoration: BoxDecoration(
//             image: DecorationImage(image: AssetImage(Assets.voicePartyPkImage)),
//           ),
//           child: Stack(clipBehavior: Clip.none,
//             alignment: AlignmentGeometry.topRight,
//             children: [
//               Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       userProfile(context),
//                       AppText('Tie'),
//                       userProfile(context),
//                     ],
//                   ),
//                 ],
//               ),
//               Positioned(
//                 right: -20,
//                 child: IconButton(
//                   onPressed:context.pop,
//                   icon: Icon(Icons.cancel_outlined, color: lightYellow),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget userProfile(BuildContext context) {
//     final avtarSize = AspectSize.scale(context, 30);
//     return SizedBox(
//       width: avtarSize * 3,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           CircleAvatar(radius: avtarSize, backgroundColor: Colors.red),
//           AppSpacing.sizedBoxXs,
//           AppText(
//             'Ashutosh Tripathi',
//             maxLines: 1,
//             fontSize: AspectSize.scale(context, 10),
//             color: Colors.white,
//             overflow: TextOverflow.ellipsis,
//           ),
//           AppText(
//             'ID: 499300',
//             maxLines: 1,
//             fontSize: AspectSize.scale(context, 10),
//             color: Colors.white,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
// }
