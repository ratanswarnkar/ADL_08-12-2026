import 'dart:convert';

class ConfigCountry {
  final int id;
  final String name;
  final String region;
  final List<String> timezoneName;
  final List<String> timezoneOffset;
  final List<String> countryCode;
  final String iso;
  final String image;
  final int phoneLength;

  ConfigCountry({
    required this.id,
    required this.name,
    required this.region,
    required this.timezoneName,
    required this.timezoneOffset,
    required this.countryCode,
    required this.iso,
    required this.image,
    required this.phoneLength,
  });

  /// Parse JSON string array (e.g., "[\"+1-403\",\"+1-416\"]") to List<String>
  static List<String> _parseJsonStringArray(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        final decoded = jsonDecode(value) as List;
        return decoded.map((e) => e.toString()).toList();
      } catch (e) {
        // If parsing fails, treat as single string
        return [value];
      }
    }
    return [value.toString()];
  }

  factory ConfigCountry.fromJson(Map<String, dynamic> json) {
    return ConfigCountry(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      timezoneName: _parseJsonStringArray(json['timezone_name']),
      timezoneOffset: _parseJsonStringArray(json['timezone_offset']),
      countryCode: _parseJsonStringArray(json['country_code']),
      iso: json['iso'] as String? ?? '',
      image: json['image'] as String? ?? '',
      phoneLength: json['phone_length'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'timezone_name': jsonEncode(timezoneName),
      'timezone_offset': jsonEncode(timezoneOffset),
      'country_code': jsonEncode(countryCode),
      'iso': iso,
      'image': image,
      'phone_length': phoneLength,
    };
  }

  /// Get the primary country code (first one, or empty string if none)
  String get primaryCountryCode {
    return countryCode.isNotEmpty ? countryCode.first : '';
  }

  /// Get the primary timezone name (first one, or empty string if none)
  String get primaryTimezoneName {
    return timezoneName.isNotEmpty ? timezoneName.first : '';
  }

  /// Get the primary timezone offset (first one, or empty string if none)
  String get primaryTimezoneOffset {
    return timezoneOffset.isNotEmpty ? timezoneOffset.first : '';
  }
}

