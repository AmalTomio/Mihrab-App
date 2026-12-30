import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mihrab/core/network/dio_provider.dart';
import 'package:mihrab/features/location/data/models/prayer_location.dart';
import 'package:mihrab/features/location/data/repositories/location_repository.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/notifications/domain/reminder_prefs.dart';
import 'package:mihrab/features/notifications/presentation/viewmodels/reminder_view_models.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/data/repositories/prayer_timetable_repository.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mihrab/core/time/clock.dart' as clock_lib;

import '../notifications/reminders_test.dart' show FakeAdapter, FakePrefs;
import '../prayer/prayer_test_support.dart';
import 'device_location_service_test.dart' show FakeLocationPlatform;

// Fake responses only. No live API, no real coordinates beyond test fixtures.
Map<String, Object?> _zone(String code, String region) => {
  'country_code': 'MY',
  'status': 'resolved',
  'zone_code': code,
  'region': region,
  'district': region,
  'timezone': 'Asia/Kuala_Lumpur',
  'provider': 'waktu_solat',
};

const _kl = 'WLY01';
const _places = {
  'MY': [Placemark(isoCountryCode: 'MY', administrativeArea: 'Kuala Lumpur')],
  'SG': [Placemark(isoCountryCode: 'SG')],
  'GB': [Placemark(isoCountryCode: 'GB')],
};

class _Memory extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async => values[key] = value;
  @override
  Future<void> remove(String key) async => values.remove(key);
}

class _TimeoutPlatform extends FakeLocationPlatform {
  bool timeout = false;
  @override
  Future<LocationFix> getPosition() async {
    if (timeout) throw TimeoutException('no fix');
    return super.getPosition();
  }
}

class _CountingAdapter extends FakeAdapter {
  int pendingCalls = 0;
  @override
  Future<Map<int, String?>> pending() {
    pendingCalls++;
    return super.pending();
  }
}

void main() {
  late _TimeoutPlatform platform;
  late _Memory store;
  late DateTime now;
  late Map<String, Object?> backend;
  late int backendCalls;
  late ProviderContainer container;

  ProviderContainer make([List<Override> extra = const []]) {
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            backendCalls++;
            handler.resolve(Response(requestOptions: options, data: backend));
          },
        ),
      );
    final c = ProviderContainer(
      overrides: [
        dioProvider.overrideWithValue(dio),
        deviceLocationServiceProvider.overrideWithValue(
          DeviceLocationService(platform),
        ),
        locationPreferencesProvider.overrideWithValue(store),
        clock_lib.clockProvider.overrideWithValue(() => now),
        ...extra,
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  LocationViewModel vm() => container.read(locationViewModelProvider.notifier);
  PrayerLocationState state() =>
      container.read(locationViewModelProvider).requireValue;

  Future<void> travelTo(String country) async {
    platform.places = _places[country]!;
    now = now.add(const Duration(minutes: 16));
    await vm().refresh();
  }

  setUp(() {
    platform = _TimeoutPlatform();
    store = _Memory();
    now = DateTime.utc(2026, 12, 14, 0);
    backend = _zone(_kl, 'Wilayah Persekutuan Kuala Lumpur');
    backendCalls = 0;
    container = make();
  });

  group('mode persistence and migration', () {
    PrayerLocation sg() => PrayerLocation.singapore;

    test(
      'saves an explicit mode next to the legacy flag, no coordinates',
      () async {
        await vm().selectManually(sg());
        final saved = jsonDecode(store.values.values.single) as Map;
        expect(saved['mode'], 'manual');
        expect(saved['manual'], isTrue);
        expect(saved.keys, isNot(contains('latitude')));
        expect(state().mode, LocationMode.manual);

        final relaunch = make();
        final restored = await relaunch.read(locationViewModelProvider.future);
        expect(restored.mode, LocationMode.manual);
      },
    );

    test(
      'legacy manual:true migrates to manual, manual:false to automatic',
      () async {
        final json = sg().toJson();
        store.values[LocationRepository.storageKey] = jsonEncode({
          ...json,
          'manual': true,
        });
        var restored = await make().read(locationViewModelProvider.future);
        expect(restored.mode, LocationMode.manual);

        store.values[LocationRepository.storageKey] = jsonEncode({
          ...json,
          'manual': false,
        });
        restored = await make().read(locationViewModelProvider.future);
        expect(restored.mode, LocationMode.automatic);
        expect(restored.selection?.countryCode, 'SG');
      },
    );

    test(
      'useAutomatic persists automatic mode and applies a fresh fix',
      () async {
        await vm().selectManually(sg());
        await vm().refresh(force: true);
        expect(backendCalls, 0, reason: 'manual mode is never auto-refreshed');
        expect(platform.positionRequests, 0);

        await vm().useAutomatic();
        expect(state().mode, LocationMode.automatic);
        expect(state().selection?.zoneCode, _kl);
        final saved = jsonDecode(store.values.values.single) as Map;
        expect(saved['mode'], 'automatic');
      },
    );
  });

  group('automatic refresh', () {
    test('throttles opens and resumes inside 15 minutes', () async {
      await vm().refresh();
      expect(platform.positionRequests, 1);
      now = now.add(const Duration(minutes: 14));
      await vm().refresh();
      expect(platform.positionRequests, 1);
      now = now.add(const Duration(minutes: 2));
      await vm().refresh(); // resume after the window
      expect(platform.positionRequests, 2);
      await vm().refresh(force: true); // user tap ignores the window
      expect(platform.positionRequests, 3);
    });

    test('concurrent requests are deduplicated', () async {
      await Future.wait([vm().refresh(), vm().refresh(), vm().refresh()]);
      expect(platform.positionRequests, 1);
      expect(backendCalls, 1);
    });

    test('a failed refresh does not start the throttle window', () async {
      platform.permission = LocationPermission.denied;
      await vm().refresh();
      platform.permission = LocationPermission.whileInUse;
      await vm().refresh();
      expect(state().selection?.zoneCode, _kl);
    });

    test('resume never shows the permission dialog', () async {
      platform.permission = LocationPermission.denied;
      await vm().refresh();
      expect(platform.permissionRequests, 0);
      expect(state().issue, PrayerLocationIssue.permissionDenied);
    });
  });

  group('travel and zone changes', () {
    test('zone A to zone B saves the new zone', () async {
      await vm().refresh();
      backend = _zone('SGR01', 'Selangor');
      await travelTo('MY');
      expect(state().selection?.zoneCode, 'SGR01');
      expect(
        (jsonDecode(store.values.values.single) as Map)['zone_code'],
        'SGR01',
      );
    });

    test('Malaysia to Singapore and back', () async {
      await vm().refresh();
      await travelTo('SG');
      expect(state().selection?.countryCode, 'SG');
      expect(state().selection?.zoneCode, isNull);
      await travelTo('MY');
      expect(state().selection?.zoneCode, _kl);
    });

    test(
      'supported to unsupported shows unavailable, no Malaysian fallback',
      () async {
        await vm().refresh();
        await travelTo('GB');
        expect(state().selection, isNull);
        expect(state().issue, PrayerLocationIssue.unsupported);
        expect(store.values, isEmpty);
      },
    );
  });

  group('failures never invent a zone', () {
    test(
      'denied permission keeps the last automatic zone as last known',
      () async {
        await vm().refresh();
        platform.permission = LocationPermission.deniedForever;
        now = now.add(const Duration(minutes: 30));
        await vm().refresh();
        expect(state().selection?.zoneCode, _kl);
        expect(state().isLastConfirmed, isTrue);
        expect(state().issue, PrayerLocationIssue.permissionRestricted);
      },
    );

    test('services off, timeout and wide accuracy keep last known', () async {
      await vm().refresh();
      platform.enabled = false;
      await vm().refresh(force: true);
      expect(state().issue, PrayerLocationIssue.servicesDisabled);
      expect(state().selection?.zoneCode, _kl);

      platform.enabled = true;
      platform.timeout = true;
      await vm().refresh(force: true);
      expect(state().issue, PrayerLocationIssue.positionUnavailable);
      expect(state().isLastConfirmed, isTrue);

      platform.timeout = false;
      platform.fix = (
        latitude: 3.1,
        longitude: 101.6,
        accuracyMeters: 900,
        isPrecise: true,
      );
      await vm().refresh(force: true);
      expect(state().issue, PrayerLocationIssue.ambiguous);
      expect(state().selection?.zoneCode, _kl);
    });

    test('with nothing saved, failure leaves no selection', () async {
      platform.permission = LocationPermission.denied;
      await vm().refresh();
      expect(state().selection, isNull);
      platform.permission = LocationPermission.whileInUse;
      platform.timeout = true;
      await vm().refresh();
      expect(state().selection, isNull);
      expect(store.values, isEmpty);
    });

    test('denied permission never overrides a manual choice', () async {
      await vm().selectManually(PrayerLocation.singapore);
      platform.permission = LocationPermission.denied;
      await vm().refresh();
      await vm().refresh(requestPermission: true);
      expect(state().selection?.countryCode, 'SG');
      expect(state().mode, LocationMode.manual);
      expect(platform.permissionRequests, 0);
    });
  });

  test('a location change cascades to timetable and reminders', () async {
    clock_lib.ensureTimeZonesInitialized();
    final db = memoryDatabase();
    addTearDown(db.close);
    final remote = FakeRemote()
      ..responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026)
      ..responses[(singapore, 2026)] = fixtureTimetable(singapore, 2026);
    final adapter = _CountingAdapter();
    final reminderStore = FakePrefs()
      ..values['reminder_prefs'] = const ReminderPrefs(prayers: {Prayer.fajr})
          .toJson();
    container = make([
      prayerTimetableRepositoryProvider.overrideWithValue(
        PrayerTimetableRepository(
          local: TimetableLocalDataSource(db),
          remote: remote,
          clock: () => now,
        ),
      ),
      notificationAdapterProvider.overrideWithValue(adapter),
      reminderPreferencesProvider.overrideWithValue(reminderStore),
    ]);
    final regions = <TimetableRegion?>[];
    container.listen(
      selectedRegionProvider,
      (_, next) => regions.add(next),
      fireImmediately: true,
    );
    container.listen(reminderSyncProvider, (_, _) {});
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    await vm().refresh();
    await settle();
    expect(remote.calls.map((c) => c.$1), contains(kualaLumpur));
    final before = adapter.pendingCalls;
    expect(before, greaterThan(0));

    await travelTo('SG');
    await settle();
    expect(regions.last, singapore);
    expect(remote.calls.map((c) => c.$1), contains(singapore));
    expect(adapter.pendingCalls, greaterThan(before));
    expect(
      container
          .read(prayerScheduleViewModelProvider)
          .value
          ?.schedule
          ?.location
          .name,
      'Asia/Singapore',
    );
  });
}
