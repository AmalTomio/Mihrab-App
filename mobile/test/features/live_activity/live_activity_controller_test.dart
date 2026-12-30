import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/time/clock.dart';
import 'package:mihrab/features/live_activity/presentation/viewmodels/live_activity_controller.dart';
import 'package:mihrab/features/live_activity/presentation/viewmodels/live_activity_preference.dart';
import 'package:mihrab/features/location/data/models/prayer_location.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_schedule.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../prayer/prayer_test_support.dart';

class _Prefs extends Fake implements SharedPreferencesAsync {
  final values = <String, bool>{};
  @override
  Future<bool?> getBool(String key) async => values[key];
  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;
}

class _Schedule extends PrayerScheduleViewModel {
  @override
  Future<ScheduleState> build() async =>
      ScheduleState(region: ref.watch(selectedRegionProvider));
}

// A schedule state that is not settled for the selected location yet: either
// left over from before a region was chosen, or a first load still waiting.
class _UnsettledSchedule extends PrayerScheduleViewModel {
  _UnsettledSchedule({required this.stale});
  final bool stale;
  @override
  Future<ScheduleState> build() async => stale
      ? const ScheduleState()
      : ScheduleState(
          region: ref.watch(selectedRegionProvider),
          refreshing: true,
        );
}

// Data has loaded but the derived upcoming list has not caught up yet.
class _LaggingSchedule extends PrayerScheduleViewModel {
  @override
  Future<ScheduleState> build() async => ScheduleState(
    schedule: PrayerSchedule([fixtureTimetable(kualaLumpur, 2026)]),
    region: ref.watch(selectedRegionProvider),
  );
}

class _Moments extends Notifier<List<PrayerMoment>> {
  @override
  List<PrayerMoment> build() => const [];
  void set(List<PrayerMoment> value) => state = value;
}

final _moments = NotifierProvider<_Moments, List<PrayerMoment>>(_Moments.new);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('mihrab/live_activity');
  late List<MethodCall> calls;
  late Map<String, Object?> capabilities;
  late String scheduleResult;
  late DateTime now;
  late _Prefs prefs;
  late FakeLocation location;
  late ProviderContainer container;

  PrayerMoment asrIn(Duration d) => PrayerMoment(
    Prayer.asr,
    tz.TZDateTime.from(now.add(d), tz.UTC),
    const CalendarDate(2026, 12, 14),
  );

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  setUp(() async {
    ensureTimeZonesInitialized();
    now = DateTime.utc(2026, 12, 14, 8);
    calls = [];
    capabilities = {
      'supported': true,
      'enabled': true,
      'scheduled_start': true,
    };
    scheduleResult = 'scheduled';
    prefs = _Prefs();
    location = FakeLocation(locationFor(kualaLumpur));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'capabilities' => capabilities,
            'schedule' => scheduleResult,
            _ => null,
          };
        });
    container = ProviderContainer(
      overrides: [
        liveActivityPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        locationViewModelProvider.overrideWith(() => location),
        prayerScheduleViewModelProvider.overrideWith(_Schedule.new),
        upcomingPrayersProvider(2).overrideWith((ref) => ref.watch(_moments)),
      ],
    );
    addTearDown(container.dispose);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  List<MethodCall> schedules() =>
      calls.where((c) => c.method == 'schedule').toList();

  Future<void> start(List<PrayerMoment> moments) async {
    container.read(_moments.notifier).set(moments);
    container.read(liveActivityControllerProvider);
    await container.read(liveActivitiesEnabledProvider.future);
    await container.read(locationViewModelProvider.future);
    await container.read(prayerScheduleViewModelProvider.future);
    await settle();
  }

  test(
    'window boundaries: 60:00 inside, 59:59 inside, 60:01 outside, 0 done',
    () {
      final prayer = now.add(const Duration(hours: 2));
      expect(
        untilLiveActivityWindow(
          prayer.subtract(const Duration(minutes: 60)),
          prayer,
        ),
        Duration.zero,
      );
      expect(
        untilLiveActivityWindow(
              prayer.subtract(const Duration(minutes: 59, seconds: 59)),
              prayer,
            ) <=
            Duration.zero,
        isTrue,
      );
      expect(
        untilLiveActivityWindow(
          prayer.subtract(const Duration(minutes: 60, seconds: 1)),
          prayer,
        ),
        const Duration(seconds: 1),
      );
      expect(
        untilLiveActivityWindow(prayer, prayer),
        const Duration(minutes: -60),
      );
    },
  );

  test('schedules only the next prayer, with the native arguments', () async {
    final next = asrIn(const Duration(minutes: 90));
    await start([next, asrIn(const Duration(hours: 5))]);
    final sent = schedules();
    expect(sent, hasLength(1));
    expect(sent.single.arguments, {
      'prayer_key': 'asr',
      'prayer_name': 'Asr',
      'location_label': 'Wilayah Persekutuan Kuala Lumpur',
      'alert_title': 'Asr in 1 hour',
      'stale_label': 'Asr time',
      'alert_body': 'Wilayah Persekutuan Kuala Lumpur',
      'prayer_time_epoch_ms': next.time.millisecondsSinceEpoch,
    });
  });

  test('same prayer and location is not sent twice (dedupe)', () async {
    await start([asrIn(const Duration(minutes: 90))]);
    await container.read(liveActivityControllerProvider.notifier).sync();
    await container.read(liveActivityControllerProvider.notifier).sync();
    expect(schedules(), hasLength(1));
  });

  test('disabling cancels; re-enabling schedules again', () async {
    await start([asrIn(const Duration(minutes: 90))]);
    await container.read(liveActivitiesEnabledProvider.notifier).set(false);
    await settle();
    expect(calls.where((c) => c.method == 'cancelAll'), hasLength(1));
    await container.read(liveActivitiesEnabledProvider.notifier).set(true);
    await settle();
    expect(schedules(), hasLength(2));
  });

  test('location change sends a new request', () async {
    await start([asrIn(const Duration(minutes: 90))]);
    location.choose(locationFor(singapore));
    await settle();
    final sent = schedules();
    expect(sent, hasLength(2));
    expect((sent.last.arguments as Map)['location_label'], 'Singapore');
  });

  test('label uses "City, State" and a label-only change resends', () async {
    PrayerLocation withCity(String? city) => PrayerLocation.fromJson({
      ...locationFor(kualaLumpur).toJson(),
      'region': 'Selangor',
      'locality': ?city,
    });
    await start([asrIn(const Duration(minutes: 90))]);
    location.choose(withCity(null));
    await settle();
    expect((schedules().last.arguments as Map)['location_label'], 'Selangor');
    location.choose(withCity('Petaling Jaya'));
    await settle();
    final count = schedules().length;
    expect(
      (schedules().last.arguments as Map)['location_label'],
      'Petaling Jaya, Selangor',
    );
    // The same label again is not a duplicate.
    await container.read(liveActivityControllerProvider.notifier).sync();
    expect(schedules(), hasLength(count));
  });

  test(
    'no selected location or no data cancels instead of scheduling',
    () async {
      await start(const []);
      expect(schedules(), isEmpty);
      expect(calls.where((c) => c.method == 'cancelAll'), hasLength(1));
    },
  );

  test('a loaded schedule whose upcoming list lags never cancels', () async {
    container = ProviderContainer(
      overrides: [
        liveActivityPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        locationViewModelProvider.overrideWith(() => location),
        prayerScheduleViewModelProvider.overrideWith(_LaggingSchedule.new),
        upcomingPrayersProvider(2).overrideWith((ref) => ref.watch(_moments)),
      ],
    );
    addTearDown(container.dispose);
    await start(const []);
    expect(calls.where((c) => c.method == 'cancelAll'), isEmpty);
  });

  for (final stale in [true, false]) {
    test('an unsettled schedule at launch never cancels '
        '(${stale ? 'previous region' : 'first load'})', () async {
      container = ProviderContainer(
        overrides: [
          liveActivityPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          locationViewModelProvider.overrideWith(() => location),
          prayerScheduleViewModelProvider.overrideWith(
            () => _UnsettledSchedule(stale: stale),
          ),
          upcomingPrayersProvider(2).overrideWith((ref) => ref.watch(_moments)),
        ],
      );
      addTearDown(container.dispose);
      await start(const []);
      expect(calls.where((c) => c.method == 'cancelAll'), isEmpty);
      expect(schedules(), isEmpty);
    });
  }

  test('unsupported or disabled-by-system devices are not scheduled', () async {
    capabilities = {
      'supported': true,
      'enabled': false,
      'scheduled_start': true,
    };
    await start([asrIn(const Duration(minutes: 30))]);
    expect(schedules(), isEmpty);
  });

  test('too_early arms a retry for when the window opens', () async {
    scheduleResult = 'too_early';
    await start([asrIn(const Duration(minutes: 61))]);
    final before = schedules().length;
    expect(before, greaterThanOrEqualTo(1));
    // Not deduped after too_early: a later sync (e.g. app resume) asks again.
    await container.read(liveActivityControllerProvider.notifier).sync();
    expect(schedules(), hasLength(before + 1));
  });
}
