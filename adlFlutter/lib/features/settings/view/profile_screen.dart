// // import 'package:grandMastii/core/routes/route_name.dart';
// // import 'package:grandMastii/core/utils/app_sizing.dart';
// // import 'package:grandMastii/core/utils/app_spacing.dart';
// // import 'package:grandMastii/core/utils/app_text_styles.dart';
// // import 'package:grandMastii/core/utils/assets_const.dart';
// // import 'package:grandMastii/core/utils/color_const.dart';
// // import 'package:grandMastii/shared/widgets/app_text.dart';
// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:go_router/go_router.dart';
// //
// // class ProfileScreen extends StatefulWidget {
// //   const ProfileScreen({super.key});
// //
// //   @override
// //   State<ProfileScreen> createState() => _ProfileScreenState();
// // }
// //
// // class _ProfileScreenState extends State<ProfileScreen>
// //     with SingleTickerProviderStateMixin {
// //   late ScrollController sheetController;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     sheetController = ScrollController(
// //       initialScrollOffset: .5,
// //       keepScrollOffset: true,
// //     );
// //   }
// //
// //   @override
// //   void dispose() {
// //     sheetController.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final lightBlueColor = Color.fromRGBO(202, 204, 253, 1);
// //     return Scaffold(
// //       backgroundColor: lightBlueColor,
// //
// //       appBar: AppBar(
// //         backgroundColor: lightBlueColor,
// //         toolbarHeight: 0,
// //         bottom: PreferredSize(
// //           preferredSize: Size.fromHeight(kToolbarHeight * 1.1),
// //           child: Container(
// //             padding: EdgeInsetsGeometry.only(
// //               bottom: AppSpacing.sm,
// //               left: AppSpacing.md,
// //               right: AppSpacing.sm,
// //             ),
// //             child: Row(
// //               children: [
// //                 appBarIcon(context, Graphics.diamondIcon, 7),
// //                 AppSpacing.sizedBoxLg,
// //                 appBarIcon(context, Graphics.goldCoinIcon, 5),
// //                 Spacer(),
// //                 IconButton(
// //                   onPressed: () {
// //                     context.push(RoutePath.settingScreen);
// //                   },
// //                   icon: Icon(
// //                     CupertinoIcons.settings_solid,
// //                     size: AppFontSize.scale(context, 25),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //       body: Container(
// //         height: ScreenSize.height,
// //         width: ScreenSize.width,
// //         child: Stack(
// //           alignment: AlignmentGeometry.topCenter,
// //           children: [
// //             Container(
// //               alignment: Alignment.topRight,
// //               height: ScreenSize.height / 2,
// //               decoration: BoxDecoration(color: lightBlueColor),
// //               child: Stack(
// //                 children: [
// //                   Positioned(
// //                     top: 10,
// //                     right: ScreenSize.width / 5,
// //                     child: Image.asset(Graphics.maleIcon, scale: 1.5),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             Positioned(
// //               bottom: 0,
// //               child: Stack(
// //                 clipBehavior: Clip.none,
// //                 alignment: AlignmentGeometry.topCenter,
// //                 children: [
// //                   Container(
// //                     height: ScreenSize.height / 1.8,
// //                     width: ScreenSize.width,
// //                     decoration: BoxDecoration(color: AppColor.white),
// //                     child: ListView(
// //                       controller: sheetController,
// //                       children: [
// //                         Container(
// //                           height: ScreenSize.height,
// //                           width: ScreenSize.width,
// //                           decoration: BoxDecoration(
// //                             borderRadius: BorderRadius.vertical(
// //                               top: Radius.circular(30),
// //                             ),
// //                             color: Colors.red,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   Positioned(
// //                     bottom: ScreenSize.height / 2.05,
// //                     child: Container(
// //                       height: ScreenSize.height / 6,
// //                       width: ScreenSize.width / 1.1,
// //                       decoration: BoxDecoration(
// //                         color: AppColor.white,
// //                         borderRadius: BorderRadius.circular(15),
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget menuItem(String title) {
// //     return Column(
// //       children: [
// //         Container(
// //           height: 50,
// //           width: 50,
// //           decoration: BoxDecoration(
// //             color: Color(0xffECEBFF),
// //             borderRadius: BorderRadius.circular(12),
// //           ),
// //         ),
// //         SizedBox(height: 6),
// //         Text(title),
// //       ],
// //     );
// //   }
// //
// //   Widget appBarIcon(BuildContext context, String leadingIcon, double lSize) {
// //     return Container(
// //       padding: EdgeInsetsGeometry.only(
// //         left: AppSpacing.sm,
// //         right: 2,
// //         top: 2,
// //         bottom: 2,
// //       ),
// //       decoration: BoxDecoration(
// //         color: AppColor.white,
// //         borderRadius: BorderRadius.circular(30),
// //       ),
// //       child: Row(
// //         children: [
// //           Image.asset(leadingIcon, scale: lSize),
// //           AppSpacing.sizedBoxSm,
// //           AppText('1', style: TextStyles.viewAllBtn(context)),
// //           AppSpacing.sizedBoxSm,
// //           Icon(
// //             Icons.add_circle,
// //             color: AppColor.primary,
// //             size: AppFontSize.scale(context, 22),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
//
// import 'package:grandMastii/core/routes/route_name.dart';
// import 'package:grandMastii/core/utils/app_sizing.dart';
// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/core/utils/assets_const.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen>
//     with SingleTickerProviderStateMixin {
//   @override
//   Widget build(BuildContext context) {
//     final lightBlueColor = const Color.fromRGBO(202, 204, 253, 1);
//
//     return Scaffold(
//       backgroundColor: lightBlueColor,
//
//       appBar: AppBar(
//         backgroundColor: lightBlueColor,
//         toolbarHeight: 0,
//         bottom: PreferredSize(
//           preferredSize: Size.fromHeight(kToolbarHeight * 1.1),
//           child: Container(
//             padding: EdgeInsets.only(
//               bottom: AppSpacing.sm,
//               left: AppSpacing.md,
//               right: AppSpacing.sm,
//             ),
//             child: Row(
//               children: [
//                 appBarIcon(context, Graphics.diamondIcon, 7, onTap: (){
//                   context.push(RoutePath.diamondGoldScreen);
//                 }),
//                 AppSpacing.sizedBoxLg,
//                 appBarIcon(context, Graphics.goldCoinIcon, 5,onTap: (){
//                   context.push(RoutePath.diamondGoldScreen);
//                 }),
//                 Spacer(),
//                 IconButton(
//                   onPressed: () {
//                     context.push(RoutePath.settingScreen);
//                   },
//                   icon: Icon(
//                     CupertinoIcons.settings_solid,
//                     size: AppFontSize.scale(context, 25),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//
//       body: Stack(
//         children: [
//           // UPPER HALF BG
//           Container(
//             alignment: Alignment.topRight,
//             height: ScreenSize.height / 2,
//             decoration: BoxDecoration(color: lightBlueColor),
//             child: Stack(
//               children: [
//                 Positioned(
//                   top: 10,
//                   right: ScreenSize.width / 5,
//                   child: Image.asset(Graphics.maleIcon, scale: 1.5),
//                 ),
//               ],
//             ),
//           ),
//
//           // ⭐ DRAGGABLE SCROLLABLE BOTTOM SHEET ⭐
//           DraggableScrollableSheet(
//             initialChildSize: 0.40,
//             minChildSize: 0.40,
//             maxChildSize: 1.0,
//             snap: true,
//             snapSizes: const [0.40, 1.0],
//             builder: (context, controller) {
//               return Stack(
//                 clipBehavior: Clip.none,
//                 children: [
//                   // Main Sheet Body
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.vertical(
//                         top: Radius.circular(30),
//                       ),
//                     ),
//                     child: ListView(
//                       primary: false,
//                       controller: controller,
//                       padding: EdgeInsets.only(
//                         top: 95,
//                         bottom: AppSpacing.bottomPad(context),
//                       ),
//                       children: [
//                         // Profile Stats Section
//                         Padding(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.md,
//                             vertical: AppSpacing.lg,
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               _buildStatItem('Matches', '12'),
//                               _buildStatItem('Likes', '45'),
//                               _buildStatItem('Visits', '128'),
//                             ],
//                           ),
//                         ),
//
//                         // Menu Items Grid
//                         Padding(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.md,
//                           ),
//                           child: GridView.count(
//                             shrinkWrap: true,
//                             primary: false,
//                             physics: NeverScrollableScrollPhysics(),
//                             crossAxisCount: 4,
//                             crossAxisSpacing: AppSpacing.md,
//                             mainAxisSpacing: AppSpacing.md,
//                             children: [
//                               menuItem('Photos'),
//                               menuItem('Videos'),
//                               menuItem('Voice'),
//                               menuItem('Gifts'),
//                               menuItem('Friends'),
//                               menuItem('Groups'),
//                               menuItem('Events'),
//                               menuItem('More'),
//                             ],
//                           ),
//                         ),
//
//                         SizedBox(height: AppSpacing.xl),
//
//                         // Profile Details Section
//                         Padding(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.md,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               AppText(
//                                 'About Me',
//                                 style: TextStyles.heading3(context),
//                               ),
//                               SizedBox(height: AppSpacing.sm),
//                               Container(
//                                 width: double.infinity,
//                                 padding: EdgeInsets.all(AppSpacing.md),
//                                 decoration: BoxDecoration(
//                                   color: Color(0xffECEBFF),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: AppText(
//                                   'Add your bio here to tell others about yourself...',
//                                   style: TextStyles.body(context),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//
//                         SizedBox(height: AppSpacing.xl),
//
//                         // Additional Info Section
//                         Padding(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.md,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               AppText(
//                                 'Personal Information',
//                                 style: TextStyles.heading3(context),
//                               ),
//                               SizedBox(height: AppSpacing.md),
//                               _buildInfoRow('Age', '25'),
//                               Divider(height: 1),
//                               _buildInfoRow('Location', 'New York, USA'),
//                               Divider(height: 1),
//                               _buildInfoRow(
//                                 'Interests',
//                                 'Music, Travel, Sports',
//                               ),
//                               Divider(height: 1),
//                               _buildInfoRow('Language', 'English, Spanish'),
//                             ],
//                           ),
//                         ),
//
//                         SizedBox(height: AppSpacing.xl),
//
//                         // Activity Section
//                         Padding(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.md,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               AppText(
//                                 'Recent Activity',
//                                 style: TextStyles.heading3(context),
//                               ),
//                               SizedBox(height: AppSpacing.md),
//                               _buildActivityItem('New match', '2 hours ago'),
//                               SizedBox(height: AppSpacing.sm),
//                               _buildActivityItem(
//                                 'Profile viewed',
//                                 '5 hours ago',
//                               ),
//                               SizedBox(height: AppSpacing.sm),
//                               _buildActivityItem(
//                                 'Message received',
//                                 '1 day ago',
//                               ),
//                             ],
//                           ),
//                         ),
//
//                         SizedBox(height: AppSpacing.xl * 2),
//                       ],
//                     ),
//                   ),
//
//                   // FLOATING TOP CARD
//                   Positioned(
//                     top: -70,
//                     left: 0,
//                     right: 0,
//                     child: Center(
//                       child: Container(
//                         height: ScreenSize.height / 6,
//                         width: ScreenSize.width / 1.1,
//                         padding: EdgeInsets.all(AppSpacing.md),
//                         decoration: BoxDecoration(
//                           color: AppColor.white,
//                           borderRadius: BorderRadius.circular(15),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black26,
//                               blurRadius: 10,
//                               offset: Offset(0, 4),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             CircleAvatar(
//                               radius: 30,
//                               backgroundColor: Color(0xffECEBFF),
//                               child: Icon(
//                                 CupertinoIcons.person_fill,
//                                 size: 30,
//                                 color: AppColor.primary,
//                               ),
//                             ),
//                             SizedBox(height: AppSpacing.sm),
//                             AppText(
//                               'John Doe',
//                               style: TextStyles.heading3(context),
//                             ),
//                             SizedBox(height: 4),
//                             AppText(
//                               '@johndoe',
//                               style: TextStyles.caption(
//                                 context,
//                               ).copyWith(color: Colors.grey),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget menuItem(String title) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           height: 50,
//           width: 50,
//           decoration: BoxDecoration(
//             color: Color(0xffECEBFF),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Icon(Icons.folder_outlined, color: AppColor.primary, size: 24),
//         ),
//         SizedBox(height: 6),
//         AppText(
//           title,
//           style: TextStyles.caption(context),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatItem(String label, String value) {
//     return Column(
//       children: [
//         AppText(
//           value,
//           style: TextStyles.heading2(
//             context,
//           ).copyWith(fontSize: 24, fontWeight: FontWeight.bold),
//         ),
//         SizedBox(height: 4),
//         AppText(
//           label,
//           style: TextStyles.caption(context).copyWith(color: Colors.grey),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildInfoRow(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           AppText(
//             label,
//             style: TextStyles.body(context).copyWith(color: Colors.grey),
//           ),
//           AppText(value, style: TextStyles.body(context)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActivityItem(String title, String time) {
//     return Container(
//       padding: EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(
//         color: Color(0xffECEBFF).withValues(alpha:0.3),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: AppColor.primary.withValues(alpha:0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               Icons.notifications_none,
//               color: AppColor.primary,
//               size: 20,
//             ),
//           ),
//           SizedBox(width: AppSpacing.md),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 AppText(title, style: TextStyles.body(context)),
//                 SizedBox(height: 2),
//                 AppText(
//                   time,
//                   style: TextStyles.caption(
//                     context,
//                   ).copyWith(color: Colors.grey),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget appBarIcon(BuildContext context, String leadingIcon, double lSize,{void Function()? onTap}) {
//     return GestureDetector(
//       onTap: onTap??(){
//         print("fdffdlf");
//       },
//       child: Container(
//         padding: EdgeInsets.only(
//           left: AppSpacing.sm,
//           right: 2,
//           top: 2,
//           bottom: 2,
//         ),
//         decoration: BoxDecoration(
//           color: AppColor.white,
//           borderRadius: BorderRadius.circular(30),
//         ),
//         child: Row(
//           children: [
//             Image.asset(leadingIcon, scale: lSize),
//             AppSpacing.sizedBoxSm,
//             AppText('1', style: TextStyles.viewAllBtn(context)),
//             AppSpacing.sizedBoxSm,
//             Icon(
//               Icons.add_circle,
//               color: AppColor.primary,
//               size: AppFontSize.scale(context, 22),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
