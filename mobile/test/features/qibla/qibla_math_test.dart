import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/qibla/domain/qibla_math.dart';

// Expected bearings were computed independently of the Dart implementation
// with a vector (n-vector) method in Python: project the Kaaba unit vector
// onto the local east/north tangent plane and take atan2(east, north), using a
// spherical Earth and the Kaaba at 21.4225 N, 39.8262 E. Tolerance 0.1 degree.
void main() {
  const tolerance = 0.1;
  const cases = <(String, double, double, double)>[
    ('Kuala Lumpur', 3.1390, 101.6869, 292.5377),
    ('Kota Kinabalu', 5.9804, 116.0735, 290.6178),
    ('Singapore', 1.3521, 103.8198, 293.0215),
    ('London', 51.5074, -0.1278, 118.9872),
    ('New York', 40.7128, -74.0060, 58.4817),
    ('Jakarta', -6.2088, 106.8456, 295.1517),
    ('Sydney', -33.8688, 151.2093, 277.4996),
  ];

  for (final (name, lat, lon, expected) in cases) {
    test('bearing from $name', () {
      expect(qiblaBearing(lat, lon)!, closeTo(expected, tolerance));
    });
  }

  test('wraps around north into [0, 360)', () {
    // Just east of the Kaaba meridian and south of it: Qibla is just west of
    // north, so the bearing is slightly below 360 (independent value 359.4639).
    expect(qiblaBearing(11.4225, 39.9262)!, closeTo(359.4639, tolerance));
    // Just west of the meridian: slightly above 0 (independent 0.5361).
    expect(qiblaBearing(11.4225, 39.7262)!, closeTo(0.5361, tolerance));
    // Due south and due north of the Kaaba: 0 and 180.
    expect(qiblaBearing(11.4225, 39.8262)!, closeTo(0, tolerance));
    expect(qiblaBearing(31.4225, 39.8262)!, closeTo(180, tolerance));
    for (final (_, lat, lon, _) in cases) {
      final bearing = qiblaBearing(lat, lon)!;
      expect(bearing, inInclusiveRange(0, 359.9999999));
    }
  });

  test('is undefined at the Kaaba, its antipode and for invalid input', () {
    expect(qiblaBearing(kaabaLatitude, kaabaLongitude), isNull);
    expect(qiblaBearing(-kaabaLatitude, kaabaLongitude - 180), isNull);
    expect(qiblaBearing(double.nan, 0), isNull);
    expect(qiblaBearing(91, 0), isNull);
    expect(qiblaBearing(0, 181), isNull);
  });

  test('angle helpers handle the 0/360 seam', () {
    expect(normalizeDegrees(-10), closeTo(350, 1e-9));
    expect(normalizeDegrees(360), 0);
    expect(shortestTurn(350, 10), closeTo(20, 1e-9));
    expect(shortestTurn(10, 350), closeTo(-20, 1e-9));
    expect(
      circularMean([359, 1])!,
      anyOf(closeTo(0, 1e-6), closeTo(360, 1e-6)),
    );
    expect(circularMean([0, 180]), anyOf(isNull, isA<double>()));
    expect(circularMean([90, 90, 90])!, closeTo(90, 1e-9));
  });

  test('alignment uses +-3 degrees to enter and +-5 to leave', () {
    expect(nextAligned(wasAligned: false, errorDegrees: 3.5), isFalse);
    expect(nextAligned(wasAligned: false, errorDegrees: -2.9), isTrue);
    expect(nextAligned(wasAligned: true, errorDegrees: 4.9), isTrue);
    expect(nextAligned(wasAligned: true, errorDegrees: -5.1), isFalse);
  });
}
