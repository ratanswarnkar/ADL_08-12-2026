import '../models/app_theme.dart';

/// Status for theme loading states
enum ThemeStatus {
  initial,
  loading,
  loaded,
  error,
}

/// State model for theme
class ThemeState {
  const ThemeState({
    this.status = ThemeStatus.initial,
    this.currentTheme = AppTheme.image,
    this.errorMessage,
  });

  final ThemeStatus status;
  final AppTheme currentTheme;
  final String? errorMessage;

  ThemeState copyWith({
    ThemeStatus? status,
    AppTheme? currentTheme,
    String? errorMessage,
  }) {
    return ThemeState(
      status: status ?? this.status,
      currentTheme: currentTheme ?? this.currentTheme,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
