import 'package:state_notifier/state_notifier.dart';
import '../models/app_theme.dart';
import '../services/theme_service.dart';
import '../state/theme_state.dart';

class ThemeController extends StateNotifier<ThemeState> {
  ThemeController() : super(const ThemeState()) {
    _initialize();
  }

  final ThemeService _service = ThemeService();

  /// Initialize by loading saved theme
  Future<void> _initialize() async {
    try {
      state = state.copyWith(status: ThemeStatus.loading);

      // Load saved theme or use default
      final savedTheme = await _service.getSavedTheme();

      state = ThemeState(
        status: ThemeStatus.loaded,
        currentTheme: savedTheme,
      );
    } catch (e) {
      state = state.copyWith(
        status: ThemeStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Change theme and save preference
  Future<void> setTheme(AppTheme theme) async {
    try {
      state = state.copyWith(status: ThemeStatus.loading);
      await _service.saveTheme(theme);
      state = state.copyWith(
        status: ThemeStatus.loaded,
        currentTheme: theme,
      );
    } catch (e) {
      state = state.copyWith(
        status: ThemeStatus.error,
        errorMessage: e.toString(),
      );
    }
  }
}
