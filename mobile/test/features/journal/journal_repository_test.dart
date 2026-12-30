import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/features/journal/data/fasting_repository.dart';
import 'package:mihrab/features/journal/data/prayer_log_repository.dart';
import 'package:mihrab/features/journal/data/qada_repository.dart';
import 'package:mihrab/features/journal/domain/journal_models.dart';
import 'package:mihrab/features/journal/domain/ramadan.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_schedule.dart';

import '../prayer/prayer_test_support.dart';
import 'journal_test_support.dart';

const zone = 'Asia/Kuala_Lumpur';
final day = CalendarDate(2027, 2, 20);

void main() {
  late AppDatabase db;
  DateTime now = DateTime.utc(2027, 2, 20, 4);
  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  group('daily prayer log', () {
    test(
      'unrecorded is the default and records are per date and prayer',
      () async {
        final repo = PrayerLogRepository(db, () => now);
        expect(await repo.forDate(day), isEmpty);
        await repo.markCompleted(day, Prayer.fajr, zone);
        expect((await repo.forDate(day)).keys, [Prayer.fajr]);
        expect(await repo.forDate(day.addDays(1)), isEmpty);
      },
    );

    test('repeating an action keeps one row (unique date + prayer)', () async {
      final repo = PrayerLogRepository(db, () => now);
      await repo.markCompleted(day, Prayer.fajr, zone);
      await repo.markCompleted(day, Prayer.fajr, zone);
      expect(await db.select(db.prayerCompletionRecords).get(), hasLength(1));
    });

    test('a correction changes the time and keeps createdAt', () async {
      final repo = PrayerLogRepository(db, () => now);
      await repo.markCompleted(day, Prayer.asr, zone);
      final created =
          (await db.select(db.prayerCompletionRecords).getSingle()).createdAt;
      now = now.add(const Duration(hours: 1));
      final fixed = DateTime.utc(2027, 2, 20, 8, 30);
      await repo.markCompleted(day, Prayer.asr, zone, completedAt: fixed);
      final row = await db.select(db.prayerCompletionRecords).getSingle();
      expect(row.completedAt.toUtc(), fixed);
      expect(row.createdAt, created);
      expect(row.timezone, zone);
    });

    test(
      'undo returns a prayer to unrecorded and history skips empty dates',
      () async {
        final repo = PrayerLogRepository(db, () => now);
        await repo.markCompleted(day, Prayer.fajr, zone);
        await repo.markCompleted(day, Prayer.dhuhr, zone);
        await repo.markCompleted(day.addDays(-3), Prayer.isha, zone);
        expect(await repo.recentDays(), [(day, 2), (day.addDays(-3), 1)]);
        await repo.undo(day, Prayer.fajr);
        expect((await repo.forDate(day)).keys, [Prayer.dhuhr]);
      },
    );
  });

  group('Qada ledger', () {
    late QadaRepository repo;
    setUp(() => repo = QadaRepository(db, () => now));

    test('outstanding = owed - completed, per prayer', () async {
      await repo.addOwed(Prayer.fajr, 5, zone);
      await repo.recordCompleted(Prayer.fajr, 2, zone);
      await repo.addOwed(Prayer.isha, 1, zone);
      final totals = await repo.outstanding();
      expect(totals[Prayer.fajr], 3);
      expect(totals[Prayer.isha], 1);
      expect(totals[Prayer.asr], 0);
    });

    test('invalid quantities are rejected', () async {
      await expectLater(
        repo.addOwed(Prayer.fajr, 0, zone),
        throwsA(isA<JournalException>()),
      );
      await expectLater(
        repo.addOwed(Prayer.fajr, -2, zone),
        throwsA(isA<JournalException>()),
      );
      await expectLater(
        repo.addOwed(Prayer.fajr, maxQadaQuantity + 1, zone),
        throwsA(isA<JournalException>()),
      );
      expect(await repo.history(), isEmpty);
    });

    test(
      'outstanding never goes negative and a refused op leaves no trace',
      () async {
        await repo.addOwed(Prayer.fajr, 2, zone);
        await expectLater(
          repo.recordCompleted(Prayer.fajr, 3, zone),
          throwsA(isA<JournalException>()),
        );
        // The insert happened inside the transaction and was rolled back.
        expect(await repo.history(), hasLength(1));
        expect((await repo.outstanding())[Prayer.fajr], 2);
      },
    );

    test('reversal works once; a reversal cannot be reversed', () async {
      await repo.addOwed(Prayer.dhuhr, 4, zone);
      await repo.recordCompleted(Prayer.dhuhr, 1, zone);
      final completed = (await repo.history()).first;
      await repo.reverse(completed.id, zone);
      expect((await repo.outstanding())[Prayer.dhuhr], 4);
      await expectLater(
        repo.reverse(completed.id, zone),
        throwsA(isA<JournalException>()),
      );
      final reversal = (await repo.history()).first;
      expect(reversal.kind, QadaKind.reversal);
      expect(reversal.reversalOfId, completed.id);
      await expectLater(
        repo.reverse(reversal.id, zone),
        throwsA(isA<JournalException>()),
      );
      expect(await repo.history(), hasLength(3));
      final original = (await repo.history()).firstWhere(
        (e) => e.id == completed.id,
      );
      expect(original.canReverse, isFalse);
    });

    test('reversing an owed row that was already made up is refused', () async {
      await repo.addOwed(Prayer.asr, 3, zone);
      final owed = (await repo.history()).single;
      await repo.recordCompleted(Prayer.asr, 2, zone);
      await expectLater(
        repo.reverse(owed.id, zone),
        throwsA(isA<JournalException>()),
      );
      expect((await repo.outstanding())[Prayer.asr], 1);
      expect(await repo.history(), hasLength(2), reason: 'rolled back');
    });

    test('reversing an owed row removes it from the total', () async {
      await repo.addOwed(Prayer.isha, 3, zone);
      await repo.reverse((await repo.history()).single.id, zone);
      expect((await repo.outstanding())[Prayer.isha], 0);
    });

    test('the database itself rejects a second reversal link', () async {
      await repo.addOwed(Prayer.fajr, 1, zone);
      final id = (await repo.history()).single.id;
      await repo.reverse(id, zone);
      await expectLater(
        db
            .into(db.qadaPrayerTransactions)
            .insert(
              QadaPrayerTransactionsCompanion.insert(
                prayer: 'fajr',
                kind: 'reversal',
                quantity: 1,
                recordedAt: now,
                timezone: zone,
                reversalOfId: Value(id),
              ),
            ),
        throwsA(anything),
      );
    });

    test('daily records never change the Qada ledger', () async {
      await PrayerLogRepository(
        db,
        () => now,
      ).markCompleted(day, Prayer.fajr, zone);
      expect(await repo.history(), isEmpty);
    });
  });

  group('fasting', () {
    test('statuses can be saved, corrected and cleared', () async {
      final repo = FastingRepository(db, () => now);
      expect(await repo.history(), isEmpty);
      await repo.setStatus(
        day,
        FastingStatus.completed,
        zone,
        hijri: const HijriDate(1448, 9, 3),
        calendarSource: 'JAKIM',
      );
      await repo.setStatus(
        day,
        FastingStatus.exempted,
        zone,
        hijri: const HijriDate(1448, 9, 3),
        calendarSource: 'JAKIM',
      );
      final entry = (await repo.history()).single;
      expect(entry.status, FastingStatus.exempted);
      expect(entry.hijri?.day, 3);
      expect(entry.calendarSource, 'JAKIM');
      await repo.setStatus(day.addDays(1), FastingStatus.notFasted, zone);
      expect((await repo.history()).first.hijri, isNull);
      await repo.clear(day);
      expect((await repo.history()).map((e) => e.status), [
        FastingStatus.notFasted,
      ]);
    });
  });

  group('Ramadan from official Hijri dates', () {
    test('a 30-day Ramadan uses the official dates exactly', () {
      final s = PrayerSchedule([ramadanTimetable(ramadanDays: 30)]);
      final info = ramadanInfo(s, CalendarDate(2027, 2, 20));
      expect(info.support, RamadanSupport.available);
      expect(info.dates, hasLength(30));
      expect(info.dates.first, CalendarDate(2027, 2, 18));
      expect(info.dates.last, CalendarDate(2027, 3, 19));
      expect(info.todayIsRamadan, isTrue);
      expect(info.todayHijri?.day, 3);
      expect(info.showSeason, isTrue);
    });

    test('a 29-day Ramadan ends a day earlier and Shawwal follows', () {
      final s = PrayerSchedule([ramadanTimetable(ramadanDays: 29)]);
      final info = ramadanInfo(s, CalendarDate(2027, 3, 18));
      expect(info.dates, hasLength(29));
      expect(info.dates.last, CalendarDate(2027, 3, 18));
      expect(ramadanInfo(s, CalendarDate(2027, 3, 19)).todayIsRamadan, isFalse);
    });

    test(
      'outside Ramadan the section data lists the upcoming official dates',
      () {
        final s = PrayerSchedule([ramadanTimetable()]);
        final info = ramadanInfo(s, CalendarDate(2027, 2, 5));
        expect(info.todayIsRamadan, isFalse);
        expect(info.todayTimes, isNull);
        expect(info.showSeason, isTrue);
      },
    );

    test('Sahur uses Imsak when official, else Fajr; Iftar is Maghrib', () {
      final withImsak = ramadanInfo(
        PrayerSchedule([ramadanTimetable()]),
        CalendarDate(2027, 2, 20),
      ).todayTimes!;
      expect(withImsak.sahurEnds, hm(5, 40));
      expect(withImsak.imsakIsOfficial, isTrue);
      expect(withImsak.iftar, hm(19, 10));
      final noImsak = ramadanInfo(
        PrayerSchedule([ramadanTimetable(withImsak: false)]),
        CalendarDate(2027, 2, 20),
      ).todayTimes!;
      expect(noImsak.sahurEnds, hm(5, 50));
      expect(noImsak.imsakIsOfficial, isFalse);
    });

    test('Singapore (no official Hijri) cannot claim Ramadan', () {
      final s = PrayerSchedule([
        fixtureTimetable(
          singapore,
          2027,
          from: CalendarDate(2027, 2, 1),
          to: CalendarDate(2027, 3, 31),
        ),
      ]);
      final info = ramadanInfo(s, CalendarDate(2027, 2, 20));
      expect(info.support, RamadanSupport.hijriUnavailable);
      expect(info.todayIsRamadan, isFalse);
      expect(info.showSeason, isFalse);
      expect(ramadanInfo(null, day).support, RamadanSupport.noTimetable);
    });
  });
}
