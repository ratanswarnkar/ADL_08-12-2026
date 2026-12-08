import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';

import '../../res/const_text.dart';
import '../../ui/ludo_home_screen.dart';
import 'app_common_bottom_sheet.dart';

class ExitAppBottomSheet extends StatelessWidget {
  const ExitAppBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ScreenSize.height * 0.35,
      child: AppCommonBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ConstText(
              text: "Exit Game",
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),

            const SizedBox(height: 10),

            const ConstText(
              text: "Are you sure you want to exit the application?",
              textAlign: TextAlign.center,
              color: Colors.white70,
            ),

            const SizedBox(height: 20),

            Column(
              children: [
                CommonBottomBtn(
                  text: "EXIT",
                  color: const Color(0xFFFF8F00), // amber
                  // icon: Icons.logout,
                  onTap: () {
                    Navigator.pop(context);

                    SystemNavigator.pop();
                  },
                ),
                const SizedBox(height: 12),

                CommonBottomBtn(
                  text: "CANCEL",
                  color: const Color(0xFF1E3A8A), // dark blue
                  // icon: Icons.close,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class ExitGameBottomSheet extends StatelessWidget {
  final VoidCallback? onTap;
  const ExitGameBottomSheet({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ScreenSize.height * 0.35,
      child: AppCommonBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ConstText(
              text: "Exit Game",
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),

            const SizedBox(height: 10),

            const ConstText(
              text: "Are you sure you want to exit the game?",
              textAlign: TextAlign.center,
              color: Colors.white70,
            ),

            const SizedBox(height: 30),

            Column(
              children: [
                CommonBottomBtn(
                  text: "EXIT",
                  color: const Color(0xFFFF8F00), // amber
                  // icon: Icons.logout,
                  onTap:
                      onTap ??
                      () {
                        Navigator.pop(context);

                        Navigator.pushAndRemoveUntil(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => const LudoHomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                ),
                const SizedBox(height: 12),

                CommonBottomBtn(
                  text: "CANCEL",
                  color: const Color(0xFF1E3A8A), // dark blue
                  // icon: Icons.close,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class CommonBottomBtn extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;
  final IconData? icon;

  const CommonBottomBtn({
    super.key,
    required this.text,
    required this.onTap,
    this.color = const Color(0xffffb300),
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(colors: [color.withOpacity(0.9), color]),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 6),
              ],
              ConstText(
                text: text,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
