// lib/core/api/models/app_config.dart

class AppConfig {
  final String appName;
  final String appVersion;
  final String buildNumber;
  final String apiBaseUrl;
  final Map<String, dynamic> features;
  final Map<String, dynamic> settings;

  const AppConfig({
    required this.appName,
    required this.appVersion,
    required this.buildNumber,
    required this.apiBaseUrl,
    required this.features,
    required this.settings,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      appName: json['appName']?.toString() ?? 'HealthEase',
      appVersion: json['appVersion']?.toString() ?? '1.0.0',
      buildNumber: json['buildNumber']?.toString() ?? '1',
      apiBaseUrl: json['apiBaseUrl']?.toString() ?? '',
      features: json['features'] as Map<String, dynamic>? ?? {},
      settings: json['settings'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() => {
    'appName': appName,
    'appVersion': appVersion,
    'buildNumber': buildNumber,
    'apiBaseUrl': apiBaseUrl,
    'features': features,
    'settings': settings,
  };

  // Validation
  bool get isValid => 
    appName.isNotEmpty && 
    appVersion.isNotEmpty && 
    apiBaseUrl.isNotEmpty;

  // Helper methods
  bool isFeatureEnabled(String featureName) {
    return features[featureName] == true;
  }

  String? getSetting(String key) {
    return settings[key]?.toString();
  }

  bool getSettingAsBool(String key, {bool defaultValue = false}) {
    return settings[key] as bool? ?? defaultValue;
  }

  int getSettingAsInt(String key, {int defaultValue = 0}) {
    return (settings[key] as num?)?.toInt() ?? defaultValue;
  }

  double getSettingAsDouble(String key, {double defaultValue = 0.0}) {
    return (settings[key] as num?)?.toDouble() ?? defaultValue;
  }

  // Default config
  factory AppConfig.defaultConfig() {
    return const AppConfig(
      appName: 'HealthEase',
      appVersion: '1.0.0',
      buildNumber: '1',
      apiBaseUrl: 'https://api.healthease.com',
      features: {
        'biometric': true,
        'offline_mode': true,
        'push_notifications': true,
      },
      settings: {
        'session_timeout': 3600,
        'max_retry_attempts': 3,
        'cache_duration': 86400,
        'contact': '+91XXXXXXXXXX',
        'support_email': 'support@healthease.com',
        'business_hours': '24/7',
        'privacy_policy': 'Privacy policy content...',
        'terms_and_conditions': 'Terms and conditions content...',
        'about_us': 'About us content...',
      },
    );
  }

  AppConfig copyWith({
    String? appName,
    String? appVersion,
    String? buildNumber,
    String? apiBaseUrl,
    Map<String, dynamic>? features,
    Map<String, dynamic>? settings,
  }) {
    return AppConfig(
      appName: appName ?? this.appName,
      appVersion: appVersion ?? this.appVersion,
      buildNumber: buildNumber ?? this.buildNumber,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      features: features ?? this.features,
      settings: settings ?? this.settings,
    );
  }

  @override
  String toString() {
    return 'AppConfig(appName: $appName, version: $appVersion, build: $buildNumber)';
  }
} 