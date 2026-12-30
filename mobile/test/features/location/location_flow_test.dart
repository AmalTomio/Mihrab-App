import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mihrab/app/app.dart';

import '../../support/app_test_overrides.dart';

import 'package:mihrab/core/network/dio_provider.dart';
import 'package:mihrab/features/location/data/models/prayer_location.dart';
import 'package:mihrab/features/location/data/repositories/location_repository.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'device_location_service_test.dart' show FakeLocationPlatform;

const _resolvedMalaysia = <String, Object?>{
  'country_code': 'MY',
  'status': 'resolved',
  'zone_code': 'WLY01',
  'region': 'Wilayah Persekutuan Kuala Lumpur',
  'district': 'Kuala Lumpur',
  'timezone': 'Asia/Kuala_Lumpur',
  'provider': 'waktu_solat',
};

const _resolvedUnsupported = [
  Placemark(isoCountryCode: 'GB', country: 'United Kingdom'),
];

const _resolvedSingapore = [
  Placemark(isoCountryCode: 'SG', country: 'Singapore'),
];

class _MemoryPreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

class _SystemAppearance extends AppearanceViewModel {
  @override
  Future<AppearancePreference> build() async => AppearancePreference.system;
}

void main() {
  late FakeLocationPlatform platform;
  late _MemoryPreferences preferences;
  late Dio dio;
  late List<RequestOptions> requests;
  late ProviderContainer container;
  late FutureOr<Map<String, Object?>> Function(RequestOptions) respond;

  ProviderContainer makeContainer() => ProviderContainer(
    overrides: [
      onboardingCompletedOverride,
      dioProvider.overrideWithValue(dio),
      deviceLocationServiceProvider.overrideWithValue(
        DeviceLocationService(platform),
      ),
      locationPreferencesProvider.overrideWithValue(preferences),
      appearanceViewModelProvider.overrideWith(_SystemAppearance.new),
    ],
  );

  LocationViewModel notifier() =>
      container.read(locationViewModelProvider.notifier);

  PrayerLocationState current() =>
      container.read(locationViewModelProvider).requireValue;

  setUp(() {
    platform = FakeLocationPlatform();
    preferences = _MemoryPreferences();
    requests = [];
    respond = (_) => _resolvedMalaysia;
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          requests.add(options);
          try {
            final payload = await respond(options);
            handler.resolve(Response(requestOptions: options, data: payload));
          } on DioException catch (error) {
            handler.reject(error);
          }
        },
      ),
    );
    container = makeContainer();
  });

  tearDown(() {
    container.dispose();
    dio.close(force: true);
  });

  test(
    'resolves Malaysia with a POST and persists only timetable data',
    () async {
      await notifier().refresh();
      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.path, 'locations/resolve');
      expect(request.queryParameters, isEmpty);
      expect(request.data['accuracy_meters'], 10);
      expect(current().selection?.zoneCode, 'WLY01');
      expect(current().selection?.areaDescription, 'Kuala Lumpur');
      expect(current().device?.latitude, platform.fix.latitude);
      final saved = jsonDecode(preferences.values.values.single) as Map;
      expect(saved['manual'], isFalse);
      expect(saved.keys, isNot(contains('latitude')));
      expect(saved.keys, isNot(contains('longitude')));
    },
  );

  test(
    'the coarse city name is saved with the zone, never coordinates',
    () async {
      platform.places = const [
        Placemark(
          isoCountryCode: 'MY',
          locality: 'Petaling Jaya',
          administrativeArea: 'Selangor',
        ),
      ];
      await notifier().refresh();
      expect(current().selection?.locality, 'Petaling Jaya');
      // Prayer times still use the official zone from the backend.
      expect(current().selection?.zoneCode, 'WLY01');
      final saved = jsonDecode(preferences.values.values.single) as Map;
      expect(saved['locality'], 'Petaling Jaya');
      expect(saved.keys, isNot(contains('latitude')));
      expect(saved.keys, isNot(contains('longitude')));
    },
  );

  test('a saved automatic selection without a city is upgraded', () async {
    preferences.values[LocationRepository.storageKey] = jsonEncode({
      'country_code': 'MY',
      'zone_code': 'SGR01',
      'region': 'Selangor',
      'area_description': 'Petaling',
      'timezone': 'Asia/Kuala_Lumpur',
      'provider': 'waktu_solat',
      'manual': false,
    });
    platform.places = const [
      Placemark(
        isoCountryCode: 'MY',
        locality: 'Petaling Jaya',
        subAdministrativeArea: 'Petaling',
        administrativeArea: 'Selangor',
      ),
    ];
    await container.read(locationViewModelProvider.future);
    expect(current().selection?.locality, isNull);
    // A fresh launch is never throttled.
    await notifier().refresh();
    expect(current().selection?.locality, 'Petaling Jaya');
    expect(current().selection?.district, 'Petaling');
    final saved = jsonDecode(preferences.values.values.single) as Map;
    expect(saved['locality'], 'Petaling Jaya');
    expect(saved['district'], 'Petaling');
  });

  test('a manual selection is never upgraded from the device', () async {
    preferences.values[LocationRepository.storageKey] = jsonEncode({
      'country_code': 'MY',
      'zone_code': 'SGR01',
      'region': 'Selangor',
      'area_description': 'Gombak',
      'timezone': 'Asia/Kuala_Lumpur',
      'provider': 'waktu_solat',
      'manual': true,
    });
    platform.places = const [
      Placemark(
        isoCountryCode: 'MY',
        locality: 'Petaling Jaya',
        administrativeArea: 'Selangor',
      ),
    ];
    await notifier().refresh();
    expect(current().selection?.locality, isNull);
    expect(current().selection?.zoneCode, 'SGR01');
  });

  test('an older saved selection without a city name still loads', () async {
    preferences.values[LocationRepository.storageKey] = jsonEncode({
      'country_code': 'MY',
      'zone_code': 'SGR01',
      'region': 'Selangor',
      'area_description': 'Gombak',
      'timezone': 'Asia/Kuala_Lumpur',
      'provider': 'waktu_solat',
      'manual': true,
    });
    final saved = await container
        .read(locationRepositoryProvider)
        .readSelection();
    expect(saved?.isManual, isTrue);
    expect(saved?.selection.zoneCode, 'SGR01');
    expect(saved?.selection.locality, isNull);
  });

  test('precise Singapore uses a national timetable without a zone', () async {
    platform.places = _resolvedSingapore;
    await notifier().refresh();
    expect(current().selection, same(PrayerLocation.singapore));
    expect(current().selection?.zoneCode, isNull);
    expect(current().selection?.timezone, 'Asia/Singapore');
    expect(requests, isEmpty);
  });

  test(
    'launch respects denial and explicit detection requests permission',
    () async {
      platform.permission = LocationPermission.denied;
      await notifier().refresh();
      expect(current().issue, PrayerLocationIssue.permissionDenied);
      expect(platform.permissionRequests, 0);

      await notifier().refresh(requestPermission: true);
      expect(platform.permissionRequests, 1);
      expect(current().selection?.zoneCode, 'WLY01');
    },
  );

  test(
    'approximate and conflicting locations require a manual choice',
    () async {
      platform.fix = (
        latitude: 1.3521,
        longitude: 103.8198,
        accuracyMeters: 2200,
        isPrecise: false,
      );
      platform.places = _resolvedSingapore;
      await notifier().refresh();
      expect(current().issue, PrayerLocationIssue.ambiguous);
      expect(current().selection, isNull);

      platform.fix = (
        latitude: 1.3521,
        longitude: 103.8198,
        accuracyMeters: 30,
        isPrecise: true,
      );
      platform.places = const [
        Placemark(isoCountryCode: 'SG'),
        Placemark(isoCountryCode: 'MY'),
      ];
      await notifier().refresh();
      expect(current().issue, PrayerLocationIssue.ambiguous);
      expect(current().device?.isGeocodingAmbiguous, isTrue);
      expect(requests, isEmpty);
    },
  );

  test('unsupported country invalidates the previous automatic zone', () async {
    await notifier().refresh();
    platform.places = _resolvedUnsupported;
    await notifier().refresh(force: true);

    expect(current().device?.countryCode, 'GB');
    expect(current().selection, isNull);
    expect(current().issue, PrayerLocationIssue.unsupported);
    expect(preferences.values, isEmpty);
    expect(requests, hasLength(1));
  });

  test('conflicting Malaysian regions require a manual choice', () async {
    platform.places = const [
      Placemark(isoCountryCode: 'MY', administrativeArea: 'Kuala Lumpur'),
      Placemark(isoCountryCode: 'MY', administrativeArea: 'Selangor'),
    ];

    await notifier().refresh();

    expect(current().issue, PrayerLocationIssue.ambiguous);
    expect(current().selection, isNull);
    expect(requests, isEmpty);
  });

  test(
    'matching Malaysian regions and missing region details are safe',
    () async {
      platform.places = const [
        Placemark(isoCountryCode: 'MY', administrativeArea: 'Kuala Lumpur'),
        Placemark(isoCountryCode: 'MY', administrativeArea: ' kuala   lumpur '),
        Placemark(isoCountryCode: 'MY'),
      ];

      await notifier().refresh();

      expect(current().selection?.zoneCode, 'WLY01');
      expect(requests, hasLength(1));
    },
  );

  test('automatic location accepts 500 m and rejects wider fixes', () async {
    final fix = platform.fix;
    platform.fix = (
      latitude: fix.latitude,
      longitude: fix.longitude,
      accuracyMeters: 500,
      isPrecise: true,
    );
    await notifier().refresh();
    expect(current().selection?.zoneCode, 'WLY01');
    expect(requests, hasLength(1));

    platform.fix = (
      latitude: fix.latitude,
      longitude: fix.longitude,
      accuracyMeters: 500.1,
      isPrecise: true,
    );
    await notifier().refresh(force: true);
    expect(current().issue, PrayerLocationIssue.ambiguous);
    // A wide fix never replaces the zone; the old one is kept as last known.
    expect(current().selection?.zoneCode, 'WLY01');
    expect(current().isLastConfirmed, isTrue);
    expect(requests, hasLength(1));
  });

  test('offline keeps the last zone, labelled as last known', () async {
    await notifier().refresh();
    respond = (options) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Test network disconnected',
      );
    };
    await notifier().refresh(force: true);

    expect(current().issue, PrayerLocationIssue.offline);
    expect(current().selection?.zoneCode, 'WLY01');
    expect(current().isLastConfirmed, isTrue);

    platform.places = const [
      Placemark(isoCountryCode: 'MY', locality: 'Petaling Jaya'),
    ];
    await notifier().refresh(force: true);
    expect(current().selection?.zoneCode, 'WLY01');
    expect(current().isLastConfirmed, isTrue);
  });

  test(
    'backend ambiguity keeps the old zone as last known and the device fix',
    () async {
      await notifier().refresh();
      respond = (_) => {'country_code': 'MY', 'status': 'unresolved'};
      await notifier().refresh(force: true);

      expect(current().issue, PrayerLocationIssue.ambiguous);
      expect(current().selection?.zoneCode, 'WLY01');
      expect(current().isLastConfirmed, isTrue);
      expect(current().device?.countryCode, 'MY');
      expect(preferences.values, isNotEmpty);
    },
  );

  test('malformed coordinate response is an explicit provider error', () async {
    respond = (_) => {..._resolvedMalaysia, 'zone_code': 'fake'};
    await notifier().refresh();

    expect(current().issue, PrayerLocationIssue.providerInvalid);
    expect(current().selection, isNull);
  });

  test(
    'manual selection supersedes an in-flight automatic resolution',
    () async {
      final started = Completer<void>();
      final finish = Completer<Map<String, Object?>>();
      respond = (_) {
        started.complete();
        return finish.future;
      };
      final refresh = notifier().refresh();
      await started.future;
      expect(await notifier().selectManually(PrayerLocation.singapore), isTrue);
      finish.complete(_resolvedMalaysia);
      await refresh;

      expect(current().selection?.countryCode, 'SG');
      expect(current().isManual, isTrue);
      final relaunched = makeContainer();
      addTearDown(relaunched.dispose);
      await relaunched.read(locationViewModelProvider.notifier).refresh();
      final restored = relaunched.read(locationViewModelProvider).requireValue;
      expect(restored.selection?.countryCode, 'SG');
      expect(restored.isManual, isTrue);
      expect(platform.positionRequests, 1);
    },
  );

  test('duplicate provider zones are rejected', () async {
    final zone = {..._resolvedMalaysia, 'area_description': 'Kuala Lumpur'};
    respond = (_) => {
      'country_code': 'MY',
      'coverage': 'available',
      'total': 2,
      'provider': 'waktu_solat',
      'zones': [zone, zone],
    };
    final subscription = container.listen(malaysiaZonesProvider, (_, _) {});
    addTearDown(subscription.close);
    await expectLater(
      container.read(malaysiaZonesProvider.future),
      throwsA(isA<FormatException>()),
    );
  });

  testWidgets('choose Singapore manually and return to the Prayer dashboard', (
    tester,
  ) async {
    platform.permission = LocationPermission.denied;
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MihrabApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose location'));
    await tester.pumpAndSettle();
    expect(find.text('Refresh location'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Singapore'), 250);
    await tester.tap(find.text('Singapore'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Singapore'), findsOneWidget);
    expect(find.text('National · Manual'), findsOneWidget);
    expect(platform.permissionRequests, 0);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  test('L3: fromJson trims locality and ignores an over-long one', () {
    final json = PrayerLocation.singapore.toJson();
    expect(
      PrayerLocation.fromJson({...json, 'locality': '  Bedok  '}).locality,
      'Bedok',
    );
    expect(
      PrayerLocation.fromJson({...json, 'locality': 'x' * 81}).locality,
      isNull,
    );
  });
}
