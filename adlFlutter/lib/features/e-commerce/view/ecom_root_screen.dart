import 'package:flutter/material.dart';

import '../../../shared/widgets/app_text.dart';
import '../../e-commerce/menu/view/my_menu.dart';
import '../you/view/ecom_you.dart';
import 'e-home.dart';

class ECommerceRootScreen extends StatefulWidget {
  const ECommerceRootScreen({super.key});

  @override
  State<ECommerceRootScreen> createState() => _ECommerceRootScreenState();
}

class _ECommerceRootScreenState extends State<ECommerceRootScreen> {
  int currentIndex = 0;
  late PageController _pageController;

  final pages = [
    const EmoceHomePage(),
    const AmazonHomePage(), // YOU
    const MyMenuScreen(), // Menu
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) {
          setState(() => currentIndex = i);
        },
        children: pages,
      ),
      bottomNavigationBar: isLandscape
          ? SizedBox(height: 60, child: _buildNavBar())
          : _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      // margin: const EdgeInsets.symmetric(
      //   horizontal: 10,
      // ), // Left aur Right se spacing
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff5a033c), Color(0xff8e0e5c), Color(0xff9d0e5c)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25), // Top Left Circular
          topRight: Radius.circular(25), // Top Right Circular
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: currentIndex,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white.withValues(alpha: 0.6),
          iconSize: isLandscape ? 20 : 24,
          onTap: (i) {
            if (i == 3) {
              Navigator.pop(context);
              return;
            }
            setState(() => currentIndex = i);
            _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          items: [
            BottomNavigationBarItem(
              icon: _buildNavItem(Icons.home_outlined, "Home", 0),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(Icons.person, "You", 1),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(Icons.menu, "Menu", 2),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(Icons.exit_to_app, "Exit", 3),
              label: "",
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 AppText use karne ke liye helper method
  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = currentIndex == index;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isSelected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.6),
        ),
        AppText(
          label,
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.6),
        ),
      ],
    );
  }

  // Widget _buildNavBar() {
  //   final isLandscape =
  //       MediaQuery.of(context).orientation == Orientation.landscape;
  //
  //   return Container(
  //     // --- Gradient Background Setup ---
  //     decoration: const BoxDecoration(
  //       gradient: LinearGradient(
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //         colors: [Color(0xff5a033c), Color(0xff8e0e5c), Color(0xff9d0e5c)],
  //       ),
  //     ),
  //     child: BottomNavigationBar(
  //       // Transparent isliye taaki Container ka gradient dikhe
  //       backgroundColor: Colors.transparent,
  //       elevation: 0,
  //       currentIndex: currentIndex,
  //       type: BottomNavigationBarType.fixed,
  //
  //       // --- Text aur Icon Color Setup ---
  //       selectedItemColor: Colors.white, // Selected text/icon white
  //       unselectedItemColor: Colors.white.withValues(alpha:
  //         0.6,
  //       ), // Unselected thoda fade white
  //
  //       selectedLabelStyle: const TextStyle(
  //         color: Colors.white,
  //         fontWeight: FontWeight.bold,
  //       ),
  //       unselectedLabelStyle: const TextStyle(color: Colors.white),
  //
  //       iconSize: isLandscape ? 20 : 24,
  //       selectedFontSize: isLandscape ? 10 : 12,
  //       unselectedFontSize: isLandscape ? 8 : 10,
  //
  //       onTap: (i) {
  //         if (i == 3) {
  //           Navigator.pop(context);
  //           return;
  //         }
  //         setState(() => currentIndex = i);
  //         _pageController.animateToPage(
  //           i,
  //           duration: const Duration(milliseconds: 300),
  //           curve: Curves.easeInOut,
  //         );
  //       },
  //       items: const [
  //         BottomNavigationBarItem(
  //           icon: Icon(Icons.home_outlined),
  //           label: "Home",
  //         ),
  //         BottomNavigationBarItem(icon: Icon(Icons.person), label: "You"),
  //         BottomNavigationBarItem(icon: Icon(Icons.menu), label: "Menu"),
  //         BottomNavigationBarItem(icon: Icon(Icons.exit_to_app), label: "Exit"),
  //       ],
  //     ),
  //   );
  // }
}
