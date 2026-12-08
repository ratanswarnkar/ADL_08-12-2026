import 'dart:async';

import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Wallet type banners - shown in wallet screen between balance box and recharge method
class WalletBannerSlider extends ConsumerStatefulWidget {
  const WalletBannerSlider({super.key});

  @override
  ConsumerState<WalletBannerSlider> createState() => _WalletBannerSliderState();
}

class _WalletBannerSliderState extends ConsumerState<WalletBannerSlider> {
  final PageController _pageController = PageController(viewportFraction: 0.92);
  Timer? _autoScrollTimer;
  int _currentPage = 0;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_isUserInteracting &&
          mounted &&
          _pageController.hasClients) {
        final banners = ref.read(bannersByTypeProvider('wallet'));
        if (banners.length > 1) {
          final nextPage = (_currentPage + 1) % banners.length;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
  }

  void _onUserInteractionStart() {
    setState(() => _isUserInteracting = true);
    _autoScrollTimer?.cancel();
  }

  void _onUserInteractionEnd() {
    setState(() => _isUserInteracting = false);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && !_isUserInteracting) _startAutoScroll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final banners = ref.watch(bannersByTypeProvider('wallet'));

    if (banners.isEmpty) return const SizedBox.shrink();

    final isSingle = banners.length == 1;

    return Container(
      width: ScreenSize.width,
      height: ScreenSize.height / 10,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: isSingle
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: CachedImage(
                imageUrl: banners.first.image,
                width: ScreenSize.width - (2 * AppSpacing.md),
                height: ScreenSize.height / 10,
                borderRadius: BorderRadius.circular(12),
              ),
            )
          : NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification) _onUserInteractionStart();
                if (notification is ScrollEndNotification) _onUserInteractionEnd();
                return false;
              },
              child: PageView.builder(
                padEnds: false,
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: banners.length,
                itemBuilder: (context, index) {
                  final banner = banners[index];
                  return Container(
                    width: ScreenSize.width,
                    margin: EdgeInsetsGeometry.only(
                      left: AppSpacing.md,
                      right: banners.length - 1 == index ? AppSpacing.md : 0,
                    ),
                    child: CachedImage(
                      imageUrl: banner.image,
                      width: ScreenSize.width,
                      height: ScreenSize.height / 10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
