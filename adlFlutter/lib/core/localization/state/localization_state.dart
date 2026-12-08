import '../models/app_locale.dart';

enum LocalizationStatus {
  initial,
  loading,
  loaded,
  error,
}

class LocalizationState {
  final LocalizationStatus status;
  final AppLocale currentLocale;
  final Map<String, dynamic> translations;
  final String? errorMessage;

  const LocalizationState({
    this.status = LocalizationStatus.initial,
    this.currentLocale = AppLocale.english,
    this.translations = const {},
    this.errorMessage,
  });

  LocalizationState copyWith({
    LocalizationStatus? status,
    AppLocale? currentLocale,
    Map<String, dynamic>? translations,
    String? errorMessage,
  }) {
    return LocalizationState(
      status: status ?? this.status,
      currentLocale: currentLocale ?? this.currentLocale,
      translations: translations ?? this.translations,
      errorMessage: errorMessage,
    );
  }

  bool get isLoading => status == LocalizationStatus.loading;
  bool get isLoaded => status == LocalizationStatus.loaded;
  bool get hasError => status == LocalizationStatus.error;
  bool get hasTranslations => translations.isNotEmpty;
}

