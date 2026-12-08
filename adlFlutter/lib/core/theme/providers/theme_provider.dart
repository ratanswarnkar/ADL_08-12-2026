import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import '../controllers/theme_controller.dart';
import '../models/app_theme.dart';
import '../state/theme_state.dart';

/// Main controller provider (following LocalizationController pattern)
final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeState>(
  (ref) => ThemeController(),
);

/// Convenience provider for current theme
final currentThemeProvider = Provider<AppTheme>((ref) {
  final state = ref.watch(themeControllerProvider);
  return state.currentTheme;
});
