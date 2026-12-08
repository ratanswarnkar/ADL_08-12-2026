import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/intro_scroll_controller.dart';
import '../provider/intro_scroll_provider.dart';
import '../widgets/intro_col.dart';
import '../widgets/intro_content.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  late final IntroScrollController _introController = ref.read(
    introScrollProvider,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _introController.startAutoScroll();
    });
  }

  @override
  void dispose() {
    _introController.stopAutoScroll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.background;

    final items = ref.watch(splashImgProvider);

    final mid = (items.length / 2).ceil();

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: ScreenSize.width,
            height: ScreenSize.height,
            // decoration: BoxDecoration(
            //   image: DecorationImage(
            //     image: AssetImage("assets/background/app_background.png"),
            //     fit: BoxFit.cover,
            //   ),
            // ),
            //  child: Image.asset(
            // "assets/background/app_background.png",
            //    fit: BoxFit.cover,
            //  ),
            // color: background,
            child: Stack(
              children: [
                Positioned.fill(
                  child: SizedBox(
                    height: ScreenSize.height,
                    width: ScreenSize.width,

                    child: Container(child: IntroScreenContent()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
