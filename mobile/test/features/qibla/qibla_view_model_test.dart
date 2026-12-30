import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/qibla/data/heading_source.dart';
import 'package:mihrab/features/qibla/data/qibla_location_source.dart';
import 'package:mihrab/features/qibla/presentation/viewmodels/qibla_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/haptics_view_model.dart';

class _FakeHeading implements HeadingSource {
  final controller = StreamController<HeadingSample>.broadcast();
  @override
  Stream<HeadingSample> watch() => controller.stream;
}

class _FakePlatform implements LocationPlatform {
  _FakePlatform({
    this.permission = LocationPermission.whileInUse,
    this.precise = true,
    this.lat = 3.1390,
    this.lon = 101.6869,
  });
  LocationPermission permission;
  final bool precise;
  double lat, lon;
  @override
  Future<bool> isLocationEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async => permission;
  @override
  Future<LocationFix> getPosition() async =>
      (latitude: lat, longitude: lon, accuracyMeters: 20.0, isPrecise: precise);
  @override
  Future<List<Placemark>> reverseGeocode(double a, double b) =>
      throw StateError('Qibla must never reverse geocode');
}

// A location view model the test can push states into.
class _Loc extends LocationViewModel {
  @override
  Future<PrayerLocationState> build() async => const PrayerLocationState();
  void push(PrayerLocationState next) => state = AsyncData(next);
}

class _Haptics extends HapticsViewModel {
  _Haptics(this.enabled);
  final bool enabled;
  @override
  Future<bool> build() async => enabled;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({ProviderContainer c, _FakeHeading heading, List<int> buzz})> start({
    _FakePlatform? platform,
    bool haptics = true,
    bool withLocation = false,
  }) async {
    final heading = _FakeHeading();
    final buzz = <int>[];
    final c = ProviderContainer(
      overrides: [
        qiblaLocationSourceProvider.overrideWithValue(
          QiblaLocationSource(platform ?? _FakePlatform()),
        ),
        headingSourceProvider.overrideWithValue(heading),
        qiblaHapticProvider.overrideWithValue(() => buzz.add(1)),
        hapticsViewModelProvider.overrideWith(() => _Haptics(haptics)),
        if (withLocation) locationViewModelProvider.overrideWith(_Loc.new),
      ],
    );
    addTearDown(c.dispose);
    addTearDown(heading.controller.close);
    c.listen(qiblaViewModelProvider, (_, _) {});
    await c.read(hapticsViewModelProvider.future);
    await _settle();
    await _settle();
    return (c: c, heading: heading, buzz: buzz);
  }

  Future<void> feed(_FakeHeading h, double degrees, double accuracy) async {
    // Enough samples to flush the smoothing window.
    for (var i = 0; i < 8; i++) {
      h.controller.add(
        HeadingSample(trueHeading: degrees, accuracyDegrees: accuracy),
      );
      await _settle();
    }
  }

  test('bearing comes from the device position, with no heading yet', () async {
    final t = await start();
    final state = t.c.read(qiblaViewModelProvider);
    expect(state.locationStatus, QiblaLocationStatus.ready);
    expect(state.bearing, closeTo(292.54, 0.1));
    // No sensor reading: no live arrow.
    expect(state.liveHeading, isNull);
    expect(state.turnDegrees, isNull);
  });

  test('bearing follows a finished location refresh and a re-grant', () async {
    final platform = _FakePlatform();
    final t = await start(platform: platform, withLocation: true);
    final loc = t.c.read(locationViewModelProvider.notifier) as _Loc;
    await t.c.read(locationViewModelProvider.future);
    expect(t.c.read(qiblaViewModelProvider).bearing, closeTo(292.54, 0.1));

    // The device moves to Greenwich; a refresh starts and then finishes.
    platform
      ..lat = 51.4779
      ..lon = -0.0015;
    loc.push(const PrayerLocationState(isLocating: true));
    await _settle();
    expect(t.c.read(qiblaViewModelProvider).bearing, closeTo(292.54, 0.1));
    loc.push(const PrayerLocationState());
    await _settle();
    await _settle();
    expect(t.c.read(qiblaViewModelProvider).bearing, closeTo(119, 1));

    // Permission revoked, then granted again, then another refresh.
    platform.permission = LocationPermission.denied;
    loc.push(const PrayerLocationState(isLocating: true));
    loc.push(const PrayerLocationState());
    await _settle();
    await _settle();
    expect(
      t.c.read(qiblaViewModelProvider).locationStatus,
      QiblaLocationStatus.permissionDenied,
    );
    platform.permission = LocationPermission.whileInUse;
    loc.push(const PrayerLocationState(isLocating: true));
    loc.push(const PrayerLocationState());
    await _settle();
    await _settle();
    expect(
      t.c.read(qiblaViewModelProvider).locationStatus,
      QiblaLocationStatus.ready,
    );
  });

  test('aligns within 3 degrees, keeps hysteresis and buzzes once', () async {
    final t = await start();
    await feed(t.heading, 292.5, 5);
    expect(t.c.read(qiblaViewModelProvider).aligned, isTrue);
    expect(t.buzz, hasLength(1));

    // 4 degrees off is outside +-3 but inside the +-5 exit band: stays aligned.
    await feed(t.heading, 296.5, 5);
    expect(t.c.read(qiblaViewModelProvider).aligned, isTrue);
    expect(t.buzz, hasLength(1));

    await feed(t.heading, 305, 5);
    expect(t.c.read(qiblaViewModelProvider).aligned, isFalse);

    await feed(t.heading, 292.5, 5);
    expect(t.buzz, hasLength(2));
  });

  test('no buzz when haptics are switched off', () async {
    final t = await start(haptics: false);
    await feed(t.heading, 292.5, 5);
    expect(t.c.read(qiblaViewModelProvider).aligned, isTrue);
    expect(t.buzz, isEmpty);
  });

  test('poor accuracy never claims alignment', () async {
    final t = await start();
    await feed(t.heading, 292.5, 40);
    final state = t.c.read(qiblaViewModelProvider);
    expect(state.quality, HeadingQuality.poor);
    expect(state.aligned, isFalse);
    expect(t.buzz, isEmpty);
  });

  test('smoothing averages across the 359/1 seam', () async {
    final t = await start();
    for (final h in [359.0, 1.0, 359.0, 1.0]) {
      t.heading.controller.add(
        HeadingSample(trueHeading: h, accuracyDegrees: 5),
      );
      await _settle();
    }
    final heading = t.c.read(qiblaViewModelProvider).liveHeading!;
    expect(heading < 1 || heading > 359, isTrue);
  });

  test('sensor errors remove the heading instead of inventing one', () async {
    final t = await start();
    await feed(t.heading, 292.5, 5);
    t.heading.controller.addError(
      const HeadingException(HeadingFailure.unavailable),
    );
    await _settle();
    var state = t.c.read(qiblaViewModelProvider);
    expect(state.headingStatus, QiblaHeadingStatus.unavailable);
    expect(state.liveHeading, isNull);
    expect(state.bearing, isNotNull);

    t.heading.controller.addError(
      const HeadingException(HeadingFailure.permissionDenied),
    );
    await _settle();
    state = t.c.read(qiblaViewModelProvider);
    expect(state.headingStatus, QiblaHeadingStatus.permissionDenied);
  });

  test(
    'invalid true heading clears the live heading, no magnetic fallback',
    () async {
      final t = await start();
      await feed(t.heading, 292.5, 5);
      expect(t.c.read(qiblaViewModelProvider).liveHeading, isNotNull);
      t.heading.controller.addError(
        const HeadingException(HeadingFailure.invalid),
      );
      await _settle();
      final state = t.c.read(qiblaViewModelProvider);
      expect(state.headingStatus, QiblaHeadingStatus.invalid);
      expect(state.liveHeading, isNull);
      expect(state.aligned, isFalse);
      expect(state.bearing, isNotNull);
    },
  );

  test('valid readings after an invalid one recover without stale samples', () async {
    final t = await start();
    await feed(t.heading, 100, 5);
    t.heading.controller.addError(
      const HeadingException(HeadingFailure.invalid),
    );
    await _settle();
    expect(t.buzz, isEmpty);

    // One fresh sample: the window was cleared, so it is not averaged with 100.
    await feed(t.heading, 292.5, 1);
    final state = t.c.read(qiblaViewModelProvider);
    expect(state.headingStatus, QiblaHeadingStatus.live);
    expect(state.liveHeading, closeTo(292.5, 1e-9));
    expect(state.aligned, isTrue);
    expect(t.buzz, hasLength(1));
  });

  test('turn direction: right when heading is below the bearing', () async {
    final t = await start();
    await feed(t.heading, 270, 5);
    expect(t.c.read(qiblaViewModelProvider).turnDegrees, closeTo(22.54, 0.1));
    await feed(t.heading, 300, 5);
    expect(t.c.read(qiblaViewModelProvider).turnDegrees, closeTo(-7.46, 0.1));
  });

  test('denied location gives no bearing', () async {
    final t = await start(
      platform: _FakePlatform(permission: LocationPermission.denied),
    );
    final state = t.c.read(qiblaViewModelProvider);
    expect(state.locationStatus, QiblaLocationStatus.permissionDenied);
    expect(state.bearing, isNull);
  });

  test('approximate location is flagged but still gives a bearing', () async {
    final t = await start(platform: _FakePlatform(precise: false));
    final state = t.c.read(qiblaViewModelProvider);
    expect(state.isApproximate, isTrue);
    expect(state.bearing, isNotNull);
  });

  test('standing at the Kaaba is reported as undefined', () async {
    final t = await start(platform: _FakePlatform(lat: 21.4225, lon: 39.8262));
    final state = t.c.read(qiblaViewModelProvider);
    expect(state.locationStatus, QiblaLocationStatus.unavailable);
    expect(state.bearing, isNull);
  });

  group('heading events', () {
    test('parse valid and reject invalid readings', () {
      final ok = parseHeadingEvent({'true_heading': 90.0, 'accuracy': 12.0})!;
      expect(ok.trueHeading, 90);
      expect(ok.accuracyDegrees, 12);
      expect(
        parseHeadingEvent({'true_heading': 90.0, 'accuracy': -1.0}),
        isNull,
      );
      expect(
        parseHeadingEvent({'true_heading': -1.0, 'accuracy': 5.0}),
        isNull,
      );
      expect(
        parseHeadingEvent({'true_heading': double.nan, 'accuracy': 5.0}),
        isNull,
      );
      expect(
        parseHeadingEvent({'true_heading': 400.0, 'accuracy': 5.0}),
        isNull,
      );
      expect(parseHeadingEvent('nonsense'), isNull);
      expect(parseHeadingEvent({'accuracy': 5.0}), isNull);
    });

    test('event channel drops invalid events and maps errors', () async {
      const channel = EventChannel('mihrab/heading');
      TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
          .setMockStreamHandler(
            channel,
            MockStreamHandler.inline(
              onListen: (_, events) {
                events.success({'true_heading': 10.0, 'accuracy': 4.0});
                events.success({'true_heading': 20.0, 'accuracy': -1.0});
                events.error(code: 'heading_unavailable');
                events.endOfStream();
              },
            ),
          );
      addTearDown(
        () => TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
            .setMockStreamHandler(channel, null),
      );
      final samples = <HeadingSample>[];
      final errors = <Object>[];
      final done = Completer<void>();
      EventChannelHeadingSource().watch().listen(
        samples.add,
        onError: errors.add,
        onDone: done.complete,
      );
      await done.future;
      expect(samples.map((s) => s.trueHeading), [10.0]);
      // The invalid reading and the platform error both surface as errors.
      expect(errors, hasLength(2));
      expect(
        (errors.first as HeadingException).failure,
        HeadingFailure.invalid,
      );
      expect(
        (errors.last as HeadingException).failure,
        HeadingFailure.unavailable,
      );
    });
  });
}
