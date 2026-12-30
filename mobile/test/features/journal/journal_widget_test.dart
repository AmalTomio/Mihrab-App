import 'dart:ui' show Brightness, Size;

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/app.dart';

import '../../support/app_test_overrides.dart';

import 'package:mihrab/app/router/app_router.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/core/time/clock.dart';
import 'package:mihrab/features/journal/data/fasting_repository.dart';
import 'package:mihrab/features/journal/data/prayer_log_repository.dart';
import 'package:mihrab/features/journal/data/qada_repository.dart';
import 'package:mihrab/features/journal/domain/journal_models.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/data/repositories/prayer_timetable_repository.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/qibla/data/heading_source.dart';
import 'package:mihrab/features/qibla/presentation/viewmodels/qibla_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';

import '../../drift/generated/schema.dart';
import '../prayer/prayer_test_support.dart';
import 'journal_test_support.dart';

// The Prayer tab behind the journal has a Qibla preview; give it no sensor.
class _NoHeading implements HeadingSource {
  @override
  Stream<HeadingSample> watch() => const Stream.empty();
}

class _System extends AppearanceViewModel {
  @override
  Future<AppearancePreference> build() async => AppearancePreference.system;
}

// Lets real database futures finish, then rebuilds the widgets.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

// Opens the journal in the real app with an in-memory database.
Future<void> openJournal(
  WidgetTester tester, {
  required TimetableRegion region,
  required PrayerTimetable timetable,
  AppDatabase? database,
  double textScale = 1,
  String? language,
  Brightness brightness = Brightness.light,
}) async {
  // A caller-supplied database is closed by the caller (relaunch tests).
  final db = database ?? memoryDatabase();
  if (database == null) addTearDown(() => tester.runAsync(db.close));
  // A tall phone so lazy lists build every row and overflow cannot hide.
  tester.view.physicalSize = const Size(390, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.runAsync(() => TimetableLocalDataSource(db).replace(timetable));
  // 20 Feb 2027, 10:00 in Kuala Lumpur or Singapore (both UTC+8).
  final now = DateTime.utc(2027, 2, 20, 2);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingCompletedOverride,
        if (language != null)
          languagePreferencesProvider.overrideWithValue(
            MemoryPrefs({'language': language}),
          ),
        appDatabaseProvider.overrideWithValue(db),
        headingSourceProvider.overrideWithValue(_NoHeading()),
        locationViewModelProvider.overrideWith(
          () => FakeLocation(locationFor(region)),
        ),
        appearanceViewModelProvider.overrideWith(_System.new),
        clockProvider.overrideWithValue(() => now),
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
  await settle(tester);
  ProviderScope.containerOf(tester.element(find.byType(MihrabApp)))
      .read(appRouterProvider)
      .go('/journal');
  await settle(tester);
}

void main() {
  const platform = TargetPlatformVariant({TargetPlatform.iOS});

  testWidgets('Daily: one action per prayer, confirmed undo, never "missed"', (
    tester,
  ) async {
    await openJournal(
      tester,
      region: kualaLumpur,
      timetable: ramadanTimetable(),
    );
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Qada'), findsOneWidget);
    expect(find.text('Fasting'), findsOneWidget);
    expect(find.text('0 of 5 prayed'), findsOneWidget);
    expect(find.text('Not recorded'), findsNWidgets(5));
    expect(find.text('Mark done'), findsNothing); // no second control
    expect(find.textContaining('missed'), findsOneWidget); // the safety note

    await tester.tap(find.bySemanticsLabel('Fajr').first);
    await settle(tester);
    expect(find.text('1 of 5 prayed'), findsWidgets);
    expect(find.text('Prayed'), findsOneWidget);
    expect(find.text('Not recorded'), findsNWidgets(4));

    // Removing a record asks first; cancelling keeps it.
    await tester.tap(find.bySemanticsLabel('Fajr').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove this record?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Prayed'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Fajr').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove record'));
    await settle(tester);
    expect(find.text('Prayed'), findsNothing);
    expect(find.text('Not recorded'), findsNWidgets(5));
  }, variant: platform);

  testWidgets('Relaunch: records survive a new app over the same database', (
    tester,
  ) async {
    final db = memoryDatabase();
    addTearDown(() => tester.runAsync(db.close));
    await tester.runAsync(() async {
      await PrayerLogRepository(
        db,
        () => DateTime.utc(2027, 2, 20, 2),
      ).markCompleted(
        CalendarDate(2027, 2, 20),
        Prayer.dhuhr,
        'Asia/Kuala_Lumpur',
      );
      await QadaRepository(
        db,
        () => DateTime.utc(2027, 2, 20, 2),
      ).addOwed(Prayer.asr, 3, 'Asia/Kuala_Lumpur');
      await FastingRepository(db, () => DateTime.utc(2027, 2, 20, 2)).setStatus(
        CalendarDate(2027, 2, 20),
        FastingStatus.completed,
        'Asia/Kuala_Lumpur',
      );
    });
    await openJournal(
      tester,
      region: kualaLumpur,
      timetable: ramadanTimetable(),
      database: db,
    );
    expect(find.text('1 of 5 prayed'), findsWidgets);
    expect(find.text('Prayed'), findsOneWidget);
    await tester.tap(find.text('Qada'));
    await settle(tester);
    expect(find.text('Owed 3 · Asr'), findsOneWidget);
    await tester.tap(find.text('Fasting'));
    await settle(tester);
    expect(find.text('Fasted'), findsNWidgets(3));
  }, variant: platform);

  testWidgets('A v2 database with existing rows opens and renders', (
    tester,
  ) async {
    final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(2);
    final first = AppDatabase(schema.newConnection());
    await tester.runAsync(() async {
      final at = DateTime.utc(2027, 2, 19, 2);
      await PrayerLogRepository(first, () => at).markCompleted(
        CalendarDate(2027, 2, 20),
        Prayer.fajr,
        'Asia/Kuala_Lumpur',
      );
      await QadaRepository(first, () => at)
          .recordCompleted(Prayer.isha, 1, 'Asia/Kuala_Lumpur')
          .catchError((_) {}); // refused: nothing owed yet (non-negative)
      await QadaRepository(
        first,
        () => at,
      ).addOwed(Prayer.isha, 2, 'Asia/Kuala_Lumpur');
      await first.close();
    });
    final reopened = AppDatabase(schema.newConnection());
    addTearDown(() => tester.runAsync(reopened.close));
    await openJournal(
      tester,
      region: kualaLumpur,
      timetable: ramadanTimetable(),
      database: reopened,
    );
    expect(find.text('Prayed'), findsOneWidget);
    await tester.tap(find.text('Qada'));
    await settle(tester);
    expect(find.text('Owed 2 · Isha'), findsOneWidget);
  }, variant: platform);

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'All tabs render in Malay (dark: $dark, text x$scale) without overflow',
        (tester) async {
          await openJournal(
            tester,
            region: kualaLumpur,
            timetable: ramadanTimetable(),
            language: 'ms',
            textScale: scale,
            brightness: dark ? Brightness.dark : Brightness.light,
          );
          expect(find.text('0 daripada 5 ditunaikan'), findsOneWidget);
          await tester.tap(find.text('Qada'));
          await settle(tester);
          expect(find.text('Tambah atau rekod'), findsOneWidget);
          await tester.tap(find.text('Puasa'));
          await settle(tester);
          expect(find.text('Rekod puasa'), findsWidgets);
          expect(tester.takeException(), isNull);
        },
        variant: platform,
      );
    }
  }

  testWidgets('Qada: stepper, add owed, refuse over-completion', (
    tester,
  ) async {
    await openJournal(
      tester,
      region: kualaLumpur,
      timetable: ramadanTimetable(),
    );
    await tester.tap(find.text('Qada'));
    await settle(tester);
    expect(find.text('Outstanding'), findsOneWidget);

    // The summary card pushes the controls down; scroll them into view.
    await tester.scrollUntilVisible(find.text('Add owed'), 200);
    await tester.ensureVisible(find.bySemanticsLabel('Increase quantity'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Increase quantity'));
    await tester.pump();
    await tester.tap(find.text('Add owed'));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Owed 2 · Fajr'), 200);
    expect(find.text('Owed 2 · Fajr'), findsOneWidget);

    // Quantity is still 2: completing 2 is fine, but add 1 more completion
    // afterwards would go negative.
    await tester.tap(find.text('Record made up'));
    await settle(tester);
    await tester.tap(find.text('Record made up'));
    await settle(tester);
    expect(
      find.text('That would make the outstanding total negative.'),
      findsOneWidget,
    );

    // Reversal asks for confirmation first.
    await tester.ensureVisible(find.text('Reverse').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reverse').first);
    await tester.pumpAndSettle();
    expect(find.text('Reverse this entry?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  }, variant: platform);

  testWidgets('Fasting: JAKIM-style data shows Ramadan, Sahur and Iftar', (
    tester,
  ) async {
    await openJournal(
      tester,
      region: kualaLumpur,
      timetable: ramadanTimetable(),
    );
    await tester.tap(find.text('Fasting'));
    await settle(tester);
    expect(find.textContaining('Ramadan, day 3'), findsOneWidget);
    expect(find.text('Sahur ends (Imsak)'), findsOneWidget);
    expect(find.text('Iftar (Maghrib)'), findsOneWidget);
    expect(find.text('Fasted'), findsOneWidget);

    await tester.tap(find.text('Fasted'));
    await settle(tester);
    // The history now lists the saved date with its status.
    // Summary card, option row and history row.
    expect(find.text('Fasted'), findsNWidgets(3));
  }, variant: platform);

  testWidgets(
    'Fasting: Singapore says the official Hijri calendar is unavailable',
    (tester) async {
      await openJournal(
        tester,
        region: singapore,
        timetable: fixtureTimetable(
          singapore,
          2027,
          from: CalendarDate(2027, 2, 1),
          to: CalendarDate(2027, 3, 31),
        ),
      );
      await tester.tap(find.text('Fasting'));
      await settle(tester);
      expect(
        find.textContaining('official Hijri calendar is unavailable'),
        findsOneWidget,
      );
      expect(find.textContaining('Ramadan, day'), findsNothing);
      // Recording by Gregorian date still works.
      await tester.tap(find.text('Did not fast'));
      await settle(tester);
      expect(find.text('Did not fast'), findsNWidgets(3));
    },
    variant: platform,
  );
}
