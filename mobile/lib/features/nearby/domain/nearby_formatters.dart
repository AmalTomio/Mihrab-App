// 350 m below one kilometre, otherwise 1.2 km.
String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

// The radius is always a round number of kilometres or meters.
String formatRadius(int meters) {
  if (meters % 1000 == 0) return '${meters ~/ 1000} km';
  return formatDistance(meters.toDouble());
}
