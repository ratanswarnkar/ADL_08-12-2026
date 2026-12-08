// // import 'package:grandMastii/features/home/view/mine_home_screen.dart';
// // import 'package:grandMastii/shared/widgets/app_text.dart';
// // import 'package:flutter/material.dart';
// // import 'event_home_screen.dart';
// // import 'hicat_home_screen.dart';
// //
// //
// // class HomeRootScreen extends StatefulWidget {
// //   const HomeRootScreen({super.key});
// //
// //   @override
// //   State<HomeRootScreen> createState() => _HomeRootScreenState();
// // }
// //
// // class _HomeRootScreenState extends State<HomeRootScreen> {
// //   late final PageController _pageController;
// //   int _currentPage = 1; // default = Party
// //
// //   final List<String> _titles = ["Mine", "Party", "Event"];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _pageController = PageController(initialPage: _currentPage);
// //   }
// //
// //   void _onTabTap(int index) {
// //     _pageController.animateToPage(
// //       index,
// //       duration: const Duration(milliseconds: 300),
// //       curve: Curves.easeInOut,
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       // 🔹 AppBar fixed
// //       appBar: AppBar(
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //         title: Row(
// //           mainAxisAlignment: MainAxisAlignment.start,
// //           children: List.generate(_titles.length, (index) {
// //             bool isActive = _currentPage == index;
// //             return GestureDetector(
// //               onTap: () => _onTabTap(index),
// //               child: Padding(
// //                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
// //                 child: AppGradientText(
// //                   _titles[index],
// //                   fontSize: 22,
// //                   fontWeight: FontWeight.w800,
// //                   gradientType: isActive
// //                       ? AppGradientType.gold
// //                       : AppGradientType.whiteGray,
// //                 ),
// //               ),
// //             );
// //           }),
// //         ),
// //       ),
// //
// //       // 🔹 BODY swipeable
// //       body: PageView(
// //         controller: _pageController,
// //         physics: const BouncingScrollPhysics(),
// //         onPageChanged: (index) {
// //           setState(() {
// //             _currentPage = index;
// //           });
// //         },
// //         children: const [
// //           MinePage(),
// //           HicatHomeScreen(),
// //           EventPage(),
// //         ],
// //       ),
// //
// //       // 🔹 BottomBar fixed (example)
// //       bottomNavigationBar: BottomAppBar(
// //         color: Colors.blueGrey.shade900,
// //         child: SizedBox(
// //           height: 56,
// //           child: Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceAround,
// //             children: const [
// //               Icon(Icons.home, color: Colors.white),
// //               Icon(Icons.chat, color: Colors.white),
// //               Icon(Icons.person, color: Colors.white),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'package:grandMastii/core/routes/route_name.dart';
// import 'package:grandMastii/features/home/view/event_home_screen.dart';
// import 'package:grandMastii/features/home/view/hicat_home_screen.dart';
// import 'package:grandMastii/features/home/view/mine_home_screen.dart';
// import 'package:grandMastii/shared/widgets/app_text.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// class HomeWithTabsScreen extends ConsumerStatefulWidget {
//   const HomeWithTabsScreen({super.key});
//
//   @override
//   ConsumerState<HomeWithTabsScreen> createState() => _HomeWithTabsScreenState();
// }
//
// class _HomeWithTabsScreenState extends ConsumerState<HomeWithTabsScreen> {
//   late final PageController _pageController;
//   int _currentPage = 1; // Default "Party"
//
//   final List<String> _titles = ["Mine", "Party", "Event"];
//
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController(initialPage: _currentPage);
//   }
//
//   void _onTabTap(int index) {
//     _pageController.animateToPage(
//       index,
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: Row(
//           children: List.generate(_titles.length, (index) {
//             bool isActive = _currentPage == index;
//             return GestureDetector(
//               onTap: () => _onTabTap(index),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                 child: AppGradientText(
//                   _titles[index],
//                   fontSize: 24,
//                   fontWeight: FontWeight.w800,
//                   gradientType: isActive
//                       ? AppGradientType.gold
//                       : AppGradientType.whiteGray,
//                 ),
//               ),
//             );
//           }),
//         ),
//         actions: [
//           IconButton(
//             onPressed: () {
//               context.push(RoutePath.homeSearchScreen);
//             },
//             icon: const Icon(CupertinoIcons.search),
//           ),
//         ],
//       ),
//
//       // 🔹 PageView for body
//       body: PageView(
//         controller: _pageController,
//         onPageChanged: (index) {
//           setState(() {
//             _currentPage = index;
//           });
//         },
//         children: const [
//           MinePage(),       // Your existing Mine content class
//           HicatHomeScreen(),  // Your existing Party content class
//           EventPage(),      // Your existing Event content class
//         ],
//       ),
//
//       // 🔹 BottomBar same as before
//       bottomNavigationBar: BottomAppBar(
//         color: Colors.blueGrey.shade900,
//         child: SizedBox(
//           height: 56,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: const [
//               Icon(Icons.home, color: Colors.white),
//               Icon(Icons.chat, color: Colors.white),
//               Icon(Icons.person, color: Colors.white),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
