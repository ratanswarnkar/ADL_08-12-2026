import 'package:state_notifier/state_notifier.dart';
import '../models/app_locale.dart';
import '../services/localization_service.dart';
import '../state/localization_state.dart';

class LocalizationController extends StateNotifier<LocalizationState> {
  LocalizationController() : super(const LocalizationState()) {
    _initialize();
  }

  final LocalizationService _service = LocalizationService();

  /// Initialize by loading saved locale and translations
  Future<void> _initialize() async {
    print('[LocalizationController] _initialize() called');
    
    try {
      state = state.copyWith(status: LocalizationStatus.loading);
      
      // Load saved locale or use default
      final savedLocale = await _service.getSavedLocale();
      
      // Load translations for the locale
      final translations = await _service.loadTranslations(savedLocale);
      
      print('[LocalizationController] Loaded locale: ${savedLocale.code}');
      state = LocalizationState(
        status: LocalizationStatus.loaded,
        currentLocale: savedLocale,
        translations: translations,
      );
    } catch (e) {
      print('[LocalizationController] Error initializing: $e');
      state = state.copyWith(
        status: LocalizationStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Change locale and load translations
  Future<void> setLocale(AppLocale locale) async {
    print('[LocalizationController] setLocale() called: ${locale.code}');
    
    if (state.currentLocale == locale && state.isLoaded) {
      print('[LocalizationController] Locale already set: ${locale.code}');
      return;
    }

    try {
      state = state.copyWith(
        status: LocalizationStatus.loading,
        errorMessage: null,
      );

      // Save locale preference
      await _service.saveLocale(locale);

      // Load translations for new locale
      final translations = await _service.loadTranslations(locale);

      print('[LocalizationController] Locale changed to: ${locale.code}');
      state = LocalizationState(
        status: LocalizationStatus.loaded,
        currentLocale: locale,
        translations: translations,
      );
    } catch (e) {
      print('[LocalizationController] Error changing locale: $e');
      state = state.copyWith(
        status: LocalizationStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Refresh translations (reload from JSON)
  Future<void> refreshTranslations() async {
    print('[LocalizationController] refreshTranslations() called');
    
    try {
      final translations = await _service.loadTranslations(state.currentLocale);
      state = state.copyWith(translations: translations);
    } catch (e) {
      print('[LocalizationController] Error refreshing translations: $e');
    }
  }

  /// Translate a key with optional arguments
  String translate(String key, {List<String>? args}) {
    return _service.translate(key, state.translations, args: args);
  }
}

