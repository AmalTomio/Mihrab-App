import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/features/notifications/presentation/viewmodels/reminder_view_models.dart';
import 'package:mihrab/features/prayer/data/datasources/prayer_timetable_remote_data_source.dart';
import 'package:mihrab/features/prayer/presentation/viewmodels/prayer_layout_view_model.dart';

import '../../support/app_test_overrides.dart';
import 'prayer_dashboard_test.dart' show december, kl, mount;

const _ios = TargetPlatformVariant({TargetPlatform.iOS});
const _times = ['5:50 AM', '1:10 PM', '4:20 PM', '7:10 PM', '8:20 PM'];

List<Override> _layout([String? saved]) => [
  prayerLayoutPreferencesProvider.overrideWithValue(
    MemoryPrefs({'prayer_layout': ?saved}),
  ),
];

void main() {
  testWidgets('grid is the default: five prayers and a Reminders tile', (
    tester,
  ) async {
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    for (final time in _times) {
      expect(find.text(time), findsOneWidget, reason: time);
    }
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    // Not a sixth prayer, and the extra times stay collapsed outside the grid.
    expect(find.text('Imsak'), findsNothing);
  }, variant: _ios);

  testWidgets('switching to list keeps the same times and moves reminders', (
    tester,
  ) async {
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    await tester.tap(find.bySemanticsLabel('List layout'));
    await tester.pumpAndSettle();
    for (final time in _times) {
      expect(find.text(time), findsOneWidget, reason: time);
    }
    expect(find.text('Reminders'), findsNothing);
    expect(find.bySemanticsLabel('Prayer reminders, Off'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Grid layout'));
    await tester.pumpAndSettle();
    expect(find.text('Reminders'), findsOneWidget);
  }, variant: _ios);

  testWidgets('a saved list choice opens as a list', (tester) async {
    await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
      extraOverrides: _layout('list'),
    );
    expect(find.text('Reminders'), findsNothing);
    expect(find.text('Dhuhr'), findsOneWidget);
  }, variant: _ios);

  test('the layout is saved and restored by a new container', () async {
    final prefs = MemoryPrefs();
    ProviderContainer make() => ProviderContainer(
      overrides: [prayerLayoutPreferencesProvider.overrideWithValue(prefs)],
    );
    final first = make();
    addTearDown(first.dispose);
    expect(
      await first.read(prayerLayoutViewModelProvider.future),
      PrayerLayout.grid,
    );
    await first
        .read(prayerLayoutViewModelProvider.notifier)
        .select(PrayerLayout.list);
    final second = make();
    addTearDown(second.dispose);
    expect(
      await second.read(prayerLayoutViewModelProvider.future),
      PrayerLayout.list,
    );
  });

  test(
    'a tap before the stored layout loads wins over the late load',
    () async {
      final container = ProviderContainer(
        overrides: [
          prayerLayoutPreferencesProvider.overrideWithValue(
            MemoryPrefs({'prayer_layout': 'grid'}),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(prayerLayoutViewModelProvider, (_, _) {});
      // select() runs while build() is still waiting for the preference.
      await container
          .read(prayerLayoutViewModelProvider.notifier)
          .select(PrayerLayout.list);
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(prayerLayoutViewModelProvider).value,
        PrayerLayout.list,
      );
    },
  );

  group('reminders summary needs notification permission', () {
    const prefs = '{"prayers":["fajr"]}';
    Future<void> open(WidgetTester tester, {required bool granted}) => mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
      extraOverrides: [
        reminderPreferencesProvider.overrideWithValue(
          MemoryPrefs({'reminder_prefs': prefs}),
        ),
        notificationAdapterProvider.overrideWithValue(
          FakeNotifications()..granted = granted,
        ),
      ],
    );

    testWidgets('enabled and allowed shows On', (tester) async {
      await open(tester, granted: true);
      expect(find.text('On'), findsOneWidget);
    }, variant: _ios);

    testWidgets('enabled but denied shows Off, in grid and list', (
      tester,
    ) async {
      await open(tester, granted: false);
      expect(find.text('On'), findsNothing);
      expect(find.text('Off'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('List layout'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Prayer reminders, Off'), findsOneWidget);
    }, variant: _ios);
  });

  testWidgets('Now and Next are marked in the grid', (tester) async {
    await mount(tester, now: kl(2026, 12, 14, 13, 30), cached: december());
    expect(find.text('Now'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  }, variant: _ios);

  testWidgets('large text stacks the tiles without overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(390, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    expect(tester.takeException(), isNull);
    for (final time in _times) {
      // The next-prayer card also shows Dhuhr's time.
      expect(find.text(time), findsWidgets, reason: time);
    }
    // One column: every tile has the same left edge.
    expect(
      tester.getTopLeft(find.text('Fajr')).dx,
      tester.getTopLeft(find.text('Isha')).dx,
    );
  }, variant: _ios);

  testWidgets('Malay names and reminders label', (tester) async {
    await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
      extraOverrides: [
        languagePreferencesProvider.overrideWithValue(
          MemoryPrefs({'language': 'ms'}),
        ),
      ],
    );
    for (final name in ['Subuh', 'Zohor', 'Asar', 'Maghrib', 'Isyak']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.text('Peringatan'), findsOneWidget);
  }, variant: _ios);

  testWidgets('an unavailable timetable shows dashes, never made-up times', (
    tester,
  ) async {
    await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      script: (r) => r.failAll = TimetableIssue.offline,
    );
    expect(find.text('—'), findsNWidgets(5));
    expect(find.text('Reminders'), findsOneWidget);
  }, variant: _ios);

  testWidgets('the grid tile opens the reminders page', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await mount(tester, now: kl(2026, 12, 14, 12), cached: december());
    await tester.tap(find.bySemanticsLabel('Prayer reminders, Off'));
    await tester.pumpAndSettle();
    expect(find.text('Prayer reminders'), findsWidgets);
    expect(find.text('Daily prayers'), findsNothing);
  }, variant: _ios);

  testWidgets('the list bell opens the reminders page', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await mount(
      tester,
      now: kl(2026, 12, 14, 12),
      cached: december(),
      extraOverrides: _layout('list'),
    );
    await tester.tap(find.bySemanticsLabel('Prayer reminders, Off'));
    await tester.pumpAndSettle();
    expect(find.text('Prayer reminders'), findsWidgets);
    expect(find.text('Daily prayers'), findsNothing);
  }, variant: _ios);
}
