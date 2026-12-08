import 'package:flutter/material.dart';

/// Supported app locales
enum AppLocale {
  english(Locale('en', 'US'), 'English', 'en'),
  turkish(Locale('tr', 'TR'), 'Türkçe', 'tr');

  const AppLocale(this.locale, this.displayName, this.code);

  final Locale locale;
  final String displayName;
  final String code;

  /// Get locale from language code
  static AppLocale? fromCode(String code) {
    try {
      return AppLocale.values.firstWhere(
        (locale) => locale.code == code.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get default locale (English)
  static AppLocale get defaultLocale => AppLocale.english;

  /// Get all supported locales
  static List<Locale> get supportedLocales {
    return AppLocale.values.map((e) => e.locale).toList();
  }

  /// Get all locale codes
  static List<String> get supportedLocaleCodes {
    return AppLocale.values.map((e) => e.code).toList();
  }
}

