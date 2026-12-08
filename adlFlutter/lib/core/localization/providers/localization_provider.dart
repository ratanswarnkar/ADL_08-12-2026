import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import '../controllers/localization_controller.dart';
import '../models/app_locale.dart';
import '../services/localization_service.dart';
import '../state/localization_state.dart';

/// Main controller provider (following ConfigController pattern)
final localizationControllerProvider =
    StateNotifierProvider<LocalizationController, LocalizationState>(
  (ref) => LocalizationController(),
);

/// Convenience provider for current locale
final currentLocaleProvider = Provider<AppLocale>((ref) {
  final state = ref.watch(localizationControllerProvider);
  return state.currentLocale;
});

/// Convenience provider for translations map
final translationsProvider = Provider<Map<String, dynamic>>((ref) {
  final state = ref.watch(localizationControllerProvider);
  return state.translations;
});

/// Convenience provider for localization service (for direct translation)
final localizationProvider = Provider<LocalizationService>((ref) {
  return LocalizationService();
});

/// Helper provider that returns translation function
final translateProvider = Provider<String Function(String, {List<String>? args})>((ref) {
  final controller = ref.watch(localizationControllerProvider.notifier);
  return (String key, {List<String>? args}) {
    return controller.translate(key, args: args);
  };
});

