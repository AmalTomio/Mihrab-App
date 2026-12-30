import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/app.dart';

import '../../support/app_test_overrides.dart';

import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/core/time/clock.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/prayer/data/datasources/prayer_timetable_remote_data_source.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/data/repositories/prayer_timetable_repository.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/dashboard_view_model.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/prayer_schedule_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'prayer_test_support.dart';

class _Prefs extends Fake implements SharedPreferencesAsync {
  @override
  Future<String?> getString(String key) async => null;
  @override
  Future<void> setString(String key, String value) async {}
}

// Kuala Lumpur is UTC+8: local hour h is UTC hour h-8.
DateTime kl(int y, int m, int d, int h, [int min = 0, int s = 0]) =>
    DateTime.utc(y, m, d, h - 8, min, s);

class Harness {
  Harness(this.db, this.remote, this.location);
  final AppDatabase db;
  final FakeRemote remote;
  final FakeLocation location;
  late DateTime now;
  ProviderContainer container(WidgetTester t) =>
      ProviderScope.containerOf(t.element(find.byType(MihrabApp)));
}

// Mounts the real app with an in-memory database and a scripted backend.
Future<Harness> mount(
  WidgetTester tester, {
  required DateTime now,
  PrayerTimetable? cached,
  void Function(FakeRemote remote)? script,
  TimetableRegion region = kualaLumpur,
  List<Override> extraOverrides = const [],
}) async {
  final db = memoryDatabase();
  addTearDown(() => tester.runAsync(db.close));
  final remote = FakeRemote();
  script?.call(remote);
  final location = FakeLocation(locationFor(region));
  final harness = Harness(db, remote, location)..now = now;
  if (cached != null) {
    await tester.runAsync(() => TimetableLocalDataSource(db).replace(cached));
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingCompletedOverride,
        locationViewModelProvider.overrideWith(() => location),
        appearancePreferencesProvider.overrideWithValue(_Prefs()),
        ...extraOverrides,
        clockProvider.overrideWithValue(() => harness.now),
        prayerTimetableRepositoryProvider.overrideWithValue(
          PrayerTimetableRepository(
            local: TimetableLocalDataSource(db),
            remote: remote,
            clock: () => harness.now,
          ),
        ),
      ],
      child: const MihrabApp(),
    ),
  );
  await tester.pumpAndSettle();
  return harness;
}

PrayerTimetable december({bool hijri = true, DateTime? downloaded}) =>
    fixtureTimetable(
      kualaLumpur,
      2026,
      from: CalendarDate(2026, 12, 1),
      to: CalendarDate(2026, 12, 31),
      withHijri: hijri,
      downloadedAt: downloaded ?? DateTime.utc(2026, 12, 14, 3),
    );

// The countdown is one rich-text line made of two spans.
Finder countdown(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText(includeSemanticsLabels: false) == text,
);

const _ios = TargetPlatformVariant({TargetPlatform.iOS});

void main() {
  testWidgets('shows next prayer, countdown, rows and dates', (tester) async {
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    expect(find.text('Dhuhr  1:10 PM'), findsOneWidget);
    expect(countdown('Countdown  1:10:00'), findsOneWidget);
    // Header: official Hijri only (romanized + Jawi), no Gregorian date.
    expect(find.text('Mon, 14 Dec 2026'), findsNothing);
    expect(find.text('4 Jamadilakhir 1448 AH'), findsOneWidget);
    expect(find.text('٤ جمادى الآخرة ١٤٤٨ هـ'), findsOneWidget);
    expect(find.text('Wilayah Persekutuan Kuala Lumpur'), findsOneWidget);
    expect(find.text('WLY01 · Manual'), findsOneWidget);
    // Source and saved date are small chips now.
    // Source and saved date sit in the quiet note at the page bottom.
    await tester.scrollUntilVisible(
      find.text('JAKIM · Saved 14 Dec'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('JAKIM · Saved 14 Dec'), findsOneWidget);
    // Rakaat counts and no Worship journal / Prayer Tracker row here.
    expect(find.text('2 rakaat'), findsOneWidget);
    expect(find.text('3 rakaat'), findsOneWidget);
    expect(find.text('4 rakaat'), findsNWidgets(3));
    expect(find.text('Prayer Tracker'), findsNothing);
    expect(find.text('Worship journal'), findsNothing);
    expect(find.text('5:50 AM'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    // Between sunrise and Dhuhr no row is marked "Now".
    expect(find.text('Now'), findsNothing);
    expect(find.text('Official'), findsNothing);
    // The old bottom source line moved into the header chips.
    expect(find.textContaining('JAKIM official timetable'), findsNothing);
  }, variant: _ios);

  testWidgets('the countdown ticks without rebuilding the dashboard', (
    tester,
  ) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
    );
    final container = h.container(tester);
    final before = container.read(dashboardViewModelProvider);
    h.now = h.now.add(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect(countdown('Countdown  1:09:55'), findsOneWidget);
    expect(
      identical(container.read(dashboardViewModelProvider), before),
      isTrue,
    );
  }, variant: _ios);

  testWidgets('after Isha the card shows tomorrow\'s Fajr', (tester) async {
    await mount(tester, now: kl(2026, 12, 14, 21), cached: december());
    expect(find.text('Fajr  5:50 AM'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(countdown('Countdown  8:50:00'), findsOneWidget);
    expect(find.text('Now'), findsOneWidget); // Isha is current
  }, variant: _ios);

  testWidgets('the day rolls over at local midnight while open', (
    tester,
  ) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 14, 23, 59, 58),
      cached: december(),
    );
    CalendarDate shown() =>
        h.container(tester).read(dashboardViewModelProvider).snapshot!.date;
    expect(shown(), CalendarDate(2026, 12, 14));
    h.now = kl(2026, 12, 15, 0, 0, 1);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(shown(), CalendarDate(2026, 12, 15));
    expect(find.text('Fajr  5:50 AM'), findsOneWidget);
  }, variant: _ios);

  testWidgets('resuming the app recomputes the day', (tester) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
    );
    h.now = kl(2026, 12, 16, 9);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(
      h.container(tester).read(dashboardViewModelProvider).snapshot!.date,
      CalendarDate(2026, 12, 16),
    );
  }, variant: _ios);

  testWidgets('supplementary times are collapsed, then show official and '
      'calculated values', (tester) async {
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    expect(find.text('Imsak'), findsNothing);
    expect(find.text('Last third of the night'), findsNothing);

    await tester.scrollUntilVisible(find.text('Additional prayer times'), 200);
    await tester.ensureVisible(find.text('Additional prayer times'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Additional prayer times'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Imsak'), 200);
    expect(find.text('Imsak'), findsOneWidget);
    expect(find.text('5:40 AM'), findsOneWidget);
    expect(find.text('7:00 AM'), findsOneWidget); // Syuruk
    // The fixture publishes no Dhuha, so none is invented.
    expect(find.text('Not provided'), findsOneWidget);
    expect(find.text('2:16 AM'), findsOneWidget);
    expect(find.text('Calculated'), findsOneWidget);
  }, variant: _ios);

  testWidgets('last third is unavailable when the next day is missing', (
    tester,
  ) async {
    await mount(
      tester,
      now: kl(2026, 12, 31, 12),
      cached: fixtureTimetable(selangor, 2026),
      region: selangor,
      script: (r) => r.failures[(selangor, 2027)] = TimetableIssue.notPublished,
    );
    await tester.scrollUntilVisible(find.text('Additional prayer times'), 200);
    await tester.ensureVisible(find.text('Additional prayer times'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Additional prayer times'));
    await tester.pumpAndSettle();
    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('Calculated'), findsNothing);
  }, variant: _ios);

  testWidgets('year end without next year says so truthfully', (tester) async {
    await mount(
      tester,
      now: kl(2026, 12, 31, 21),
      cached: fixtureTimetable(selangor, 2026),
      region: selangor,
      script: (r) => r.failures[(selangor, 2027)] = TimetableIssue.notPublished,
    );
    expect(find.text('Next prayer unavailable'), findsOneWidget);
    expect(countdown('Countdown  —:—:—'), findsOneWidget);
  }, variant: _ios);

  testWidgets('no cache and offline is a truthful unavailable state', (
    tester,
  ) async {
    await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      script: (r) => r.failAll = TimetableIssue.offline,
    );
    expect(find.text('Schedule unavailable'), findsOneWidget);
    expect(find.textContaining('offline'), findsOneWidget);
    expect(find.text('Dhuhr'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
  }, variant: _ios);

  testWidgets('a failed refresh keeps showing the saved timetable', (
    tester,
  ) async {
    await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(downloaded: DateTime.utc(2026, 12, 10)),
      script: (r) => r.failAll = TimetableIssue.unavailable,
    );
    expect(find.text('Dhuhr  1:10 PM'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Showing the saved timetable'),
      200,
    );
  }, variant: _ios);

  testWidgets('changing location never shows the old location\'s times', (
    tester,
  ) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
      script: (r) => r.failAll = TimetableIssue.offline,
    );
    expect(find.text('Dhuhr  1:10 PM'), findsOneWidget);
    h.location.choose(locationFor(singapore));
    await tester.pumpAndSettle();
    expect(find.text('Dhuhr  1:10 PM'), findsNothing);
    expect(find.text('Schedule unavailable'), findsOneWidget);
    final schedule = h.container(tester).read(prayerScheduleViewModelProvider);
    expect(schedule.value!.schedule, isNull);
  }, variant: _ios);

  testWidgets('daily navigation stays inside cached days', (tester) async {
    final h = await mount(
      tester,
      now: kl(2026, 12, 31, 12),
      cached: december(),
    );
    final next = find.bySemanticsLabel('Next day');
    await tester.tap(next, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget); // no day after the 31st
    await tester.tap(find.bySemanticsLabel('Previous day'));
    await tester.pumpAndSettle();
    expect(find.text('Wed, 30 Dec 2026'), findsWidgets);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(
      h.container(tester).read(dashboardViewModelProvider).snapshot!.date,
      CalendarDate(2026, 12, 31),
    );
  }, variant: _ios);

  testWidgets('the calendar opens, marks days and returns the chosen date', (
    tester,
  ) async {
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    await tester.tap(find.bySemanticsLabel('Open calendar'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('^14 December 2026.*today')),
      findsOneWidget,
    );
    // November is not cached, so it cannot be reached either.
    await tester.tap(find.bySemanticsLabel('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('January 2027'), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp('^20 December 2026')));
    await tester.pumpAndSettle();
    expect(find.text('Sun, 20 Dec 2026'), findsWidgets);
    expect(find.text('Calendar'), findsNothing);
  }, variant: _ios);
}
