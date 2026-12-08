import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // 👈 IMPORTANT

class AppImageBackground extends ConsumerWidget {
  final Widget child;
  final String? imagePath;

  const AppImageBackground({super.key, required this.child, this.imagePath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            imagePath ?? "assets/background/app_background.png",
            fit: BoxFit.cover,
          ),
        ),

        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 12,
              sigmaY: 12,
            ), // 👈 blur strength
            child: Container(
              color: Colors.white,
              // ), // 👈 optional dark overlay
            ),
          ),
        ),

        SafeArea(child: child),
      ],
    );
  }
}
