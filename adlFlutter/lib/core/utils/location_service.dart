import 'package:dio/dio.dart';
import 'package:grandMastii/features/settings/models/config_country.dart';

/// Service to fetch user's location based on IP address
class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  final Dio _dio = Dio();
  
  /// Fetch user's public IP address
  Future<String?> getPublicIp() async {
    try {
      print('[LocationService] Calling api.ipify.org...');
      _dio.options.connectTimeout = const Duration(seconds: 5);
      _dio.options.receiveTimeout = const Duration(seconds: 5);
      final response = await _dio.get('https://api.ipify.org/?format=json');
      
      print('[LocationService] IP API response status: ${response.statusCode}');
      print('[LocationService] IP API response data: ${response.data}');
      
      if (response.data is Map && response.data['ip'] != null) {
        final ip = response.data['ip'] as String;
        print('[LocationService] IP fetched successfully: $ip');
        return ip;
      }
      print('[LocationService] IP not found in response');
      return null;
    } catch (e, stackTrace) {
      print('[LocationService] Error fetching IP: $e');
      print('[LocationService] Stack trace: $stackTrace');
      return null;
    }
  }

  /// Fetch location data from IP address
  Future<IpLocationData?> getLocationFromIp(String ip) async {
    try {
      print('[LocationService] Calling ipapi.co for IP: $ip');
      _dio.options.connectTimeout = const Duration(seconds: 5);
      _dio.options.receiveTimeout = const Duration(seconds: 5);
      final response = await _dio.get('https://ipapi.co/$ip/json/');
      
      print('[LocationService] Location API response status: ${response.statusCode}');
      print('[LocationService] Location API response keys: ${response.data is Map ? (response.data as Map).keys : 'not a map'}');
      
      if (response.data is Map) {
        final locationData = IpLocationData.fromJson(response.data as Map<String, dynamic>);
        print('[LocationService] Location data parsed: city=${locationData.city}, country=${locationData.countryCode}');
        return locationData;
      }
      print('[LocationService] Response is not a Map');
      return null;
    } catch (e, stackTrace) {
      print('[LocationService] Error fetching location: $e');
      print('[LocationService] Stack trace: $stackTrace');
      if (e is DioException) {
        print('[LocationService] DioException type: ${e.type}');
        print('[LocationService] DioException message: ${e.message}');
        print('[LocationService] DioException response: ${e.response?.data}');
      }
      return null;
    }
  }

  /// Get location data (fetches IP first, then location)
  Future<IpLocationData?> getLocationData() async {
    try {
      print('[LocationService] Fetching public IP...');
      final ip = await getPublicIp();
      if (ip == null) {
        print('[LocationService] Could not fetch IP address - getPublicIp returned null');
        return null;
      }
      
      print('[LocationService] Public IP fetched: $ip');
      print('[LocationService] Fetching location data for IP: $ip');
      
      final location = await getLocationFromIp(ip);
      if (location == null) {
        print('[LocationService] Could not fetch location data - getLocationFromIp returned null');
        return null;
      }
      
      print('[LocationService] Location data fetched successfully: ${location.city}, ${location.region}, ${location.countryCode}');
      return location;
    } catch (e, stackTrace) {
      print('[LocationService] Error in getLocationData: $e');
      print('[LocationService] Stack trace: $stackTrace');
      return null;
    }
  }

  /// Match country from location data to config country list
  /// Returns country ID if matched, null otherwise
  int? matchCountryId(
    IpLocationData locationData,
    List<ConfigCountry> countries,
  ) {
    if (countries.isEmpty) return null;

    // First try to match by ISO country code (most reliable)
    if (locationData.countryCode != null && locationData.countryCode!.isNotEmpty) {
      final matched = countries.firstWhere(
        (country) => country.iso.toLowerCase() == locationData.countryCode!.toLowerCase(),
        orElse: () => countries.first, // Fallback, but won't be used
      );
      
      if (matched.iso.toLowerCase() == locationData.countryCode!.toLowerCase()) {
        return matched.id;
      }
    }

    // Fallback: match by country calling code
    if (locationData.countryCallingCode != null && 
        locationData.countryCallingCode!.isNotEmpty) {
      // Remove + sign if present
      final callingCode = locationData.countryCallingCode!.replaceFirst('+', '');
      
      for (final country in countries) {
        // Check if any country code matches
        for (final code in country.countryCode) {
          // Remove + and any area code (e.g., "+1-403" -> "1")
          final cleanCode = code.replaceFirst('+', '').split('-').first;
          if (cleanCode == callingCode) {
            return country.id;
          }
        }
      }
    }

    return null;
  }
}

/// Location data model from IP geolocation API
class IpLocationData {
  final String? ip;
  final String? network;
  final String? city;
  final String? region;
  final String? regionCode;
  final String? countryCode;
  final String? countryName;
  final String? countryCallingCode;
  final double? latitude;
  final double? longitude;
  final String? timezone;
  final String? utcOffset;
  final String? postal;

  IpLocationData({
    this.ip,
    this.network,
    this.city,
    this.region,
    this.regionCode,
    this.countryCode,
    this.countryName,
    this.countryCallingCode,
    this.latitude,
    this.longitude,
    this.timezone,
    this.utcOffset,
    this.postal,
  });

  factory IpLocationData.fromJson(Map<String, dynamic> json) {
    return IpLocationData(
      ip: json['ip'] as String?,
      network: json['network'] as String?,
      city: json['city'] as String?,
      region: json['region'] as String?,
      regionCode: json['region_code'] as String?,
      countryCode: json['country_code'] as String?,
      countryName: json['country_name'] as String?,
      countryCallingCode: json['country_calling_code'] as String?,
      latitude: json['latitude'] != null 
          ? (json['latitude'] is num ? (json['latitude'] as num).toDouble() : null)
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] is num ? (json['longitude'] as num).toDouble() : null)
          : null,
      timezone: json['timezone'] as String?,
      utcOffset: json['utc_offset'] as String?,
      postal: json['postal'] as String?,
    );
  }

  /// Convert to location_data format for API
  Map<String, dynamic> toLocationDataJson({
    int? countryId,
  }) {
    return {
      if (ip != null) 'ip': ip,
      if (network != null) 'network': network,
      if (city != null) 'city': city,
      if (region != null) 'region': region,
      if (regionCode != null) 'region_code': regionCode,
      if (countryCode != null) 'country_code': countryCode,
      if (countryCallingCode != null) 'country_calling_code': countryCallingCode,
      if (countryId != null) 'country_id': countryId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (timezone != null) 'timezone': timezone,
      if (utcOffset != null) 'utc_offset': utcOffset,
      if (postal != null) 'postal': postal,
    };
  }
}

