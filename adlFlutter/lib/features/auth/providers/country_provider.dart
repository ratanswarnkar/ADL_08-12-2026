import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../../settings/providers/config_provider.dart';

/// Provider that returns countries from config API (listens to local DB)
final countryProvider = Provider<List<Country>>((ref) {
  final configCountries = ref.watch(countriesProvider);
  
  // If config countries are available, use them
  if (configCountries.isNotEmpty) {
    final mappedCountries = configCountries
        .map((configCountry) => Country.fromConfigCountry(configCountry))
        .toList();
    debugPrint(
      '[countryProvider] API countries count=${mappedCountries.length}, '
      'first=${mappedCountries.isNotEmpty ? mappedCountries.first.dialCode : 'NA'}, '
      'hasIndia=${mappedCountries.any((c) => c.iso?.toUpperCase() == 'IN' || c.name.toLowerCase() == 'india' || c.dialCode.replaceAll(RegExp(r'[^0-9]'), '') == '91')}',
    );
    return mappedCountries;
  }
  
  // Fallback to hardcoded list if config data is not available yet
  debugPrint('[countryProvider] Using fallback country list');
  return const [
    Country(name: 'Bahrain', dialCode: '+973', phoneLength: 8),
    Country(name: 'Bangladesh', dialCode: '+880', phoneLength: 10),
    Country(name: 'India', dialCode: '+91', phoneLength: 10),
    Country(name: 'Kuwait', dialCode: '+965', phoneLength: 8),
    Country(name: 'Oman', dialCode: '+968', phoneLength: 8),
    Country(name: 'Pakistan', dialCode: '+92', phoneLength: 10),
    Country(name: 'Qatar', dialCode: '+974', phoneLength: 8),
    Country(name: 'Saudi Arabia', dialCode: '+966', phoneLength: 9),
    Country(name: 'United Arab Emirates', dialCode: '+971', phoneLength: 9),
    Country(name: 'United States', dialCode: '+1', phoneLength: 10),
  ];
});

