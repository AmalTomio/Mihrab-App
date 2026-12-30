import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/app/app.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/features/live_activity/data/live_activity_bridge.dart';
import 'package:mihrab/features/live_activity/presentation/viewmodels/live_activity_preference.dart';
import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/notifications/presentation/viewmodels/reminder_view_models.dart';
import 'package:mihrab/features/onboarding/presentation/viewmodels/onboarding_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/time_format_view_model.dart';

import '../../support/app_test_overrides.dart';

// Records the permission-asking call and can end in a denied state.
class _FakeLocation extends LocationViewModel {
  _FakeLocation({this.deny = false});

  final bool deny;
  int automaticCalls = 0;

  @override
  Future<PrayerLocationState> build() async => const PrayerLocationState();

  @override
  Future<void> refresh({
    bool requestPermission = false,
    bool force = false,
  }) async {}

  @override
  Future<void> useAutomatic() async {
    automaticCalls++;
    if (deny) {
      state = const AsyncData(
        PrayerLocationState(issue: PrayerLocationIssue.permissionDenied),
      );
    }
  }
}

const _supported = LiveActivityCapabilities(
  supported: true,
  enabled: true,
  scheduledStart: false,
);

Future<void> _mount(
  WidgetTester tester,
  MemoryPrefs prefs, {
  _FakeLocation? location,
  FakeNotifications? notifications,
  LiveActivityCapabilities capabilities = _supported,
}) async {
  // Always start from a fresh provider scope, like a new app start.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingPreferencesProvider.overrideWithValue(prefs),
        languagePreferencesProvider.overrideWithValue(prefs),
        timeFormatPreferencesProvider.overrideWithValue(prefs),
        liveActivityPreferencesProvider.overrideWithValue(prefs),
        reminderPreferencesProvider.overrideWithValue(prefs),
        appearancePreferencesProvider.overrideWithValue(prefs),
        notificationAdapterProvider.overrideWithValue(
          notifications ?? FakeNotifications(),
        ),
        liveActivityCapabilitiesProvider.overrideWith(
          (ref) async => capabilities,
        ),
        locationViewModelProvider.overrideWith(
          () => location ?? _FakeLocation(),
        ),
      ],
      child: const MihrabApp(),
    ),
  );
  await tester.pumpAndSettle();
}

// Settings is a ListView, so rows far down are not built until scrolled to.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.dragUntilVisible(
    finder,
    find.byType(ListView).first,
    const Offset(0, -200),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

void main() {
  final ios = const TargetPlatformVariant({TargetPlatform.iOS});

  setUp(() => AppLanguage.current = AppLanguage.en);

  testWidgets('First launch shows onboarding, a later launch does not', (
    tester,
  ) async {
    await _mount(tester, MemoryPrefs());
    expect(find.text('Closer to every prayer.'), findsOneWidget);
    expect(find.text('Next prayer'), findsNothing);

    await _mount(tester, MemoryPrefs({'onboarding_complete': true}));
    expect(find.text('Closer to every prayer.'), findsNothing);
  }, variant: ios);

  testWidgets('Skip finishes onboarding for good', (tester) async {
    final prefs = MemoryPrefs();
    await _mount(tester, prefs);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Closer to every prayer.'), findsNothing);
    expect(prefs.values['onboarding_complete'], true);
    // A new app start with the same storage goes straight to the app.
    await tester.pumpWidget(const SizedBox.shrink());
    await _mount(tester, prefs);
    expect(find.text('Closer to every prayer.'), findsNothing);
  }, variant: ios);

  testWidgets('Automatic location asks through the location flow', (
    tester,
  ) async {
    final location = _FakeLocation();
    await _mount(tester, MemoryPrefs(), location: location);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use automatic location (recommended)'));
    await tester.pumpAndSettle();
    expect(location.automaticCalls, 1);
  }, variant: ios);

  testWidgets('Denied location keeps no zone and offers manual choice', (
    tester,
  ) async {
    await _mount(tester, MemoryPrefs(), location: _FakeLocation(deny: true));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use automatic location (recommended)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('no prayer location is set'), findsOneWidget);
    expect(find.text('Choose manually'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MihrabApp)),
    );
    expect(container.read(locationViewModelProvider).value?.selection, isNull);
    // Recovery: iOS Settings shortcut next to the manual choice.
    expect(find.text('Open Settings'), findsOneWidget);
    // Continuing without permission still works through to the app.
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Closer to every prayer.'), findsNothing);
  }, variant: ios);

  testWidgets('Onboarding never asks for notification permission', (
    tester,
  ) async {
    final notifications = FakeNotifications();
    await _mount(tester, MemoryPrefs(), notifications: notifications);
    expect(find.text('Reminders'), findsNothing);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    // Step 3 is Appearance: no reminder step in between.
    expect(find.text('Appearance'), findsWidgets);
    expect(find.byType(CupertinoSwitch), findsNothing);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Allow notifications?'), findsNothing);
    expect(notifications.permissionRequests, 0);
  }, variant: ios);

  testWidgets('Skip does not assign a location', (tester) async {
    await _mount(tester, MemoryPrefs());
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MihrabApp)),
    );
    expect(container.read(locationViewModelProvider).value?.selection, isNull);
  }, variant: ios);

  testWidgets('Manual location opens the picker from step 2', (tester) async {
    await _mount(tester, MemoryPrefs());
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose manually'));
    await tester.pumpAndSettle();
    expect(find.text('Closer to every prayer.'), findsNothing);
    // The location page opens above onboarding; its own heading is shown and
    // the onboarding action row is gone.
    expect(find.text('Use automatic location (recommended)'), findsNothing);
  }, variant: ios);

  testWidgets('Language and appearance can be chosen during onboarding', (
    tester,
  ) async {
    final prefs = MemoryPrefs();
    await _mount(tester, prefs);
    await tester.tap(find.text('Bahasa Melayu'));
    await tester.pumpAndSettle();
    expect(prefs.values['language'], 'ms');
    expect(find.text('Lebih dekat dengan setiap solat.'), findsOneWidget);
    await tester.tap(find.text('Teruskan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bukan sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(prefs.values['appearance'], 'dark');
    await tester.tap(find.text('Mulakan'));
    await tester.pumpAndSettle();
    expect(prefs.values['onboarding_complete'], true);
    expect(find.text('Lebih dekat dengan setiap solat.'), findsNothing);
  }, variant: ios);

  testWidgets('Large text stacks onboarding without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _mount(tester, MemoryPrefs());
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Choose manually'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  }, variant: ios);

  testWidgets('Language, time format and Live Activities persist', (
    tester,
  ) async {
    final prefs = MemoryPrefs({'onboarding_complete': true});
    await _mount(tester, prefs);
    await _openSettings(tester, 'Settings');

    await tester.tap(find.text('Bahasa Melayu'));
    await tester.pumpAndSettle();
    expect(prefs.values['language'], 'ms');
    expect(find.text('Tetapan'), findsWidgets);

    await _reveal(tester, find.text('24 jam'));
    await tester.tap(find.text('24 jam'));
    await tester.pumpAndSettle();
    expect(prefs.values['time_format'], 'hour24');

    await _reveal(tester, find.text('Live Activities'));
    final toggle = find.descendant(
      of: find.ancestor(
        of: find.text('Live Activities'),
        matching: find.byType(Column),
      ),
      matching: find.byType(CupertinoSwitch),
    );
    await tester.tap(toggle.first);
    await tester.pumpAndSettle();
    expect(prefs.values[LiveActivitiesEnabledNotifier.storageKey], false);
  }, variant: ios);

  testWidgets('Unsupported Live Activities are disabled with a reason', (
    tester,
  ) async {
    await _mount(
      tester,
      MemoryPrefs({'onboarding_complete': true}),
      capabilities: LiveActivityCapabilities.unsupported,
    );
    await _openSettings(tester, 'Settings');
    await _reveal(tester, find.text('Live Activities'));
    expect(find.textContaining('not available on this device'), findsOneWidget);
  }, variant: ios);

  testWidgets('Malay renders onboarding and Settings in Malay', (tester) async {
    await _mount(tester, MemoryPrefs({'language': 'ms'}));
    expect(find.text('Lebih dekat dengan setiap solat.'), findsOneWidget);
    expect(find.text('Langkau'), findsOneWidget);

    await _mount(
      tester,
      MemoryPrefs({'language': 'ms', 'onboarding_complete': true}),
    );
    await _openSettings(tester, 'Tetapan');
    expect(find.text('Penampilan'), findsOneWidget);
    expect(find.text('Format masa'), findsOneWidget);
  }, variant: ios);

  testWidgets('Stepper follows the step and Back returns', (tester) async {
    await _mount(tester, MemoryPrefs());
    Color segment(int i) =>
        ((tester
                    .widget<AnimatedContainer>(
                      find.byKey(ValueKey('onboarding-segment-$i')),
                    )
                    .decoration!
                as BoxDecoration)
            .color)!;

    expect(find.bySemanticsLabel('Step 1 of 3, Welcome'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsNothing);
    expect(find.byKey(const ValueKey('onboarding-segment-3')), findsNothing);
    expect(segment(0), isNot(segment(1)));
    expect(segment(1), segment(2));

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Step 2 of 3, Location'), findsOneWidget);
    expect(segment(1), segment(0));
    expect(segment(2), isNot(segment(1)));

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Step 1 of 3, Welcome'), findsOneWidget);
    expect(segment(1), isNot(segment(0)));
  }, variant: ios);

  testWidgets('Title colour comes from the theme in dark mode', (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    await _mount(tester, MemoryPrefs());
    final title = tester.widget<Text>(find.text('Mihrab'));
    // Not hard-coded black: the semantic label colour is light in dark mode.
    expect(title.style!.color!.computeLuminance(), greaterThan(0.5));
  }, variant: ios);

  testWidgets('Step label is Malay in Malay', (tester) async {
    await _mount(tester, MemoryPrefs({'language': 'ms'}));
    expect(
      find.bySemanticsLabel('Langkah 1 daripada 3, Selamat datang'),
      findsOneWidget,
    );
  }, variant: ios);
}
