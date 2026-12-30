// A mosque or surau returned by the Mihrab backend.
// Every optional detail stays null when the provider did not supply it.
class NearbyPlace {
  const NearbyPlace({
    required this.osmType,
    required this.osmId,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    this.name,
    this.address,
  });

  final String osmType;
  final int osmId;
  final double latitude;
  final double longitude;

  // Straight-line distance in meters. This is never a route distance.
  final double distanceMeters;

  // Null means the place has no name in the data. Never invent one.
  final String? name;

  // One readable line, or null when no address part exists.
  final String? address;

  String get id => '$osmType/$osmId';
}

// The full answer for one search.
class NearbyResult {
  const NearbyResult({
    required this.places,
    required this.radiusUsedMeters,
    required this.truncated,
    required this.attributionText,
    required this.attributionUrl,
    required this.routingAvailable,
  });

  final List<NearbyPlace> places;
  final int radiusUsedMeters;
  final bool truncated;
  final String attributionText;
  final String attributionUrl;
  final bool routingAvailable;
}
