/// How the selection was chosen. Manual choices are kept until the user
/// explicitly switches back to automatic.
enum LocationMode { automatic, manual }

/// A timetable selection. It deliberately has no device coordinates.
class PrayerLocation {
  const PrayerLocation._({
    required this.countryCode,
    required this.zoneCode,
    required this.region,
    required this.areaDescription,
    required this.timezone,
    required this.provider,
    this.locality,
    this.district,
  });

  static const singapore = PrayerLocation._(
    countryCode: 'SG',
    zoneCode: null,
    region: 'Singapore',
    areaDescription: null,
    timezone: 'Asia/Singapore',
    provider: 'muis_data_gov_sg',
  );

  final String countryCode;
  final String? zoneCode;
  final String region;
  final String? areaDescription;
  final String timezone;
  final String provider;

  // Coarse city or town name from the device geocoder (never coordinates).
  // Display only: prayer times always come from the official zone.
  final String? locality;

  // Coarse district from the device geocoder, used when there is no city.
  final String? district;

  static String? _cleanName(String? name) {
    final clean = name?.trim();
    return clean == null || clean.isEmpty || clean.length > 80 ? null : clean;
  }

  // Copy of this selection that also remembers the coarse place names.
  PrayerLocation withLocality(String? name, {String? district}) {
    final city = _cleanName(name);
    final area = _cleanName(district);
    if (city == null && area == null) return this;
    return PrayerLocation._(
      countryCode: countryCode,
      zoneCode: zoneCode,
      region: region,
      areaDescription: areaDescription,
      timezone: timezone,
      provider: provider,
      locality: city,
      district: area,
    );
  }

  factory PrayerLocation.fromJson(Map<String, Object?> data) {
    final country = data['country_code'];
    final zone = data['zone_code'];
    final timezone = data['timezone'];
    final region = data['region'];
    final area = data['area_description'];
    final provider = data['provider'];
    final matchesCountry =
        (country == 'MY' &&
            zone is String &&
            RegExp(r'^[A-Z]{3}[0-9]{2}$').hasMatch(zone) &&
            timezone == 'Asia/Kuala_Lumpur') ||
        (country == 'SG' && zone == null && timezone == 'Asia/Singapore');
    if (!matchesCountry ||
        region is! String ||
        region.trim().isEmpty ||
        (area != null && (area is! String || area.trim().isEmpty)) ||
        provider is! String ||
        provider.trim().isEmpty) {
      throw const FormatException('Invalid timetable location');
    }
    return PrayerLocation._(
      countryCode: country as String,
      zoneCode: zone as String?,
      region: region,
      areaDescription: area as String?,
      timezone: timezone as String,
      provider: provider,
      // Older saved selections have no place name; that is fine.
      // Same rule as withLocality: trimmed, non-empty, at most 80 chars.
      locality: _cleanName(data['locality'] as String?),
      district: _cleanName(data['district'] as String?),
    );
  }

  Map<String, Object?> toJson() => {
    'country_code': countryCode,
    'zone_code': zoneCode,
    'region': region,
    'area_description': areaDescription,
    'timezone': timezone,
    'provider': provider,
    'locality': ?locality,
    'district': ?district,
  };
}
