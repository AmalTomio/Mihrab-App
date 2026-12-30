import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/notifications/data/notification_adapter.dart';
import 'package:mihrab/features/notifications/data/reminder_reconciler.dart';
import 'package:mihrab/features/notifications/domain/notification_plan.dart';
import 'package:mihrab/features/notifications/domain/reminder_prefs.dart';
import 'package:mihrab/features/notifications/presentation/viewmodels/reminder_view_models.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../prayer/prayer_test_support.dart';

// Kuala Lumpur is UTC+8: Monday 14 December 2026, 08:00 local.
final monday = DateTime.utc(2026, 12, 14, 0);

PrayerSchedule schedule() => PrayerSchedule([
  fixtureTimetable(kualaLumpur, 2026, to: CalendarDate(2026, 12, 31)),
]);

List<PrayerMoment> momentsAt(PrayerSchedule s, DateTime now) =>
    s.upcomingMoments(now);

const allPrayers = {...Prayer.values};

List<PlannedNotification> plan(
  ReminderPrefs prefs, {
  DateTime? now,
  int cap = maxPendingNotifications,
  CalendarDate? last,
}) {
  final s = schedule();
  final at = now ?? monday;
  return buildNotificationPlan(
    prefs: prefs,
    moments: momentsAt(s, at),
    location: s.location,
    now: at,
    lastCoverageDate: last ?? s.lastDate,
    cap: cap,
  );
}

class FakeAdapter implements NotificationAdapter {
  bool granted = true;
  final Map<int, String?> pendingMap = {};
  int scheduled = 0;
  final cancelled = <int>[];

  @override
  Future<void> initialize(void Function(String? payload) onTap) async {}
  @override
  Future<String?> launchPayload() async => null;
  @override
  Future<bool> permissionGranted() async => granted;
  @override
  Future<bool> requestPermission() async => granted;
  @override
  Future<Map<int, String?>> pending() async => Map.of(pendingMap);
  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pendingMap.remove(id);
  }

  @override
  Future<void> schedule(PlannedNotification n) async {
    scheduled++;
    pendingMap[n.id] = n.payload;
  }
}

class FakePrefs extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

void main() {
  const fajrOnly = ReminderPrefs(prayers: {Prayer.fajr});

  test('everything is off by default and plans nothing', () {
    const prefs = ReminderPrefs();
    expect(prefs.anyEnabled, isFalse);
    expect(plan(prefs), isEmpty);
  });

  test('ids are stable across runs and unique', () {
    final prefs = ReminderPrefs(
      prayers: allPrayers,
      before: true,
      jumuah: true,
      dailyRefresh: true,
      refreshRequired: true,
    );
    final a = plan(prefs), b = plan(prefs);
    expect([for (final n in a) n.id], [for (final n in b) n.id]);
    final ids = {for (final n in a) n.id};
    expect(ids.length, a.length, reason: 'no duplicates');
    expect(ids.every((id) => id >= 0 && id < 0x7fffffff), isTrue);
    // Fajr at-time on 15 Dec 2026 always has the same ID.
    expect(
      notificationId(
        CalendarDate(2026, 12, 15),
        ReminderKind.atTime,
        Prayer.fajr,
      ),
      notificationId(
        CalendarDate(2026, 12, 15),
        ReminderKind.atTime,
        Prayer.fajr,
      ),
    );
    expect(
      notificationId(
        CalendarDate(2026, 12, 15),
        ReminderKind.atTime,
        Prayer.fajr,
      ),
      isNot(
        notificationId(
          CalendarDate(2026, 12, 15),
          ReminderKind.before,
          Prayer.fajr,
        ),
      ),
    );
  });

  test('stays inside the 7 day horizon and never in the past', () {
    final s = schedule();
    final p = plan(ReminderPrefs(prayers: allPrayers, before: true));
    final horizon = DateTime.utc(2026, 12, 20, 16); // 21 Dec 00:00 KL
    for (final n in p) {
      expect(n.time.isAfter(monday), isTrue);
      expect(n.time.isBefore(horizon), isTrue);
      expect(n.time.location, s.location, reason: 'timetable time zone');
    }
    // After Dhuhr only the later prayers of that day remain.
    final late = plan(
      const ReminderPrefs(prayers: {Prayer.fajr, Prayer.dhuhr}),
      now: DateTime.utc(2026, 12, 14, 6), // 14:00 KL
    );
    expect(late.first.time.day, 15);
  });

  test('before offset subtracts the chosen minutes', () {
    final p = plan(
      const ReminderPrefs(
        prayers: {Prayer.fajr},
        atTime: false,
        before: true,
        beforeMinutes: 15,
      ),
    );
    // Fixture Fajr is 05:50, so 14 Dec is past; first is 15 Dec 05:35.
    expect(p.first.kind, ReminderKind.before);
    expect(p.first.time.hour, 5);
    expect(p.first.time.minute, 35);
  });

  test('a before reminder already in the past is skipped', () {
    // 05:45 KL on 15 Dec: Fajr (05:50) is ahead but its 10-minute reminder
    // (05:40) is already past.
    final p = plan(
      const ReminderPrefs(prayers: {Prayer.fajr}, before: true),
      now: DateTime.utc(2026, 12, 14, 21, 45),
    );
    expect(p.first.kind, ReminderKind.atTime);
    expect(p.first.time.hour, 5);
    expect(p.first.time.minute, 50);
  });

  test('Jumu\'ah reminder only on Fridays, before Dhuhr', () {
    final p = plan(const ReminderPrefs(jumuah: true));
    expect(p, hasLength(1));
    expect(p.single.time.weekday, DateTime.friday);
    expect(p.single.time.day, 18);
    // Dhuhr fixture 13:10 minus 30 minutes.
    expect(p.single.time.hour, 12);
    expect(p.single.time.minute, 40);
  });

  test('cap reserves refresh slots, then fills prayers nearest first', () {
    final prefs = ReminderPrefs(
      prayers: allPrayers,
      before: true,
      jumuah: true,
      dailyRefresh: true,
      refreshRequired: true,
    );
    final full = plan(prefs);
    expect(full.length, maxPendingNotifications);
    // Prayers alone exceed the cap, yet both refresh kinds still survive.
    expect(full.any((n) => n.kind == ReminderKind.refreshRequired), isTrue);
    expect(
      full.where((n) => n.kind == ReminderKind.dailyRefresh),
      hasLength(planHorizonDays),
    );

    // Cap 16: 1 refresh-required + 7 daily are reserved, 8 nearest prayer
    // reminders (Fajr at-time and before, 15-18 Dec) fill the rest.
    final small = plan(
      ReminderPrefs(
        prayers: const {Prayer.fajr},
        before: true,
        dailyRefresh: true,
        refreshRequired: true,
      ),
      cap: 16,
    );
    final kinds = [for (final n in small) n.kind];
    expect(small, hasLength(16));
    expect(kinds.where((k) => k == ReminderKind.refreshRequired), hasLength(1));
    expect(kinds.where((k) => k == ReminderKind.dailyRefresh), hasLength(7));
    final prayers = small.where(
      (n) => n.kind == ReminderKind.atTime || n.kind == ReminderKind.before,
    );
    expect(prayers, hasLength(8));

    // A tiny cap keeps refresh-required ahead of daily and drops prayers.
    final tiny = plan(
      ReminderPrefs(
        prayers: const {Prayer.fajr},
        dailyRefresh: true,
        refreshRequired: true,
      ),
      cap: 1,
    );
    expect(tiny.single.kind, ReminderKind.refreshRequired);
  });

  test('refresh-required lands 2 days before coverage ends, in the future', () {
    const prefs = ReminderPrefs(refreshRequired: true);
    final last = CalendarDate(2026, 12, 31);
    var p = plan(prefs, last: last);
    expect(p.single.time.day, 29);
    expect(p.single.time.hour, 10);
    expect(p.single.route, '/prayer');
    // Both the 29th and 30th at 10:00 have passed: the 31st is still ahead.
    p = plan(prefs, last: last, now: DateTime.utc(2026, 12, 30, 4));
    expect(p.single.time.day, 31);
    p = plan(prefs, last: last, now: DateTime.utc(2026, 12, 31, 4));
    expect(p, isEmpty, reason: 'coverage already over: nothing to warn about');
    expect(
      buildNotificationPlan(
        prefs: prefs,
        moments: const [],
        location: schedule().location,
        now: monday,
      ),
      isEmpty,
      reason: 'no data, no warning',
    );
  });

  test('daily refresh reminder follows the chosen time, one per day', () {
    final p = plan(
      const ReminderPrefs(
        dailyRefresh: true,
        dailyRefreshMinutes: 20 * 60 + 30,
      ),
    );
    // 14 Dec 20:30 is still ahead of 08:00, so 7 days from today.
    expect(p, hasLength(7));
    expect(p.every((n) => n.time.hour == 20 && n.time.minute == 30), isTrue);
  });

  test('silent setting is carried to every notification', () {
    expect(
      plan(fajrOnly.copyWith(silent: true)).every((n) => n.silent),
      isTrue,
    );
    expect(plan(fajrOnly).every((n) => !n.silent), isTrue);
  });

  test('payload opens the Prayer route', () {
    expect(routeForPayload(plan(fajrOnly).first.payload), '/prayer');
    expect(routeForPayload('nonsense'), isNull);
    expect(routeForPayload(null), isNull);
  });

  group('reconcile', () {
    final s = schedule();
    Future<List<PlannedNotification>> run(
      ReminderReconciler r,
      ReminderPrefs prefs, {
      List<PrayerMoment>? moments,
    }) => r.reconcile(
      prefs: prefs,
      moments: moments ?? momentsAt(s, monday),
      location: s.location,
      now: monday,
      lastCoverageDate: s.lastDate,
    );

    test('schedules once, then leaves correct notifications alone', () async {
      final adapter = FakeAdapter();
      final r = ReminderReconciler(adapter);
      final first = await run(r, fajrOnly);
      expect(adapter.scheduled, first.length);
      await run(r, fajrOnly);
      expect(adapter.scheduled, first.length, reason: 'no duplicates');
      expect(adapter.cancelled, isEmpty);
    });

    test(
      'a settings change replaces changed ones and cancels stale ones',
      () async {
        final adapter = FakeAdapter();
        final r = ReminderReconciler(adapter);
        await run(r, fajrOnly.copyWith(before: true, atTime: false));
        final before = adapter.pendingMap.length;
        await run(
          r,
          fajrOnly.copyWith(before: true, atTime: false, beforeMinutes: 30),
        );
        expect(adapter.pendingMap.length, before);
        expect(adapter.cancelled, isEmpty, reason: 'same IDs are replaced');
        await run(r, fajrOnly.copyWith(prayers: {Prayer.isha}));
        expect(adapter.cancelled, isNotEmpty);
      },
    );

    test('a location change clears the old location notifications', () async {
      final adapter = FakeAdapter();
      final r = ReminderReconciler(adapter);
      await run(r, fajrOnly);
      expect(adapter.pendingMap, isNotEmpty);
      // New location without timetable data yet: nothing may remain.
      await run(r, fajrOnly, moments: const []);
      expect(adapter.pendingMap, isEmpty);
    });

    test('permission denied schedules nothing and clears pending', () async {
      final adapter = FakeAdapter();
      final r = ReminderReconciler(adapter);
      await run(r, fajrOnly);
      adapter.granted = false;
      final plan = await run(r, fajrOnly);
      expect(plan, isEmpty);
      expect(adapter.pendingMap, isEmpty);
      final fresh = FakeAdapter()..granted = false;
      await run(ReminderReconciler(fresh), fajrOnly);
      expect(fresh.scheduled, 0);
    });

    test('turning everything off clears all', () async {
      final adapter = FakeAdapter();
      final r = ReminderReconciler(adapter);
      await run(r, fajrOnly);
      await run(r, const ReminderPrefs());
      expect(adapter.pendingMap, isEmpty);
    });
  });

  group('preferences', () {
    test('json round trip keeps every choice', () {
      const prefs = ReminderPrefs(
        prayers: {Prayer.fajr, Prayer.maghrib},
        atTime: false,
        before: true,
        beforeMinutes: 30,
        silent: true,
        jumuah: true,
        dailyRefresh: true,
        dailyRefreshMinutes: 7 * 60 + 15,
        refreshRequired: true,
      );
      final back = ReminderPrefs.fromJson(prefs.toJson());
      expect(back.prayers, prefs.prayers);
      expect(back.atTime, isFalse);
      expect(back.beforeMinutes, 30);
      expect(back.silent, isTrue);
      expect(back.dailyRefreshMinutes, 7 * 60 + 15);
      expect(back.refreshRequired, isTrue);
    });

    test('corrupt or invalid data falls back to safe defaults', () {
      expect(ReminderPrefs.fromJson('not json').anyEnabled, isFalse);
      expect(ReminderPrefs.fromJson(null).anyEnabled, isFalse);
      expect(ReminderPrefs.fromJson('{"before_minutes": 7}').beforeMinutes, 10);
    });

    test('view model persists and reloads', () async {
      final store = FakePrefs();
      ProviderContainer make() => ProviderContainer(
        overrides: [reminderPreferencesProvider.overrideWithValue(store)],
      );
      final a = make();
      addTearDown(a.dispose);
      expect(
        (await a.read(reminderPrefsViewModelProvider.future)).anyEnabled,
        isFalse,
      );
      await a
          .read(reminderPrefsViewModelProvider.notifier)
          .edit((p) => p.copyWith(prayers: {Prayer.asr}, beforeMinutes: 15));
      final b = make();
      addTearDown(b.dispose);
      final loaded = await b.read(reminderPrefsViewModelProvider.future);
      expect(loaded.prayers, {Prayer.asr});
      expect(loaded.beforeMinutes, 15);
    });
  });
}
