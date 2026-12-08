import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_theme.dart';

class ThemeService {
  static const String _themePreferenceKey = 'app_theme';

  /// Get saved theme from SharedPreferences
  Future<AppTheme> getSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeCode = prefs.getString(_themePreferenceKey);

      if (themeCode != null) {
        final theme = AppTheme.fromCode(themeCode);
        if (theme != null) {
          return theme;
        }
      }
    } catch (e) {
      debugPrint('[ThemeService] Error getting saved theme: $e');
    }

    // Return default theme if not found or error
    return AppTheme.defaultTheme;
  }

  /// Save theme preference to SharedPreferences
  Future<void> saveTheme(AppTheme theme) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themePreferenceKey, theme.code);
    } catch (e) {
      debugPrint('[ThemeService] Error saving theme: $e');
      rethrow;
    }
  }
}
