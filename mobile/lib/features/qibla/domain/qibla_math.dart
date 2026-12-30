import 'dart:math' as math;

// The Kaaba reference point (Masjid al-Haram, Makkah), in degrees.
// Source: widely published approximate coordinates, 21.4225 N, 39.8262 E.
// This is a spherical-Earth reference point, not a survey-grade value.
const kaabaLatitude = 21.4225;
const kaabaLongitude = 39.8262;

// Below this angular distance (radians, about 6 metres) the direction is
// meaningless: the user is at the Kaaba, or exactly opposite it.
const _undefinedThreshold = 1e-6;

// Initial great-circle bearing from a point to the Kaaba, in degrees
// clockwise from TRUE north, normalized to [0, 360).
//
// Formula: the standard spherical "initial bearing" (forward azimuth),
//   theta = atan2(sin(dLon) * cos(lat2),
//                 cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon))
// See Chris Veness, "Calculate distance, bearing and more between
// latitude/longitude points", movable-type.co.uk/scripts/latlong.html.
//
// Returns null when the bearing is undefined: invalid input, standing at the
// Kaaba (co-located) or at its exact antipode (every direction is equal).
double? qiblaBearing(double latitude, double longitude) {
  if (!latitude.isFinite ||
      !longitude.isFinite ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180) {
    return null;
  }
  final lat1 = latitude * math.pi / 180;
  final lat2 = kaabaLatitude * math.pi / 180;
  final dLon = (kaabaLongitude - longitude) * math.pi / 180;
  final y = math.sin(dLon) * math.cos(lat2);
  final x =
      math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
  if (math.sqrt(x * x + y * y) < _undefinedThreshold) return null;
  return normalizeDegrees(math.atan2(y, x) * 180 / math.pi);
}

// Wrap any angle into [0, 360).
double normalizeDegrees(double degrees) {
  final wrapped = degrees % 360;
  // Dart's % can return -0.0 or, for tiny negatives, exactly 360 after rounding.
  return wrapped >= 360 || wrapped == 0 ? 0 : wrapped;
}

// Smallest signed turn from [from] to [to], in (-180, 180]. Positive = clockwise.
double shortestTurn(double from, double to) {
  final diff = normalizeDegrees(to - from);
  return diff > 180 ? diff - 360 : diff;
}

// Moves an unwrapped (unbounded) angle accumulator to [target] along the
// shortest arc, so animating 359 -> 1 turns +2 degrees, never -358.
double unwrapAngle(double previous, double target) =>
    previous + shortestTurn(previous, target);

// Average of angles that handles the 359/1 wrap-around (vector average).
// Returns null when the angles cancel out and no direction exists.
double? circularMean(Iterable<double> degrees) {
  var sin = 0.0, cos = 0.0;
  for (final d in degrees) {
    sin += math.sin(d * math.pi / 180);
    cos += math.cos(d * math.pi / 180);
  }
  if (math.sqrt(sin * sin + cos * cos) < 1e-9) return null;
  return normalizeDegrees(math.atan2(sin, cos) * 180 / math.pi);
}

// Alignment tolerance: the arrow counts as "aligned" within +-3 degrees and
// stays aligned until the error grows past +-5 degrees (hysteresis), so the
// haptic does not buzz repeatedly at the edge. This is a usability aid, not a
// claim of religious accuracy.
const alignEnterDegrees = 3.0;
const alignExitDegrees = 5.0;

bool nextAligned({required bool wasAligned, required double errorDegrees}) {
  final error = errorDegrees.abs();
  return wasAligned ? error <= alignExitDegrees : error <= alignEnterDegrees;
}
