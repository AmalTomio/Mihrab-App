// This class holds information about the user's current location.
// Think of it as a small information card describing where they are.
class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.isPrecise,
    required this.countryCode,
    this.countryName,
    this.region,
    this.locality,
    this.district,
    this.isGeocodingAmbiguous = false,
  });

  // These two numbers describe a position on Earth.
  final double latitude;
  final double longitude;

  // Tell us how accurate the device's location measurement is.
  final double accuracyMeters;

  // Tell us whether the user allowed precise location access.
  final bool isPrecise;

  // A short country name, such as MY or SG.
  final String countryCode;

  // Human-readable information about the detected location.
  final String? countryName;
  final String? region;
  final String? locality;
  // District or county (iOS subAdministrativeArea), a fallback for a missing city.
  final String? district;
  final bool isGeocodingAmbiguous;

  // Check whether Mihrab V1 supports prayer times here.
  bool get isSupported => countryCode == 'MY' || countryCode == 'SG';

  // Check which country's prayer time provider should be used.
  bool get isMalaysia => countryCode == 'MY';
  bool get isSingapore => countryCode == 'SG';
}
