import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mihrab/features/location/data/models/device_location.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';

// Create a pretend device so our tests do not need real GPS
// or an internet connection.
class FakeLocationPlatform implements LocationPlatform {
  bool enabled = true;

  LocationPermission permission = LocationPermission.whileInUse;

  LocationPermission requestedPermission = LocationPermission.whileInUse;

  int permissionRequests = 0;
  int positionRequests = 0;

  // These are example coordinates used only during testing.
  LocationFix fix = (
    latitude: 3.139,
    longitude: 101.6869,
    accuracyMeters: 10.0,
    isPrecise: true,
  );

  List<Placemark> places = const [
    Placemark(
      isoCountryCode: 'MY',
      country: 'Malaysia',
      locality: 'Kuala Lumpur',
      administrativeArea: 'Kuala Lumpur',
    ),
  ];

  @override
  Future<bool> isLocationEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    return requestedPermission;
  }

  @override
  Future<LocationFix> getPosition() async {
    positionRequests++;
    return fix;
  }

  @override
  Future<List<Placemark>> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    return places;
  }
}

void main() {
  late FakeLocationPlatform platform;
  late DeviceLocationService service;

  // Give every test a fresh pretend location service.
  setUp(() {
    platform = FakeLocationPlatform();
    service = DeviceLocationService(platform);
  });

  // TEST 1: Detect a Malaysian location successfully.
  test('detects Malaysia', () async {
    final location = await service.detectLocation();

    expect(location.countryCode, 'MY');
    expect(location.isMalaysia, isTrue);
    expect(location.isSupported, isTrue);
    // The city equals the state here, so it counts as missing.
    expect(location.locality, isNull);
  });

  group('city and district from placemarks', () {
    Future<DeviceLocation> detect(List<Placemark> places) {
      platform.places = places;
      return service.detectLocation();
    }

    test('uses the locality and keeps the district', () async {
      final location = await detect(const [
        Placemark(
          isoCountryCode: 'MY',
          locality: ' Petaling Jaya ',
          subLocality: 'Seksyen 13',
          subAdministrativeArea: 'Petaling',
          administrativeArea: 'Selangor',
        ),
      ]);
      expect(location.locality, 'Petaling Jaya');
      expect(location.district, 'Petaling');
    });

    test('never uses a neighbourhood as the city', () async {
      final location = await detect(const [
        Placemark(
          isoCountryCode: 'MY',
          name: 'Jalan 1',
          thoroughfare: 'Jalan 1',
          subLocality: 'Seksyen 13',
          subAdministrativeArea: 'Petaling',
          administrativeArea: 'Selangor',
        ),
      ]);
      expect(location.locality, isNull);
      expect(location.district, 'Petaling');
    });

    test('finds the locality in a later placemark', () async {
      final location = await detect(const [
        Placemark(isoCountryCode: 'MY', administrativeArea: 'Selangor'),
        Placemark(
          isoCountryCode: 'MY',
          locality: 'Shah Alam',
          administrativeArea: 'Selangor',
        ),
      ]);
      expect(location.locality, 'Shah Alam');
    });

    test('a locality equal to the state is missing', () async {
      final location = await detect(const [
        Placemark(
          isoCountryCode: 'MY',
          locality: ' selangor  ',
          administrativeArea: 'Selangor Darul Ehsan',
        ),
      ]);
      expect(location.locality, isNull);
    });

    test("a locality equal to Johor Darul Ta'zim is missing", () async {
      for (final apostrophe in ["'", '’']) {
        final location = await detect([
          Placemark(
            isoCountryCode: 'MY',
            locality: 'Johor',
            administrativeArea: 'Johor Darul Ta${apostrophe}zim',
          ),
        ]);
        expect(location.locality, isNull, reason: apostrophe);
      }
    });

    test('conflicting administrative areas stay ambiguous', () async {
      final location = await detect(const [
        Placemark(
          isoCountryCode: 'MY',
          locality: 'Sepang',
          administrativeArea: 'Selangor',
        ),
        Placemark(isoCountryCode: 'MY', administrativeArea: 'Negeri Sembilan'),
      ]);
      expect(location.isGeocodingAmbiguous, isTrue);
    });
  });

  // TEST 2: Detect Singapore without using Malaysian zones.
  test('detects Singapore', () async {
    platform.fix = (
      latitude: 1.3521,
      longitude: 103.8198,
      accuracyMeters: 10.0,
      isPrecise: true,
    );

    platform.places = const [
      Placemark(
        isoCountryCode: 'SG',
        country: 'Singapore',
        locality: 'Singapore',
      ),
    ];

    final location = await service.detectLocation();

    expect(location.isSingapore, isTrue);
    expect(location.isMalaysia, isFalse);
    expect(location.isSupported, isTrue);
  });

  // TEST 3: Recognize other countries without pretending
  // that their prayer timetable is supported.
  test('recognizes unsupported countries', () async {
    platform.places = const [
      Placemark(isoCountryCode: 'GB', country: 'United Kingdom'),
    ];

    final location = await service.detectLocation();

    expect(location.countryCode, 'GB');
    expect(location.isSupported, isFalse);
  });

  // TEST 4: Stop when location services are switched off.
  test('handles disabled location services', () async {
    platform.enabled = false;

    await expectLater(
      service.detectLocation(),
      throwsA(
        isA<DeviceLocationException>().having(
          (error) => error.failure,
          'failure',
          LocationFailure.servicesDisabled,
        ),
      ),
    );

    expect(platform.positionRequests, 0);
  });

  // TEST 5: Do not repeatedly request permission automatically.
  test('handles denied permission', () async {
    platform.permission = LocationPermission.denied;

    await expectLater(
      service.detectLocation(),
      throwsA(
        isA<DeviceLocationException>().having(
          (error) => error.failure,
          'failure',
          LocationFailure.permissionDenied,
        ),
      ),
    );

    expect(platform.permissionRequests, 0);
    expect(platform.positionRequests, 0);
  });

  // TEST 6: Ask for permission when the user allows it.
  test('requests permission explicitly', () async {
    platform.permission = LocationPermission.denied;

    final location = await service.detectLocation(requestPermission: true);

    expect(location.isSupported, isTrue);
    expect(platform.permissionRequests, 1);
  });

  // TEST 7: Respect a permanently denied permission.
  test('handles permanently denied permission', () async {
    platform.permission = LocationPermission.deniedForever;

    await expectLater(
      service.detectLocation(requestPermission: true),
      throwsA(
        isA<DeviceLocationException>().having(
          (error) => error.failure,
          'failure',
          LocationFailure.permissionDeniedForever,
        ),
      ),
    );

    expect(platform.permissionRequests, 0);
  });

  // TEST 8: Never guess the country when geocoding fails
  // to find a matching location.
  test('handles empty geocoding result', () async {
    platform.places = [];

    await expectLater(
      service.detectLocation(),
      throwsA(
        isA<DeviceLocationException>().having(
          (error) => error.failure,
          'failure',
          LocationFailure.countryUnavailable,
        ),
      ),
    );
  });

  // TEST 9: Preserve reduced location accuracy information.
  test('preserves approximate location accuracy', () async {
    platform.fix = (
      latitude: 3.139,
      longitude: 101.6869,
      accuracyMeters: 3000.0,
      isPrecise: false,
    );

    final location = await service.detectLocation();

    expect(location.isPrecise, isFalse);
    expect(location.accuracyMeters, 3000.0);
  });

  // TEST 10: Reject impossible coordinates.
  test('rejects invalid GPS coordinates', () async {
    platform.fix = (
      latitude: 91.0,
      longitude: 101.6869,
      accuracyMeters: 10.0,
      isPrecise: true,
    );

    await expectLater(
      service.detectLocation(),
      throwsA(
        isA<DeviceLocationException>().having(
          (error) => error.failure,
          'failure',
          LocationFailure.invalidPosition,
        ),
      ),
    );
  });
}
