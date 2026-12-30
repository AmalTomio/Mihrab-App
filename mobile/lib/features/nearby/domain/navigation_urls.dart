// Pure builders for external navigation links. They use the PLACE coordinates.
class NavigationTarget {
  const NavigationTarget(this.label, this.uri);

  final String label;
  final Uri uri;
}

String _coord(double value) => value.toStringAsFixed(6);

// Apple Maps works everywhere on iOS and is also the web fallback.
Uri appleMapsUri(double latitude, double longitude, {String? name}) {
  final label = name == null ? '' : '&q=${Uri.encodeComponent(name)}';
  return Uri.parse(
    'https://maps.apple.com/?daddr=${_coord(latitude)},${_coord(longitude)}'
    '$label',
  );
}

// Needs "comgooglemaps" in LSApplicationQueriesSchemes to be detected.
Uri googleMapsUri(double latitude, double longitude) => Uri.parse(
  'comgooglemaps://?daddr=${_coord(latitude)},${_coord(longitude)}',
);

// Needs "waze" in LSApplicationQueriesSchemes to be detected.
Uri wazeUri(double latitude, double longitude) => Uri.parse(
  'waze://?ll=${_coord(latitude)},${_coord(longitude)}&navigate=yes',
);
