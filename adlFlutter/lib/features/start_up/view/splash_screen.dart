import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/start_up/widgets/app_logo.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/splash_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(splashProvider).startSplashTimer(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(elevation: 0, backgroundColor: Colors.transparent),
      body: SizedBox.expand(
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/background/app_background.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppLogoWidget(),
              AppSpacing.sizedBoxMd,
              // AppText(
              //   Label.appName,
              //   style: TextStyles.heading1(context).copyWith(
              //     fontWeight: FontWeight.w700,
              //     fontSize: AspectSize.scale(context, 40),
              //     color: Colors.white,
              //   ),
              // ),
              // AppSpacing.sizedBoxSm,
              // AppText(
              //   Label.appSlogan,
              //   textAlign: TextAlign.center,
              //   style: TextStyles.body(context).copyWith(
              //     fontWeight: FontWeight.bold,
              //     color: Colors.white.withValues(alpha: 0.9),
              //   ),
              // ),
              // AppSpacing.sizedBoxLg,
              // // Loading animation
              // SizedBox(
              //   width: 40,
              //   height: 40,
              //   child: CircularProgressIndicator(
              //     valueColor: AlwaysStoppedAnimation<Color>(
              //       Colors.white.withValues(alpha: 0.8),
              //     ),
              //     strokeWidth: 3,
              //   ),
              // ),
              // AppSpacing.sizedBoxMd,
              // AppText(
              //   'Initializing...',
              //   style: TextStyles.body(context).copyWith(
              //     color: Colors.white.withValues(alpha: 0.7),
              //     fontSize: 14,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
