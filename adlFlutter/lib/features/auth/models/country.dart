class Country {
  const Country({
    required this.name,
    required this.dialCode,
    this.id,
    this.iso,
    this.image,
    this.phoneLength,
  });

  final String name;
  final String dialCode;
  final int? id;
  final String? iso;
  final String? image;
  final int? phoneLength;

  String get leadingInitial {
    if (name.isEmpty) return '';
    return name[0].toUpperCase();
  }

  /// Create Country from ConfigCountry
  /// Uses the first country code as the primary dial code
  factory Country.fromConfigCountry(dynamic configCountry) {
    return Country(
      id: configCountry.id,
      name: configCountry.name,
      dialCode: configCountry.primaryCountryCode.isNotEmpty
          ? configCountry.primaryCountryCode
          : (configCountry.countryCode.isNotEmpty
              ? configCountry.countryCode.first
              : ''),
      iso: configCountry.iso,
      image: configCountry.image,
      phoneLength: configCountry.phoneLength,
    );
  }
}

