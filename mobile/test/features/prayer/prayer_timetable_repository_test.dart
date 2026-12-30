import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/features/prayer/data/datasources/prayer_timetable_remote_data_source.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/data/repositories/prayer_timetable_repository.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';

import 'prayer_test_support.dart';

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late DateTime now;
  late PrayerTimetableRepository repository;
  late TimetableLocalDataSource local;

  setUp(() {
    db = memoryDatabase();
    local = TimetableLocalDataSource(db);
    remote = FakeRemote();
    now = DateTime.utc(2026, 6, 15, 4);
    repository = PrayerTimetableRepository(
      local: local,
      remote: remote,
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  test(
    'cache miss downloads, stores with provenance, and reads offline',
    () async {
      remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(
        kualaLumpur,
        2026,
      );

      final result = await repository.refresh(kualaLumpur);
      expect(result.updated, isTrue);
      expect(result.issue, isNull);

      // Now go offline: the cached copy is still readable.
      remote.failAll = TimetableIssue.offline;
      final cached = await repository.readCached(kualaLumpur);
      expect(cached, hasLength(1));
      final saved = cached.single;
      expect(saved.days, hasLength(365));
      expect(saved.authority, 'JAKIM');
      expect(saved.provider, 'waktu_solat');
      expect(saved.sourceUrl, 'https://example.test/source');
      expect(saved.fetchedAt, DateTime.utc(2026, 12, 13, 1));
      expect(saved.downloadedAt, now);
      expect(saved.zoneCode, 'WLY01');
      expect(saved.days.first.fajr, hm(5, 50));
      expect(saved.days.first.dhuha, isNull);
    },
  );

  test('a copy younger than 24 hours is not downloaded again', () async {
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    await repository.refresh(kualaLumpur);
    now = now.add(const Duration(hours: 23, minutes: 59));
    final again = await repository.refresh(kualaLumpur);
    expect(again.updated, isFalse);
    expect(remote.calls, hasLength(1));
  });

  test('a copy older than 24 hours is refreshed and replaced', () async {
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    await repository.refresh(kualaLumpur);
    now = now.add(const Duration(hours: 24, minutes: 1));
    final again = await repository.refresh(kualaLumpur);
    expect(again.updated, isTrue);
    expect(remote.calls, hasLength(2));
    final cached = await repository.readCached(kualaLumpur);
    expect(cached, hasLength(1));
    expect(cached.single.downloadedAt, now);
    expect(await db.select(db.timetableRecords).get(), hasLength(1));
    expect(await db.select(db.timetableDays).get(), hasLength(365));
  });

  test('force refresh ignores freshness', () async {
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    await repository.refresh(kualaLumpur);
    await repository.refresh(kualaLumpur, force: true);
    expect(remote.calls, hasLength(2));
  });

  for (final issue in TimetableIssue.values) {
    test('a failed refresh (${issue.name}) keeps the cached year', () async {
      remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(
        kualaLumpur,
        2026,
      );
      await repository.refresh(kualaLumpur);
      now = now.add(const Duration(days: 2));
      remote.failAll = issue;
      final result = await repository.refresh(kualaLumpur);
      expect(result.updated, isFalse);
      expect(result.issue, issue);
      final cached = await repository.readCached(kualaLumpur);
      expect(cached.single.days, hasLength(365));
      // The old download time is kept, so the next launch retries.
      expect(cached.single.downloadedAt, DateTime.utc(2026, 6, 15, 4));
    });
  }

  test(
    'a half-written replacement rolls back and keeps the old year',
    () async {
      remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(
        kualaLumpur,
        2026,
      );
      await repository.refresh(kualaLumpur);
      // Two rows for the same date break the primary key part-way through.
      final broken = fixtureTimetable(
        kualaLumpur,
        2026,
        from: CalendarDate(2026, 1, 1),
        to: CalendarDate(2026, 1, 2),
      );
      final duplicate = PrayerTimetable(
        countryCode: broken.countryCode,
        zoneCode: broken.zoneCode,
        timezone: broken.timezone,
        year: 2026,
        provider: broken.provider,
        authority: broken.authority,
        sourceUrl: broken.sourceUrl,
        fetchedAt: broken.fetchedAt,
        complete: false,
        stale: false,
        downloadedAt: now,
        days: [broken.days.first, broken.days.first],
      );
      await expectLater(local.replace(duplicate), throwsA(isA<Exception>()));
      final cached = await repository.readCached(kualaLumpur);
      expect(cached.single.days, hasLength(365));
      expect(cached.single.complete, isTrue);
    },
  );

  test('another location never sees this location\'s schedule', () async {
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    await repository.refresh(kualaLumpur);
    expect(await repository.readCached(selangor), isEmpty);
    expect(await repository.readCached(singapore), isEmpty);

    remote.responses[(singapore, 2026)] = fixtureTimetable(singapore, 2026);
    await repository.refresh(singapore);
    final sg = await repository.readCached(singapore);
    expect(sg.single.zoneCode, isNull);
    expect(sg.single.authority, 'MUIS');
    expect((await repository.readCached(kualaLumpur)).single.zoneCode, 'WLY01');
  });

  test('December also fetches next year when it is published', () async {
    now = DateTime.utc(2026, 12, 14, 4);
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    remote.responses[(kualaLumpur, 2027)] = fixtureTimetable(kualaLumpur, 2027);
    final result = await repository.refresh(kualaLumpur);
    expect(result.updated, isTrue);
    final cached = await repository.readCached(kualaLumpur);
    expect(cached.map((t) => t.year), [2026, 2027]);
  });

  test(
    'Selangor 2027 not published (404) keeps 2026 and reports no issue',
    () async {
      now = DateTime.utc(2026, 12, 14, 4);
      remote.responses[(selangor, 2026)] = fixtureTimetable(selangor, 2026);
      remote.failures[(selangor, 2027)] = TimetableIssue.notPublished;
      final result = await repository.refresh(selangor);
      expect(result.issue, isNull);
      expect(result.updated, isTrue);
      expect(remote.calls.map((c) => c.$2), [2026, 2027]);
      expect((await repository.readCached(selangor)).map((t) => t.year), [
        2026,
      ]);
    },
  );

  test('outside December next year is not requested', () async {
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    await repository.refresh(kualaLumpur);
    expect(remote.calls.map((c) => c.$2), [2026]);
  });

  test('the year follows the timetable time zone, not UTC', () async {
    // 16:30 UTC on 31 Dec 2026 is already 1 Jan 2027 in Kuala Lumpur.
    now = DateTime.utc(2026, 12, 31, 16, 30);
    remote.responses[(kualaLumpur, 2027)] = fixtureTimetable(kualaLumpur, 2027);
    await repository.refresh(kualaLumpur);
    expect(remote.calls.map((c) => c.$2), [2027]);
  });

  test('old years are pruned but last year stays for the transition', () async {
    await local.replace(fixtureTimetable(kualaLumpur, 2024));
    await local.replace(fixtureTimetable(kualaLumpur, 2025));
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    await repository.refresh(kualaLumpur);
    expect((await repository.readCached(kualaLumpur)).map((t) => t.year), [
      2025,
      2026,
    ]);
  });

  test('two simultaneous refreshes share one download', () async {
    remote.responses[(kualaLumpur, 2026)] = fixtureTimetable(kualaLumpur, 2026);
    final results = await Future.wait([
      repository.refresh(kualaLumpur),
      repository.refresh(kualaLumpur),
    ]);
    expect(remote.calls, hasLength(1));
    expect(results.first, same(results.last));
  });
}
