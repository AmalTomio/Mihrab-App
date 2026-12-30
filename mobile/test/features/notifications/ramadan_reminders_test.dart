import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/notifications/data/reminder_reconciler.dart';
import 'package:mihrab/features/notifications/domain/notification_plan.dart';
import 'package:mihrab/features/notifications/domain/reminder_prefs.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_schedule.dart';

import '../journal/journal_test_support.dart';
import '../prayer/prayer_test_support.dart';
import 'reminders_test.dart' show FakeAdapter;

// 15 Feb 2027 08:00 in Kuala Lumpur (UTC+8). Ramadan starts 18 Feb.
final feb15 = DateTime.utc(2027, 2, 15, 0);

PrayerSchedule ramadanSchedule({bool imsak = true}) =>
    PrayerSchedule([ramadanTimetable(withImsak: imsak)]);

List<PlannedNotification> plan(
  ReminderPrefs prefs, {
  PrayerSchedule? schedule,
  int cap = maxPendingNotifications,
  DateTime? now,
}) {
  final s = schedule ?? ramadanSchedule();
  final at = now ?? feb15;
  return buildNotificationPlan(
    prefs: prefs,
    moments: s.upcomingMoments(at),
    location: s.location,
    now: at,
    fastingMoments: upcomingFastingMoments(s, at),
    cap: cap,
  );
}

void main() {
  const both = ReminderPrefs(sahur: true, iftar: true);

  test('off by default; nothing planned without opt-in', () {
    expect(const ReminderPrefs().sahur, isFalse);
    expect(
      plan(const ReminderPrefs(prayers: {Prayer.fajr})).where(
        (n) => n.kind == ReminderKind.sahur || n.kind == ReminderKind.iftar,
      ),
      isEmpty,
    );
  });

  test('Sahur and Iftar exist only on official Ramadan dates', () {
    final p = plan(both);
    // Horizon is 15..21 Feb; Ramadan days are 18, 19, 20, 21.
    expect(p.where((n) => n.kind == ReminderKind.iftar), hasLength(4));
    expect(p.where((n) => n.kind == ReminderKind.sahur), hasLength(4));
    expect(p.every((n) => n.time.day >= 18), isTrue);
    final sahur = p.firstWhere((n) => n.kind == ReminderKind.sahur);
    // Imsak 05:40 minus the 30 minute lead.
    expect((sahur.time.hour, sahur.time.minute), (5, 10));
    expect(sahur.body, contains('Imsak'));
    final iftar = p.firstWhere((n) => n.kind == ReminderKind.iftar);
    expect((iftar.time.hour, iftar.time.minute), (19, 10));
  });

  test('without official Imsak the Sahur text says Fajr is used', () {
    final p = plan(both, schedule: ramadanSchedule(imsak: false));
    final sahur = p.firstWhere((n) => n.kind == ReminderKind.sahur);
    expect((sahur.time.hour, sahur.time.minute), (5, 20));
    expect(sahur.body, contains('Imsak not provided'));
  });

  test('no Ramadan dates in the window means no reminders', () {
    final p = plan(both, now: DateTime.utc(2027, 3, 25, 0));
    expect(p.where((n) => n.kind == ReminderKind.sahur), isEmpty);
    expect(p.where((n) => n.kind == ReminderKind.iftar), isEmpty);
  });

  test('no official Hijri data (Singapore style) plans nothing', () {
    final s = PrayerSchedule([
      fixtureTimetable(singapore, 2027, from: CalendarDate(2027, 2, 1)),
    ]);
    expect(upcomingFastingMoments(s, feb15), isEmpty);
  });

  test('nearest items win a tight cap, Ramadan included (H1)', () {
    final prefs = ReminderPrefs(
      prayers: {...Prayer.values},
      sahur: true,
      iftar: true,
    );
    // 18 Feb 00:00 in Kuala Lumpur: the first Ramadan day.
    final day1 = DateTime.utc(2027, 2, 17, 16);
    final full = plan(prefs, cap: 100, now: day1);
    final p = plan(prefs, cap: 10, now: day1);
    expect(p, hasLength(10));
    // Exactly the 10 earliest items of the uncapped plan survive.
    expect(p.map((n) => n.id), full.take(10).map((n) => n.id));
    // Tonight's Ramadan items are kept; the farthest item is dropped.
    expect(p.any((n) => n.kind == ReminderKind.sahur), isTrue);
    expect(p.any((n) => n.kind == ReminderKind.iftar), isTrue);
    expect(p.map((n) => n.id), isNot(contains(full.last.id)));
    expect(
      plan(prefs, cap: 45).any((n) => n.kind == ReminderKind.iftar),
      isTrue,
    );
  });

  test('Jumu\'ah and a 30 minute before-Dhuhr do not fire together (L7)', () {
    // 18 Dec 2026 is a Friday.
    final s = PrayerSchedule([
      fixtureTimetable(kualaLumpur, 2026, to: CalendarDate(2026, 12, 31)),
    ]);
    final now = DateTime.utc(2026, 12, 14, 0);
    List<PlannedNotification> build(int minutes) => buildNotificationPlan(
      prefs: ReminderPrefs(
        prayers: const {Prayer.dhuhr},
        atTime: false,
        before: true,
        beforeMinutes: minutes,
        jumuah: true,
      ),
      moments: s.upcomingMoments(now),
      location: s.location,
      now: now,
    );
    bool fridayBefore(List<PlannedNotification> p) =>
        p.any((n) => n.kind == ReminderKind.before && n.time.day == 18);
    expect(fridayBefore(build(30)), isFalse);
    expect(build(30).any((n) => n.kind == ReminderKind.jumuah), isTrue);
    expect(fridayBefore(build(10)), isTrue, reason: 'different moment is kept');
    // Non-Fridays keep their 30 minute reminder.
    expect(build(30).any((n) => n.kind == ReminderKind.before), isTrue);
  });

  test('payload changes when the wording changes (M6)', () {
    PlannedNotification make(String body) => PlannedNotification(
      id: 1,
      kind: ReminderKind.atTime,
      time: ramadanSchedule().upcomingMoments(feb15).first.time,
      title: 'Fajr',
      body: body,
      silent: false,
    );
    expect(make('a').payload, make('a').payload);
    expect(make('a').payload, isNot(make('b').payload));
    expect(routeForPayload(make('a').payload), '/prayer');
  });

  group('reconcile', () {
    final s = ramadanSchedule();
    Future<List<PlannedNotification>> run(
      ReminderReconciler r,
      ReminderPrefs prefs, {
      void Function(Object, StackTrace)? onError,
    }) => r.reconcile(
      prefs: prefs,
      moments: s.upcomingMoments(feb15),
      location: s.location,
      now: feb15,
      fastingMoments: upcomingFastingMoments(s, feb15),
      onError: onError,
    );

    test('foreign pending notifications are never cancelled (L6)', () async {
      final adapter = FakeAdapter()..pendingMap[999999999] = 'other-feature|1';
      await run(ReminderReconciler(adapter), const ReminderPrefs());
      expect(adapter.pendingMap.containsKey(999999999), isTrue);
      expect(adapter.cancelled, isEmpty);
    });

    test('stale Mihrab reminders are still cancelled', () async {
      final adapter = FakeAdapter()..pendingMap[5] = '/prayer|1|0|x';
      await run(ReminderReconciler(adapter), const ReminderPrefs());
      expect(adapter.cancelled, [5]);
    });

    test('one failing schedule does not stop the others (M5)', () async {
      final adapter = _FlakyAdapter();
      final errors = <Object>[];
      final plan = await run(
        ReminderReconciler(adapter),
        both,
        onError: (e, _) => errors.add(e),
      );
      expect(errors, hasLength(1));
      expect(adapter.pendingMap.length, plan.length - 1);
    });
  });
}

// Fails on the first schedule call only.
class _FlakyAdapter extends FakeAdapter {
  bool _failed = false;

  @override
  Future<void> schedule(PlannedNotification n) async {
    if (!_failed) {
      _failed = true;
      throw StateError('time already passed');
    }
    await super.schedule(n);
  }
}
