int _parseInt(dynamic value, int defaultValue) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? defaultValue;
  return defaultValue;
}

class AppConfig {
  final int id;
  final String privacyPolicy;
  final String terms;
  final String childPolicy;
  final String about;
  final String playStoreUrl;
  final int familyCreateCost;
  final int status;
  final String createdAt;
  final String updatedAt;

  AppConfig({
    required this.id,
    required this.privacyPolicy,
    required this.terms,
    this.childPolicy = '',
    required this.about,
    this.playStoreUrl = '',
    this.familyCreateCost = 50000,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      id: _parseInt(json['id'], 0),
      privacyPolicy: json['privacy_policy'] as String? ?? '',
      terms: json['terms'] as String? ?? '',
      childPolicy: json['child_policy'] as String? ?? '',
      about: json['about'] as String? ?? '',
      playStoreUrl: json['play_store_url'] as String? ?? '',
      familyCreateCost: _parseInt(json['family_create_cost'], 50000),
      status: _parseInt(json['status'], 0),
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'privacy_policy': privacyPolicy,
      'terms': terms,
      'child_policy': childPolicy,
      'about': about,
      'play_store_url': playStoreUrl,
      'family_create_cost': familyCreateCost,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

