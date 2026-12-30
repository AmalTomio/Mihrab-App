import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/features/settings/presentation/widgets/settings_tiles.dart';
import 'package:mihrab/app/app.dart';

import 'support/app_test_overrides.dart';

import 'package:mihrab/features/location/presentation/viewmodels/location_view_model.dart';
import 'package:mihrab/features/health/data/models/health_model.dart';
import 'package:mihrab/features/health/presentation/viewmodels/health_view_model.dart';
import 'package:mihrab/features/health/presentation/widgets/backend_status_card.dart';
import 'package:mihrab/features/settings/presentation/viewmodels/appearance_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _UnavailableLocation extends LocationViewModel {
  @override
  Future<PrayerLocationState> build() async => const PrayerLocationState();

  @override
  Future<void> refresh({
    bool requestPermission = false,
    bool force = false,
  }) async {}
}

class _TestPreferences extends Fake implements SharedPreferencesAsync {
  _TestPreferences({String? savedAppearance, this.failWrites = false})
    : _values = {'appearance': ?savedAppearance};

  final Map<String, String> _values;
  final bool failWrites;
  String? get savedAppearance => _values['appearance'];

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    if (failWrites) throw StateError('Storage unavailable');
    _values[key] = value;
  }
}

BackendStatus _testStatus({required bool databaseAvailable}) {
  final timestamp = DateTime.utc(2026, 12, 9);
  return BackendStatus(
    health: HealthModel(
      status: 'ok',
      service: 'Mihrab API',
      version: '0.1.0',
      timestamp: timestamp,
    ),
    readiness: ReadinessModel(
      status: databaseAvailable ? 'ok' : 'unavailable',
      database: databaseAvailable ? 'connected' : 'unavailable',
      timestamp: timestamp,
    ),
  );
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

Future<void> _mountApp(
  WidgetTester tester,
  _TestPreferences preferences, {
  Future<BackendStatus> Function()? checkBackend,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingCompletedOverride,
        locationViewModelProvider.overrideWith(_UnavailableLocation.new),
        appearancePreferencesProvider.overrideWithValue(preferences),
        if (checkBackend != null)
          healthViewModelProvider.overrideWith((ref) => checkBackend()),
      ],
      child: const MihrabApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Brightness _appBrightness(WidgetTester tester, Finder item) {
  return MediaQuery.platformBrightnessOf(tester.element(item));
}

void main() {
  testWidgets('Settings opens above the current tab and returns to it', (
    tester,
  ) async {
    await _mountApp(tester, _TestPreferences());
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    await _openSettings(tester);

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Search nearby'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Search nearby'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('System follows the device and Light and Dark override it', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    final preferences = _TestPreferences();
    await _mountApp(tester, preferences);
    await _openSettings(tester);
    final settings = find.text('Appearance');

    expect(_appBrightness(tester, settings), Brightness.light);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(_appBrightness(tester, settings), Brightness.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(_appBrightness(tester, settings), Brightness.light);

    dispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(_appBrightness(tester, settings), Brightness.dark);

    await tester.tap(
      find.descendant(
        of: find.byType(SettingsChoiceTile<AppearancePreference>),
        matching: find.text('System'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_appBrightness(tester, settings), Brightness.light);
    expect(preferences.savedAppearance, 'system');
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Appearance is restored in a new provider scope', (tester) async {
    final preferences = _TestPreferences();
    await _mountApp(tester, preferences);
    await _openSettings(tester);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(preferences.savedAppearance, 'dark');

    await tester.pumpWidget(const SizedBox.shrink());
    await _mountApp(tester, preferences);
    final prayer = find.text('Next prayer');
    expect(_appBrightness(tester, prayer), Brightness.dark);
    expect(
      CupertinoTheme.brightnessOf(tester.element(prayer)),
      Brightness.dark,
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Failed writes keep the previous appearance', (tester) async {
    final preferences = _TestPreferences(
      savedAppearance: 'light',
      failWrites: true,
    );
    await _mountApp(tester, preferences);
    await _openSettings(tester);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(_appBrightness(tester, find.text('Appearance')), Brightness.light);
    expect(find.text('Couldn’t save appearance. Try again.'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Debug Settings can refresh backend and database status', (
    tester,
  ) async {
    var checks = 0;
    final refreshedStatus = Completer<BackendStatus>();
    await _mountApp(
      tester,
      _TestPreferences(),
      checkBackend: () async {
        if (++checks == 1) return _testStatus(databaseAvailable: true);
        return refreshedStatus.future;
      },
    );
    expect(find.byType(BackendStatusCard), findsNothing);
    expect(checks, 0);
    await _openSettings(tester);
    await tester.scrollUntilVisible(find.text('Refresh Status'), 300);
    await tester.pumpAndSettle();

    expect(find.byType(BackendStatusCard), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    final statusPosition = tester.getTopLeft(find.text('System Status'));
    await tester.tap(find.text('Refresh Status'));
    await tester.pump();
    expect(find.text('Connected'), findsOneWidget);
    expect(tester.getTopLeft(find.text('System Status')), statusPosition);
    refreshedStatus.complete(_testStatus(databaseAvailable: false));
    await tester.pumpAndSettle();
    expect(checks, 2);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  testWidgets('Narrow screens remain scrollable with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.textScaleFactorTestValue = 2.2;
    addTearDown(dispatcher.clearTextScaleFactorTestValue);
    await _mountApp(
      tester,
      _TestPreferences(),
      checkBackend: () async => _testStatus(databaseAvailable: false),
    );

    final additional = find.text('Additional prayer times');
    await tester.scrollUntilVisible(additional, 250);
    // The page is longer now; bring the row fully clear of the tab bar.
    await tester.ensureVisible(additional);
    await tester.pumpAndSettle();
    await tester.tap(additional);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Last third of the night'), 250);
    expect(tester.takeException(), isNull);
    await _openSettings(tester);
    await tester.scrollUntilVisible(find.text('Refresh Status'), 250);
    expect(tester.takeException(), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
