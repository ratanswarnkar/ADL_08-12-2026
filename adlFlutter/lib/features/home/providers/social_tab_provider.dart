import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/models/translation_keys.dart';
import '../../../core/localization/providers/localization_provider.dart';

final socialTabsProvider = Provider<List<String>>((ref) {
  ref.watch(
    localizationControllerProvider,
  ); // Watch to trigger rebuild on language change
  final localizationController = ref.read(
    localizationControllerProvider.notifier,
  );

  return [
    localizationController.translate(TranslationKeys.homeTabFollowing),
    localizationController.translate(TranslationKeys.homeTabForYou),
    // localizationController.translate(TranslationKeys.homeTabNearbyMoment),
    // localizationController.translate(TranslationKeys.homeTabNearby),
    // localizationController.translate(TranslationKeys.homeTabOnline),
    // localizationController.translate(TranslationKeys.homeTabFollowing),
    localizationController.translate(TranslationKeys.homeTabNew),
    // localizationController.translate(TranslationKeys.homeTabFamily),
  ];
});