import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_locale.dart';

class LocalizationService {
  static const String _localePreferenceKey = 'app_locale';
  static const String _translationsPath = 'assets/translations';

  /// Load translations from JSON file
  Future<Map<String, dynamic>> loadTranslations(AppLocale locale) async {
    try {
      final String jsonString = await rootBundle.loadString(
        '$_translationsPath/${locale.code}.json',
      );
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      // Fallback to English if translation file not found
      if (locale.code != 'en') {
        return await loadTranslations(AppLocale.english);
      }
      return {};
    }
  }

  /// Get saved locale from SharedPreferences
  Future<AppLocale> getSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeCode = prefs.getString(_localePreferenceKey);

      if (localeCode != null) {
        final locale = AppLocale.fromCode(localeCode);
        if (locale != null) {
          return locale;
        }
      }
    } catch (e) {
      debugPrint('[LocalizationService] Error getting saved locale: $e');
    }

    // Return default locale if not found or error
    return AppLocale.defaultLocale;
  }

  /// Save locale preference to SharedPreferences
  Future<void> saveLocale(AppLocale locale) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localePreferenceKey, locale.code);
    } catch (e) {
      debugPrint('[LocalizationService] Error saving locale: $e');
      rethrow;
    }
  }

  /// Translate a key from the translations map
  String translate(
    String key,
    Map<String, dynamic> translations, {
    List<String>? args,
  }) {
    try {
      final keys = key.split('.');
      dynamic value = translations;

      // Navigate through nested keys (e.g., "auth.login" -> translations["auth"]["login"])
      for (final k in keys) {
        if (value is Map<String, dynamic>) {
          value = value[k];
        } else {
          return key; // Return key if translation not found
        }
      }

      // If value is a string, replace placeholders with args
      if (value is String) {
        String translated = value;
        if (args != null && args.isNotEmpty) {
          for (int i = 0; i < args.length; i++) {
            translated = translated.replaceAll('{$i}', args[i]);
          }
        }
        return translated;
      }

      // If translation not found, return the key
      return key;
    } catch (e) {
      return key;
    }
  }
}
