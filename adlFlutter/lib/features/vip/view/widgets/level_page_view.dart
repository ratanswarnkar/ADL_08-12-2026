import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_sizing.dart';
import '../../providers/vip_provider.dart';

class LevelPageView extends ConsumerStatefulWidget {
  const LevelPageView({super.key});

  @override
  ConsumerState<LevelPageView> createState() => _LevelPageViewState();
}

class _LevelPageViewState extends ConsumerState<LevelPageView> {
  final double itemExtent = 90;
  late ValueNotifier<int> currentIndex;

  @override
  void initState() {
    super.initState();
    final vip = ref.read(vipProvider);
    final levels = vip.vipLevels();
    final currentLevelId = vip.getCurrentLevel();
    currentIndex = ValueNotifier(vip.indexForLevelId(currentLevelId));

    // If stored level id is stale, snap to first level's real id.
    if (levels.isNotEmpty &&
        !levels.any((level) => level.id == currentLevelId)) {
      final firstId = levels.first.id;
      if (firstId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref.read(vipProvider).setCurrentLevel(firstId);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vip = ref.watch(vipProvider);
    final levels = vip.vipLevels();
    final currentLevelId = ref.watch(currentVIPLevelProvider);

    if (levels.isEmpty) {
      return SizedBox(
        height: ScreenSize.height / 2.4,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    // Keep wheel index in sync when level id changes (not index + 1).
    final expectedIndex = vip.indexForLevelId(currentLevelId);
    if (currentIndex.value != expectedIndex) {
      currentIndex.value = expectedIndex;
    }

    return Container(
      padding: EdgeInsetsGeometry.only(top: ScreenSize.height / 25),
      child: SizedBox(
        height: ScreenSize.height / 2.4,
        width: double.infinity,
        child: RotatedBox(
          quarterTurns: 3,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification) {
                final index =
                    (notification.metrics.pixels / itemExtent).round();
                final clampedIndex = index.clamp(0, levels.length - 1);
                if (currentIndex.value != clampedIndex) {
                  currentIndex.value = clampedIndex;
                  final levelId = vip.levelIdAtIndex(clampedIndex);
                  if (levelId != null) {
                    ref.read(vipProvider).setCurrentLevel(levelId);
                  }
                }
              }
              return true;
            },
            child: ListWheelScrollView.useDelegate(
              itemExtent: itemExtent,
              physics: const FixedExtentScrollPhysics(),
              perspective: 0.001,
              squeeze: .35,
              diameterRatio: 5,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: levels.length,
                builder: (context, index) {
                  return ValueListenableBuilder<int>(
                    valueListenable: currentIndex,
                    builder: (_, selectedIndex, __) {
                      final bool isCenter = index == selectedIndex;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        curve: Curves.easeOut,
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 150),
                          scale: isCenter ? 3.4 : 1.5,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 150),
                            opacity: isCenter ? 1 : 0.8,
                            child: RotatedBox(
                              quarterTurns: 1,
                              child: Container(
                                decoration: const BoxDecoration(),
                                clipBehavior: Clip.antiAlias,
                                alignment: Alignment.center,
                                child: _buildLevelImage(
                                  levels[index].levelImage,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelImage(String? imageUrl) {
    final url = imageUrl?.trim() ?? '';
    if (url.isEmpty || !url.startsWith('http')) {
      return const SizedBox.expand();
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      memCacheWidth: 900,
      memCacheHeight: 900,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      useOldImageOnUrlChange: true,
      placeholder: (_, __) => const SizedBox.expand(),
      errorWidget: (_, __, ___) => const SizedBox.expand(),
    );
  }
}
