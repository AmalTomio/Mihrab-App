import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:cupertino_ui/cupertino_ui.dart' show Text, TextSelection;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/app.dart';
import 'package:mihrab/app/router/app_router.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/core/time/clock.dart';
import 'package:mihrab/l10n/app_localizations_en.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/notifications/presentation/viewmodels/reminder_view_models.dart';
import 'package:mihrab/features/notifications/domain/notification_plan.dart';
import 'package:mihrab/features/notifications/domain/reminder_prefs.dart';
import 'package:mihrab/features/prayer/data/local/timetable_local_data_source.dart';
import 'package:mihrab/features/prayer/data/repositories/prayer_timetable_repository.dart';
import 'package:mihrab/features/prayer/domain/calendar_date.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_schedule.dart';
import 'package:mihrab/features/prayer/presentation/prayer_formatters.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';
import 'package:mihrab/features/qibla/data/heading_source.dart';
import 'package:mihrab/features/qibla/data/qibla_location_source.dart';
import 'package:mihrab/features/qibla/presentation/viewmodels/qibla_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';

import 'features/prayer/prayer_test_support.dart';
import 'support/app_test_overrides.dart';

class _NoHeading implements HeadingSource {
  @override
  Stream<HeadingSample> watch() => const Stream.empty();
}

// A fixed Kuala Lumpur fix so the Qibla bearing (and its caption) exists.
class _KlPlatform implements LocationPlatform {
  @override
  Future<bool> isLocationEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;
  @override
  Future<LocationFix> getPosition() async => (
    latitude: 3.139,
    longitude: 101.6869,
    accuracyMeters: 20.0,
    isPrecise: true,
  );
  @override
  Future<List<Placemark>> reverseGeocode(double a, double b) =>
      throw StateError('no geocoding in tests');
}

class _System extends AppearanceViewModel {
  @override
  Future<AppearancePreference> build() async => AppearancePreference.system;
}

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name.arb').readAsStringSync())
        as Map<String, dynamic>;

// "{name}" placeholders of a message, sorted so order does not matter.
List<String> _placeholders(String text) =>
    RegExp(r'\{(\w+)').allMatches(text).map((m) => m[1]!).toSet().toList()
      ..sort();

// Mounts the real app on [route] in Malay with an in-memory database.
Future<void> _mount(
  WidgetTester tester,
  String route, {
  double textScale = 1,
  String language = 'ms',
}) async {
  final db = memoryDatabase();
  addTearDown(() => tester.runAsync(db.close));
  await tester.runAsync(
    () =>
        TimetableLocalDataSource(db)
            .replace(fixtureTimetable(kualaLumpur, 2027, withHijri: true)),
  );
  // Saturday 20 Feb 2027, 10:00 in Kuala Lumpur (UTC+8).
  final now = DateTime.utc(2027, 2, 20, 2);
  final prefs = MemoryPrefs({'language': language});
  // A tall phone so lazy lists build every row and overflow cannot hide.
  tester.view.physicalSize = const Size(390, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingCompletedOverride,
        languagePreferencesProvider.overrideWithValue(prefs),
        notificationAdapterProvider.overrideWithValue(FakeNotifications()),
        appDatabaseProvider.overrideWithValue(db),
        headingSourceProvider.overrideWithValue(_NoHeading()),
        qiblaLocationSourceProvider.overrideWithValue(
          QiblaLocationSource(_KlPlatform()),
        ),
        locationViewModelProvider.overrideWith(
          () => FakeLocation(locationFor(kualaLumpur)),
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
  await _settle(tester);
  if (route != '/prayer') {
    ProviderScope.containerOf(tester.element(find.byType(MihrabApp)))
        .read(appRouterProvider)
        .go(route);
    await _settle(tester);
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  // The language is a process-wide value, so always return to English.
  tearDown(() => AppLanguage.current = AppLanguage.en);

  group('ARB files', () {
    test('every English key exists in Malay with the same placeholders', () {
      final en = _arb('app_en'), ms = _arb('app_ms');
      final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
      final msKeys = ms.keys.where((k) => !k.startsWith('@')).toSet();
      expect(msKeys.difference(enKeys), isEmpty, reason: 'only in Malay');
      expect(enKeys.difference(msKeys), isEmpty, reason: 'missing in Malay');
      for (final key in enKeys.where((k) => !k.startsWith('@'))) {
        expect(
          _placeholders(ms[key] as String),
          _placeholders(en[key] as String),
          reason: 'placeholders of $key',
        );
        expect((ms[key] as String).trim(), isNotEmpty, reason: key);
      }
    });

    test('Malay uses Malaysian prayer names and date words', () {
      final ms = _arb('app_ms');
      expect(ms['prayerFajr'], 'Subuh');
      expect(ms['prayerDhuhr'], 'Zohor');
      expect(ms['prayerAsr'], 'Asar');
      expect(ms['prayerIsha'], 'Isyak');
      AppLanguage.current = AppLanguage.ms;
      expect(formatLongDate(CalendarDate(2026, 12, 14)), '14 Disember 2026');
      expect(formatGregorian(CalendarDate(2026, 12, 14)), 'Isn, 14 Dis 2026');
      expect(formatMonth(CalendarDate(2027, 3, 1)), 'Mac 2027');
      expect(const HijriDate(1448, 9, 1).label, '1 Ramadan 1448 H');
    });
  });

  group('Malay notifications', () {
    test('titles and bodies follow the app language', () {
      final schedule = PrayerSchedule([
        fixtureTimetable(kualaLumpur, 2026, to: CalendarDate(2026, 12, 31)),
      ]);
      // Monday 14 December 2026, 08:00 in Kuala Lumpur.
      final monday = DateTime.utc(2026, 12, 14);
      List<PlannedNotification> plan() => buildNotificationPlan(
        prefs: const ReminderPrefs(
          prayers: {Prayer.dhuhr},
          before: true,
          jumuah: true,
          dailyRefresh: true,
          refreshRequired: true,
        ),
        moments: schedule.upcomingMoments(monday),
        location: schedule.location,
        now: monday,
        lastCoverageDate: schedule.lastDate,
      );

      final english = plan();
      AppLanguage.current = AppLanguage.ms;
      final malay = plan();

      String body(List<PlannedNotification> list, ReminderKind kind) =>
          list.firstWhere((n) => n.kind == kind).body;
      String title(List<PlannedNotification> list, ReminderKind kind) =>
          list.firstWhere((n) => n.kind == kind).title;
      expect(body(english, ReminderKind.atTime), 'It is time for Dhuhr.');
      expect(title(malay, ReminderKind.atTime), 'Zohor');
      expect(body(malay, ReminderKind.atTime), 'Telah masuk waktu Zohor.');
      expect(title(malay, ReminderKind.before), 'Zohor sebentar lagi');
      expect(body(malay, ReminderKind.before), 'Zohor dalam 10 minit.');
      expect(title(malay, ReminderKind.jumuah), 'Solat Jumaat');
      expect(
        title(malay, ReminderKind.refreshRequired),
        'Waktu solat perlu dikemas kini',
      );
      expect(title(malay, ReminderKind.dailyRefresh), 'Mihrab');
      // A different language changes the payload, so iOS copies are replaced.
      final byId = {for (final n in english) n.id: n.payload};
      expect(malay.every((n) => byId[n.id] != n.payload), isTrue);
    });
  });

  group('Malay screens', () {
    testWidgets('Prayer tab', (tester) async {
      await _mount(tester, '/prayer');
      for (final text in [
        'Solat harian',
        'Solat seterusnya',
        'Subuh',
        'Zohor',
        'Asar',
        'Isyak',
        'Waktu tambahan',
        'Berdekatan',
        '4 rakaat',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.textContaining('4 Jamadilakhir 1448 H'), findsOneWidget);
      expect(find.text('Jurnal ibadah'), findsNothing);
      expect(find.text('Penjejak Solat'), findsNothing);
      expect(find.textContaining('Kiraan detik'), findsOneWidget);
      for (final english in ['Daily prayers', 'Next prayer', 'Countdown']) {
        expect(find.textContaining(english), findsNothing, reason: english);
      }
    }, variant: ios);

    testWidgets('Settings', (tester) async {
      await _mount(tester, '/settings');
      for (final text in [
        'Tetapan',
        'Peringatan solat',
        'Format masa',
        'Umum',
        'Solat & Amaran',
        'Alat',
        'Kompas Kiblat',
        'Tentang',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.text('Privacy'), findsNothing);
      expect(find.text('Privasi'), findsNothing);
      expect(find.text('Penjejak Solat'), findsNothing);
    }, variant: ios);

    testWidgets('Reminders', (tester) async {
      await _mount(tester, '/settings/reminders');
      for (final text in [
        'Peringatan',
        'Subuh',
        'Pada waktu solat',
        'Sebelum waktu solat',
        'Jumaat',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.text('At prayer time'), findsNothing);
    }, variant: ios);

    testWidgets('Journal', (tester) async {
      await _mount(tester, '/journal');
      for (final text in [
        'Penjejak Solat',
        'Harian',
        'Puasa',
        'Rekod terkini',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.text('Recent records'), findsNothing);
    }, variant: ios);

    testWidgets('Nearby', (tester) async {
      await _mount(tester, '/nearby');
      expect(
        find.text('Cari masjid dan surau berdekatan anda'),
        findsOneWidget,
      );
      expect(find.text('Cari berdekatan'), findsOneWidget);
      expect(find.text('Search nearby'), findsNothing);
    }, variant: ios);

    testWidgets('Calendar, Qibla and Location', (tester) async {
      await _mount(tester, '/calendar');
      expect(find.text('Kalendar'), findsWidgets);
      expect(find.text('Februari 2027'), findsOneWidget);
      expect(find.text('Isn'), findsOneWidget);

      ProviderScope.containerOf(tester.element(find.byType(MihrabApp)))
          .read(appRouterProvider)
          .go('/qibla');
      await _settle(tester);
      expect(find.text('Kiblat'), findsWidgets);
      expect(find.textContaining('Sekadar panduan'), findsOneWidget);

      ProviderScope.containerOf(tester.element(find.byType(MihrabApp)))
          .read(appRouterProvider)
          .go('/location');
      await _settle(tester);
      expect(find.text('Lokasi solat'), findsWidgets);
      expect(find.text('Pilih secara manual'), findsOneWidget);
      expect(find.text('Singapore'), findsNothing);
    }, variant: ios);

    testWidgets('Switching language rebuilds the open screen', (tester) async {
      await _mount(tester, '/prayer', language: 'en');
      expect(find.text('Daily prayers'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MihrabApp)),
      );
      await container
          .read(languageViewModelProvider.notifier)
          .select(AppLanguage.ms);
      await _settle(tester);
      expect(find.text('Solat harian'), findsOneWidget);
      expect(find.text('Daily prayers'), findsNothing);
    }, variant: ios);
  });

  group('Long Malay labels at large text', () {
    // Overflow shows up as a framework exception, so none may be pending.
    for (final screen in {
      'Prayer': '/prayer',
      'Settings': '/settings',
      'Reminders': '/settings/reminders',
      'Journal': '/journal',
      'Nearby': '/nearby',
    }.entries) {
      testWidgets('${screen.key} has no overflow at 2.2x', (tester) async {
        await _mount(tester, screen.value, textScale: 2.2);
        expect(tester.takeException(), isNull);
        // The journal also has Qada and fasting sections.
        if (screen.key == 'Journal') {
          for (final tab in ['Qada', 'Puasa']) {
            await tester.tap(find.text(tab));
            await _settle(tester);
            expect(tester.takeException(), isNull, reason: tab);
          }
        }
      }, variant: ios);
    }
  });

  group('English at 2.4x text (QA-2)', () {
    // Number of laid-out lines of the one Text showing [text].
    int lines(WidgetTester tester, String text) {
      final render = tester
          .renderObjectList<RenderParagraph>(find.text(text))
          .first;
      final boxes = render.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      );
      return boxes.map((b) => b.top.round()).toSet().length;
    }

    testWidgets('Prayer: caption, names and times stay whole', (tester) async {
      await _mount(tester, '/prayer', textScale: 2.4, language: 'en');
      expect(tester.takeException(), isNull);
      // The only cue that the pointer is static must stay visible.
      expect(find.textContaining('Not live'), findsOneWidget);
      // Names are single unbroken words on one line.
      for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Isha']) {
        expect(find.text(name), findsWidgets, reason: name);
        expect(lines(tester, name), 1, reason: name);
      }
      expect(lines(tester, '4 rakaat'), 1);
      expect(find.textContaining('PM'), findsWidgets);
      for (final t in tester.widgetList<Text>(find.textContaining(' PM'))) {
        expect(lines(tester, t.data!), 1, reason: t.data);
      }
    }, variant: ios);

    for (final screen in {
      'Journal': '/journal',
      'Settings': '/settings',
    }.entries) {
      testWidgets('${screen.key} labels do not break mid-word', (tester) async {
        await _mount(tester, screen.value, textScale: 2.4, language: 'en');
        expect(tester.takeException(), isNull);
        final words = screen.key == 'Journal'
            ? ['Dhuhr', 'Not recorded']
            : ['Prayer reminders'];
        for (final w in words) {
          expect(find.text(w), findsWidgets, reason: w);
        }
        // Stacked rows: a short name is one line (the test font is wide).
        if (screen.key == 'Journal') expect(lines(tester, 'Dhuhr'), 1);
      }, variant: ios);
    }

    testWidgets('Malay caption and Qada plural', (tester) async {
      await _mount(tester, '/prayer', textScale: 2.4);
      expect(find.textContaining('Tidak langsung'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final en = AppLocalizationsEn();
      expect(en.journalQadaTotalSummary(1), '1 prayer to make up');
      expect(en.journalQadaTotalSummary(2), '2 prayers to make up');
    }, variant: ios);
  });
}
