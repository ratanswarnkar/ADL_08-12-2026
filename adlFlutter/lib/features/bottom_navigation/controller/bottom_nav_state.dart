import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/localization.dart';
import '../../../generated/assets.dart';

enum BottomNavItem { home, discover, inbox, me, ecommerce }

@immutable
class BottomNavItemConfig {
  const BottomNavItemConfig({
    required this.item,
    required this.label,
    required this.assetPath,
    required this.selectedAssetPath,
  });

  final BottomNavItem item;
  final String label;
  final String assetPath;
  final String selectedAssetPath;
}

@immutable
class BottomNavState {
  const BottomNavState({this.currentIndex = 0});

  final int currentIndex;

  BottomNavItem get currentItem => BottomNavItem.values[currentIndex];

  BottomNavState copyWith({int? currentIndex}) {
    if (currentIndex != null &&
        (currentIndex < 0 || currentIndex >= BottomNavItem.values.length)) {
      return this;
    }
    return BottomNavState(currentIndex: currentIndex ?? this.currentIndex);
  }

  @override
  int get hashCode => currentIndex.hashCode;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BottomNavState && other.currentIndex == currentIndex);
  }
}

/// Provider that returns translated bottom navigation items
/// This watches the localization state and rebuilds when language changes
final bottomNavItemsProvider = Provider<List<BottomNavItemConfig>>((ref) {
  // Watch the localization controller state to rebuild when language changes
  ref.watch(
    localizationControllerProvider,
  ); // Watch to trigger rebuild on language change
  final localizationController = ref.read(
    localizationControllerProvider.notifier,
  );

  return [
    BottomNavItemConfig(
      item: BottomNavItem.home,
      label: localizationController.translate(TranslationKeys.bottomNavHome),
      assetPath: "assets/icons/bottom_navbar/party.png",
      selectedAssetPath: "assets/icons/bottom_navbar/party.png",
    ),
    BottomNavItemConfig(
      item: BottomNavItem.ecommerce,
      label: localizationController.translate(
        TranslationKeys.bottomNavEcommerce,
      ),
      assetPath: Assets.assets.images.homeSection.popular.path,
      selectedAssetPath: Assets.assets.images.homeSection.popular.path,
    ),
    BottomNavItemConfig(
      item: BottomNavItem.discover,
      label: "",
      assetPath: Assets.assets.images.homeSection.createRoom.path,
      selectedAssetPath: Assets.assets.images.homeSection.createRoom.path,
    ),

    BottomNavItemConfig(
      item: BottomNavItem.inbox,
      label: localizationController.translate(TranslationKeys.bottomNavChats),
      assetPath: "assets/icons/bottom_navbar/inbox.png",
      selectedAssetPath: "assets/icons/bottom_navbar/inbox.png",
    ),
    BottomNavItemConfig(
      item: BottomNavItem.me,
      label: localizationController.translate(TranslationKeys.bottomNavProfile),
      assetPath: "assets/icons/bottom_navbar/mee.png",
      selectedAssetPath: "assets/icons/bottom_navbar/mee.png",
    ),
  ];
});
