/// Supported app themes
enum AppTheme {
  gradient('Royal Pink Theme', 'gradient'),
  image('Royal Blue Theme', 'image');

  const AppTheme(this.displayName, this.code);

  final String displayName;
  final String code;

  /// Get theme from code
  static AppTheme? fromCode(String code) {
    try {
      return AppTheme.values.firstWhere(
        (theme) => theme.code == code.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get default theme (Image)
  static AppTheme get defaultTheme => AppTheme.image;

  /// Get all theme codes
  static List<String> get supportedThemeCodes {
    return AppTheme.values.map((e) => e.code).toList();
  }
}
