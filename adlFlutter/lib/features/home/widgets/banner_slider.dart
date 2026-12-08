import 'dart:async';

import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/features/settings/models/home_banner.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BannerSlider extends ConsumerStatefulWidget {
  const BannerSlider({super.key});

  @override
  ConsumerState<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends ConsumerState<BannerSlider> {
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
        final banners = ref.read(homeBannersProvider);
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
    setState(() {
      _currentPage = page;
    });
  }

  void _onUserInteractionStart() {
    setState(() {
      _isUserInteracting = true;
    });
    _autoScrollTimer?.cancel();
  }

  void _onUserInteractionEnd() {
    setState(() {
      _isUserInteracting = false;
    });
    // Restart auto-scroll after a brief delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && !_isUserInteracting) {
        _startAutoScroll();
      }
    });
  }

  Future<void> _onBannerTap(HomeBanner banner) async {
    final redirectId = banner.redirectId;
    if (redirectId == null || redirectId <= 0) return;

    if (!mounted) return;
    showInfoMessage(context, TranslationKeys.homeJoiningRoom.tr(ref));

    try {
      final roomSocketNotifier = ref.read(roomSocketProvider.notifier);
      final success = await roomSocketNotifier.joinRoomByRoomId(
        redirectId,
        context: context,
        shouldCheckPassword: false,
      );

      if (!mounted) return;
      if (success) {
        context.go(
          RoutePath.voicePartyScreen,
          extra: {'roomId': redirectId},
        );
      } else {
        final errorMessage = ref.read(roomSocketProvider).errorMessage;
        showErrorMessage(
          context,
          joinRoomErrorText(errorMessage),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showErrorMessage(
        context,
        joinRoomErrorText(joinFailureErrorText(e)),
      );
    }
  }

  Widget _buildBannerImage(HomeBanner banner) {
    final hasRedirect = banner.redirectId != null && banner.redirectId! > 0;
    final child = CachedImage(
      imageUrl: banner.image,
      width: ScreenSize.width - (2 * AppSpacing.md),
      height: ScreenSize.height / 6,
      borderRadius: BorderRadius.circular(12),
    );
    if (!hasRedirect) return child;
    return GestureDetector(
      onTap: () => _onBannerTap(banner),
      child: child,
    );
  }

  Widget _buildBannerPageItem(HomeBanner banner, bool isLast) {
    final hasRedirect = banner.redirectId != null && banner.redirectId! > 0;
    final child = Container(
      width: ScreenSize.width,
      margin: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: isLast ? AppSpacing.md : 0,
      ),
      child: CachedImage(
        imageUrl: banner.image,
        width: ScreenSize.width,
        borderRadius: BorderRadius.circular(12),
      ),
    );
    if (!hasRedirect) return child;
    return GestureDetector(
      onTap: () => _onBannerTap(banner),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final banners = ref.watch(homeBannersProvider);

    if (banners.isEmpty) {
      return const SizedBox.shrink();
    }

    final isSingle = banners.length == 1;

    return Container(
      width: ScreenSize.width,
      height: ScreenSize.height / 6,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: isSingle
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _buildBannerImage(banners.first),
            )
          : NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification) {
                  _onUserInteractionStart();
                } else if (notification is ScrollEndNotification) {
                  _onUserInteractionEnd();
                }
                return false;
              },
              child: PageView.builder(
                padEnds: false,
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: banners.length,
                itemBuilder: (context, index) {
                  final banner = banners[index];
                  return _buildBannerPageItem(
                    banner,
                    banners.length - 1 == index,
                  );
                },
              ),
            ),
      // Column(
      //   children: [
      //     // Banner PageView
      //     Expanded(
      //       child: NotificationListener<ScrollNotification>(
      //         onNotification: (notification) {
      //           if (notification is ScrollStartNotification) {
      //             _onUserInteractionStart();
      //           } else if (notification is ScrollEndNotification) {
      //             _onUserInteractionEnd();
      //           }
      //           return false;
      //         },
      //         child: PageView.builder(
      //           controller: _pageController,
      //           onPageChanged: _onPageChanged,
      //           itemCount: banners.length,
      //           itemBuilder: (context, index) {
      //             final banner = banners[index];
      //             return Container(width: ScreenSize.width,
      //               color: Colors.purpleAccent,
      //               margin: EdgeInsetsGeometry.only(left: AppSpacing.md),
      //               // margin: const EdgeInsets.symmetric(
      //               //   horizontal: AppSpacing.md,
      //               // ),
      //               child: ClipRRect(
      //                 borderRadius: BorderRadius.circular(12),
      //                 child: CachedImage(imageUrl: banner.image,width: ScreenSize.width,),
      //               ),
      //             );
      //           },
      //         ),
      //       ),
      //     ),
      //
      //     // Page Indicators
      //     // Container(
      //     //   padding: const EdgeInsets.only(top: AppSpacing.sm),
      //     //   child: Row(
      //     //     mainAxisAlignment: MainAxisAlignment.center,
      //     //     children: List.generate(
      //     //       banners.length,
      //     //       (index) => AnimatedContainer(
      //     //         duration: const Duration(milliseconds: 300),
      //     //         margin: const EdgeInsets.symmetric(horizontal: 4),
      //     //         height: 8,
      //     //         width: _currentPage == index ? 24 : 8,
      //     //         decoration: BoxDecoration(
      //     //           color: _currentPage == index
      //     //               ? AppColor.primary
      //     //               : Colors.white.withValues(alpha: 0.5),
      //     //           borderRadius: BorderRadius.circular(4),
      //     //         ),
      //     //       ),
      //     //     ),
      //     //   ),
      //     // ),
      //   ],
      // ),
    );
  }
}
