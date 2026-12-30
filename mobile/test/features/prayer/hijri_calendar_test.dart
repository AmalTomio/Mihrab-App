import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/app.dart';
import 'package:mihrab/core/time/clock.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/prayer_layout_view_model.dart';
import 'package:mihrab/features/journal/domain/ramadan.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/notifications/domain/notification_plan.dart';
import 'package:mihrab/features/prayer/data/datasources/hijri_calendar_remote_data_source.dart';
import 'package:mihrab/features/prayer/data/local/hijri_calendar_local_data_source.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/data/repositories/hijri_calendar_repository.dart';
import 'package:mihrab/features/prayer/data/repositories/prayer_timetable_repository.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/hijri_calendar.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/hijri_view_model.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';

import '../../support/app_test_overrides.dart';
import 'prayer_test_support.dart';

class _Prefs extends MemoryPrefs {
  @override
  Future<void> remove(String key) async => values.remove(key);
}

// Fake UAQ answer for December 2026: 14 Dec = 5 Rajab 1448 (ramadan: all
// days are Ramadan, used only to prove the guard).
Map<String, Object?> _json(int year, int month, {bool ramadan = false}) {
  final count = CalendarDate(year, month, 1).daysInMonth;
  return {
    'source': 'aladhan',
    'method': 'UAQ',
    'official': false,
    'year': year,
    'month': month,
    'days': [
      for (var d = 1; d <= count; d++)
        {
          'date': CalendarDate(year, month, d).iso,
          'hijri_year': 1448,
          'hijri_month': ramadan ? 9 : (d <= 9 ? 6 : 7),
          'hijri_day': ramadan ? ((d - 1) % 30) + 1 : (d <= 9 ? 21 + d : d - 9),
        },
    ],
  };
}

class _FakeHijriRemote extends HijriCalendarRemoteDataSource {
  _FakeHijriRemote() : super(Dio());

  Map<String, Object?>? answer;
  int? failStatus;
  int calls = 0;

  @override
  Future<HijriCalendarMonth> fetchMonth(int year, int month) async {
    calls++;
    final status = failStatus;
    if (status != null) {
      throw DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: status,
        ),
      );
    }
    return HijriCalendarMonth.parse(
      answer ?? _json(year, month),
      year: year,
      month: month,
    );
  }
}

HijriCalendarRepository _repo(_FakeHijriRemote remote, _Prefs prefs) =>
    HijriCalendarRepository(
      local: HijriCalendarLocalDataSource(prefs),
      remote: remote,
    );

Future<(_FakeHijriRemote, WidgetTester)> _mount(
  WidgetTester tester, {
  required bool officialHijri,
  bool ramadan = false,
  _FakeHijriRemote? remote,
}) async {
  final hijriRemote = remote ?? _FakeHijriRemote();
  if (ramadan) hijriRemote.answer = _json(2026, 12, ramadan: true);
  final db = memoryDatabase();
  addTearDown(() => tester.runAsync(db.close));
  await tester.runAsync(
    () => TimetableLocalDataSource(db).replace(
      fixtureTimetable(
        kualaLumpur,
        2026,
        from: CalendarDate(2026, 12, 1),
        to: CalendarDate(2026, 12, 31),
        withHijri: officialHijri,
        downloadedAt: DateTime.utc(2026, 12, 14, 3),
      ),
    ),
  );
  final now = DateTime.utc(2026, 12, 14, 4); // 12:00 in Kuala Lumpur
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingCompletedOverride,
        locationViewModelProvider.overrideWith(
          () => FakeLocation(locationFor(kualaLumpur)),
        ),
        appearancePreferencesProvider.overrideWithValue(_Prefs()),
        // These checks are about the list rows.
        prayerLayoutPreferencesProvider.overrideWithValue(
          MemoryPrefs({'prayer_layout': 'list'}),
        ),
        clockProvider.overrideWithValue(() => now),
        hijriCalendarRepositoryProvider.overrideWithValue(
          _repo(hijriRemote, _Prefs()),
        ),
        prayerTimetableRepositoryProvider.overrideWithValue(
          PrayerTimetableRepository(
            local: TimetableLocalDataSource(db),
            remote: FakeRemote(),
            clock: () => now,
          ),
        ),
      ],
      child: const MihrabApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (hijriRemote, tester);
}

const _ios = TargetPlatformVariant({TargetPlatform.iOS});

void main() {
  group('repository', () {
    test('a cache hit avoids the network', () async {
      final remote = _FakeHijriRemote();
      final repo = _repo(remote, _Prefs());
      expect(await repo.month(2026, 12), isNotNull);
      expect(await repo.month(2026, 12), isNotNull);
      expect(remote.calls, 1);
    });

    test('offline uses the cache and no cache means unavailable', () async {
      final prefs = _Prefs();
      final remote = _FakeHijriRemote();
      await _repo(remote, prefs).month(2026, 12);
      remote.failStatus = 503;
      final repo = _repo(remote, prefs);
      expect(await repo.month(2026, 12), isNotNull);
      expect(await repo.month(2027, 1), isNull);
    });

    test('503 and 502 are unavailable', () async {
      final remote = _FakeHijriRemote()..failStatus = 503;
      expect(await _repo(remote, _Prefs()).month(2026, 12), isNull);
      remote.failStatus = 502;
      expect(await _repo(remote, _Prefs()).month(2026, 12), isNull);
    });

    test('invalid responses are rejected and not cached', () async {
      final bad = <Map<String, Object?>>[
        {..._json(2026, 12), 'official': true},
        {..._json(2026, 12), 'source': 'other'},
        {..._json(2026, 12), 'month': 11},
        {..._json(2026, 12), 'days': []},
        {
          ..._json(2026, 12),
          'days': [
            {
              'date': '2026-12-01',
              'hijri_year': 1448,
              'hijri_month': 13,
              'hijri_day': 1,
            },
          ],
        },
      ];
      for (final answer in bad) {
        final prefs = _Prefs();
        final remote = _FakeHijriRemote()..answer = answer;
        expect(await _repo(remote, prefs).month(2026, 12), isNull);
        expect(prefs.values, isEmpty);
      }
    });

    test('the cache keeps at most 24 months', () async {
      final prefs = _Prefs();
      final local = HijriCalendarLocalDataSource(prefs);
      for (var i = 0; i < 26; i++) {
        final moved = DateTime.utc(2025, 1 + i, 1);
        await local.save(
          HijriCalendarMonth.parse(
            _json(moved.year, moved.month),
            year: moved.year,
            month: moved.month,
          ),
        );
      }
      expect(await local.read(2025, 1), isNull);
      expect(await local.read(2026, 2), isNotNull);
    });
  });

  group('display', () {
    testWidgets('official Hijri wins and no calculated request is made', (
      tester,
    ) async {
      final (remote, _) = await _mount(tester, officialHijri: true);
      expect(find.text('4 Jamadilakhir 1448 AH'), findsOneWidget);
      expect(find.textContaining('Calculated'), findsNothing);
      expect(find.textContaining('≈'), findsNothing);
      expect(remote.calls, 0);
    }, variant: _ios);

    testWidgets('header marks a calculated date', (tester) async {
      final (remote, _) = await _mount(tester, officialHijri: false);
      expect(find.text('≈ 5 Rejab 1448 AH · Calculated'), findsOneWidget);
      // The Jawi line carries the same calculated marker (inside the RTL run).
      expect(find.text('≈ ٥ رجب ١٤٤٨ هـ'), findsOneWidget);
      expect(find.text('Mon, 14 Dec 2026'), findsNothing);
      expect(remote.calls, 1);
    }, variant: _ios);

    testWidgets('unavailable calculation keeps the truthful line', (
      tester,
    ) async {
      final remote = _FakeHijriRemote()..failStatus = 503;
      await _mount(tester, officialHijri: false, remote: remote);
      expect(find.textContaining('Hijri date unavailable'), findsOneWidget);
    }, variant: _ios);

    testWidgets('calculated Ramadan never enables Ramadan logic', (
      tester,
    ) async {
      await _mount(tester, officialHijri: false, ramadan: true);
      expect(find.text('≈ 14 Ramadan 1448 AH · Calculated'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MihrabApp)),
      );
      final shown = container.read(
        displayHijriProvider(CalendarDate(2026, 12, 14)),
      )!;
      expect(shown.official, isFalse);
      expect(shown.date.month, 9);
      final schedule = container
          .read(prayerScheduleViewModelProvider)
          .value!
          .schedule!;
      expect(
        ramadanInfo(schedule, CalendarDate(2026, 12, 14)).support,
        RamadanSupport.hijriUnavailable,
      );
      expect(
        upcomingFastingMoments(schedule, DateTime.utc(2026, 12, 14, 4)),
        isEmpty,
      );
    }, variant: _ios);

    testWidgets('prayer times share one right edge with and without tag', (
      tester,
    ) async {
      await _mount(tester, officialHijri: true);
      // Dhuhr is "Next" (tagged); the others have no tag.
      final edges = [
        for (final t in ['5:50 AM', '1:10 PM', '4:20 PM', '7:10 PM', '8:20 PM'])
          tester.getTopRight(find.text(t).first).dx,
      ];
      expect(find.text('Next'), findsOneWidget);
      expect(edges.toSet(), hasLength(1), reason: '$edges');
    }, variant: _ios);
  });
}
