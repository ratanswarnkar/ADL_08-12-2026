// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/features/vip/service/level_theme.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
//
// class ExclusiveWidget extends StatefulWidget {
//   const ExclusiveWidget({super.key,});
//   // final LevelContentData content;
//   @override
//   State<ExclusiveWidget> createState() => _ExclusiveWidgetState();
// }
//
// class _ExclusiveWidgetState extends State<ExclusiveWidget> {
//   @override
//   Widget build(BuildContext context) {
//     final appBarColor = Color(0xfff5db95).withValues(alpha: .8);
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           padding: EdgeInsets.symmetric(
//             horizontal: AppSpacing.sm,
//             vertical: AppSpacing.sm,
//           ),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.white24),
//             shape: BoxShape.circle,
//             gradient: LinearGradient(
//               begin: AlignmentGeometry.topCenter,
//               end: AlignmentGeometry.bottomCenter,
//               colors: [
//                 Colors.orangeAccent.withValues(alpha: .1),
//                 CupertinoColors.black.withValues(alpha: .3),
//               ],
//             ),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               // Image.asset(
//               //   widget.content.img,
//               //   height: 50,
//               //   width: 50,
//               //   fit: BoxFit.cover,
//               // ),
//               // Container(
//               //   alignment: Alignment.center,
//               //   width: 100,
//               //   child: AppText(
//               //     widget.content.title,
//               //     style: TextStyles.viewAllBtn(
//               //       context,
//               //     ).copyWith(color: appBarColor),
//               //   ),
//               // ),
//             ],
//           ),
//         ),
//         // AppText(
//         //   widget.content.title,
//         //   style: TextStyles.viewAllBtn(
//         //     context,
//         //   ).copyWith(color: appBarColor),
//         // ),
//       ],
//     );
//   }
// }
