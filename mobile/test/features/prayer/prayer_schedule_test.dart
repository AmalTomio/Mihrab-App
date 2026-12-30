import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/dashboard_snapshot.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_schedule.dart';
import 'package:timezone/timezone.dart' as tz;

import 'prayer_test_support.dart';

// Kuala Lumpur is UTC+8 all year, so 05:50 local is 21:50 UTC the day before.
DateTime kl(int y, int m, int d, int h, [int min = 0, int s = 0]) =>
    DateTime.utc(y, m, d, h - 8, min, s);

void main() {
  final schedule = PrayerSchedule([
    fixtureTimetable(
      kualaLumpur,
      2026,
      from: CalendarDate(2026, 12, 1),
      to: CalendarDate(2026, 12, 31),
    ),
    fixtureTimetable(
      kualaLumpur,
      2027,
      from: CalendarDate(2027, 1, 1),
      to: CalendarDate(2027, 1, 10),
    ),
  ]);

  group('countdown boundaries', () {
    test('before Fajr the next prayer is today\'s Fajr', () {
      final status = schedule.statusAt(kl(2026, 12, 14, 4))!;
      expect(status.current, isNull);
      expect(status.next!.prayer, Prayer.fajr);
      expect(status.next!.date, CalendarDate(2026, 12, 14));
    });

    test('one second before Fajr is still next, exactly Fajr is current', () {
      expect(
        schedule.statusAt(kl(2026, 12, 14, 5, 49, 59))!.next!.prayer,
        Prayer.fajr,
      );
      final at = schedule.statusAt(kl(2026, 12, 14, 5, 50))!;
      expect(at.current, Prayer.fajr);
      expect(at.next!.prayer, Prayer.dhuhr);
    });

    test('after sunrise no prayer is current until Dhuhr', () {
      expect(schedule.statusAt(kl(2026, 12, 14, 7))!.current, isNull);
      expect(
        schedule.statusAt(kl(2026, 12, 14, 13, 10))!.current,
        Prayer.dhuhr,
      );
    });

    test('after Isha the next prayer is tomorrow\'s Fajr', () {
      final status = schedule.statusAt(kl(2026, 12, 14, 21))!;
      expect(status.current, Prayer.isha);
      expect(status.next!.prayer, Prayer.fajr);
      expect(status.next!.date, CalendarDate(2026, 12, 15));
      expect(status.next!.time.hour, 5);
    });

    test('the next boundary is a prayer time, or midnight after Isha', () {
      expect(schedule.nextBoundary(kl(2026, 12, 14, 12)).hour, 13);
      final midnight = schedule.nextBoundary(kl(2026, 12, 14, 21));
      expect(midnight.day, 15);
      expect(midnight.hour, 0);
    });
  });

  group('midnight and day rollover', () {
    test('23:59:59 is the old day and 00:00:00 is the new day', () {
      expect(
        schedule.localDate(kl(2026, 12, 14, 23, 59, 59)),
        CalendarDate(2026, 12, 14),
      );
      expect(
        schedule.localDate(kl(2026, 12, 15, 0)),
        CalendarDate(2026, 12, 15),
      );
    });

    test('just after midnight the previous Isha is not today\'s current', () {
      final status = schedule.statusAt(kl(2026, 12, 15, 0, 0, 1))!;
      expect(status.today, CalendarDate(2026, 12, 15));
      expect(status.current, isNull);
      expect(status.next!.prayer, Prayer.fajr);
    });
  });

  group('timezone independence', () {
    test('results do not change with the device zone', () {
      final instant = DateTime.utc(2026, 12, 14, 16, 30); // 00:30 on 15th KL
      final before = schedule.localDate(instant);
      final original = tz.local;
      addTearDown(() => tz.setLocalLocation(original));
      tz.setLocalLocation(tz.getLocation('America/New_York'));
      expect(schedule.localDate(instant), before);
      expect(before, CalendarDate(2026, 12, 15));
      tz.setLocalLocation(tz.getLocation('Pacific/Auckland'));
      expect(schedule.statusAt(instant)!.today, CalendarDate(2026, 12, 15));
      expect(schedule.location.name, 'Asia/Kuala_Lumpur');
    });

    test('a Singapore schedule uses Asia/Singapore', () {
      final sg = PrayerSchedule([fixtureTimetable(singapore, 2026)]);
      expect(sg.location.name, 'Asia/Singapore');
    });
  });

  group('year transition', () {
    test('Isha on 31 December rolls to Fajr on 1 January when published', () {
      final status = schedule.statusAt(kl(2026, 12, 31, 21))!;
      expect(status.next!.date, CalendarDate(2027, 1, 1));
    });

    test('without next year the next prayer is unavailable', () {
      final onlyThisYear = PrayerSchedule([fixtureTimetable(selangor, 2026)]);
      final status = onlyThisYear.statusAt(kl(2026, 12, 31, 21))!;
      expect(status.current, Prayer.isha);
      expect(status.next, isNull);
      expect(onlyThisYear.statusAt(kl(2027, 1, 1, 9)), isNull);
    });
  });

  group('leap day', () {
    final leap = PrayerSchedule([fixtureTimetable(kualaLumpur, 2028)]);

    test('2028-02-29 exists and follows 2028-02-28', () {
      expect(leap.dayFor(CalendarDate(2028, 2, 29)), isNotNull);
      expect(CalendarDate(2028, 2, 28).addDays(1), CalendarDate(2028, 2, 29));
      expect(CalendarDate(2028, 2, 29).addDays(1), CalendarDate(2028, 3, 1));
      expect(leap.timetables.single.days, hasLength(366));
      expect(leap.timetables.single.complete, isTrue);
    });

    test('2027-02-29 is rejected as a date', () {
      expect(() => CalendarDate.parse('2027-02-29'), throwsFormatException);
      expect(CalendarDate.parse('2028-02-29').isValid, isTrue);
    });

    test('Isha on the leap day rolls to 1 March', () {
      final status = leap.statusAt(kl(2028, 2, 29, 21))!;
      expect(status.next!.date, CalendarDate(2028, 3, 1));
    });
  });

  group('last third of the night (calculated)', () {
    test('uses Maghrib to the next day\'s Fajr', () {
      // 19:10 -> 05:50 is 10h40m; two thirds in is 02:16:40.
      final value = schedule.lastThirdOfNight(CalendarDate(2026, 12, 14))!;
      expect(value.day, 15);
      expect(value.hour, 2);
      expect(value.minute, 16);
      expect(value.second, 40);
    });

    test('is unavailable when the next day is missing', () {
      expect(schedule.lastThirdOfNight(CalendarDate(2027, 1, 10)), isNull);
      expect(schedule.lastThirdOfNight(CalendarDate(2030, 1, 1)), isNull);
    });
  });

  group('snapshot', () {
    test('navigation flags follow the cached days', () {
      final snapshot = DashboardSnapshot.build(
        schedule: schedule,
        now: kl(2027, 1, 10, 12),
      );
      expect(snapshot.hasNext, isFalse);
      expect(snapshot.hasPrevious, isTrue);
      expect(snapshot.isToday, isTrue);
    });

    test('a viewed past day does not carry today\'s highlight', () {
      final snapshot = DashboardSnapshot.build(
        schedule: schedule,
        now: kl(2026, 12, 14, 12),
        selected: CalendarDate(2026, 12, 13),
      );
      expect(snapshot.isToday, isFalse);
      expect(snapshot.currentPrayer, isNull);
      expect(snapshot.nextPrayerOnToday, isNull);
    });
  });

  group('upcoming moments for notifications', () {
    test('counts correctly and stops at missing days', () {
      final moments = schedule.upcomingMoments(kl(2026, 12, 14, 12), days: 2);
      expect(moments.map((m) => m.prayer).take(4), [
        Prayer.dhuhr,
        Prayer.asr,
        Prayer.maghrib,
        Prayer.isha,
      ]);
      expect(moments, hasLength(9));
      final end = schedule.upcomingMoments(kl(2027, 1, 10, 12), days: 7);
      expect(end, hasLength(4));
      expect(end.last.prayer, Prayer.isha);
    });
  });
}
